package ir.mafatih.mafatih_yamani

import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.*
import androidx.compose.ui.AbsoluteAlignment
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDirection
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

private const val BISMILLAH = "بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ"
private val STRIP_MARKS = Regex("[\\u064B-\\u065F\\u0670\\u0640\\u06D6-\\u06ED\\s\\[\\]«»()]")
private val PARA_SPLIT = Regex("\\n\\s*\\n")
private val LINE_SPLIT = Regex("\\n\\s*\\n|\\n")
private val URL_LINE = Regex("^https?://\\S+$")
private val WORDS = Regex("\\s+")

private fun kindLabel(k: Kind) = when (k) { Kind.DUA -> "دعا"; Kind.ZIYARAT -> "زیارت"; Kind.AMAL -> "اعمال"; Kind.QURAN -> "قرآن کریم" }
private fun kindGlyph(k: Kind) = when (k) { Kind.DUA -> "دعاء"; Kind.ZIYARAT -> "زيارة"; Kind.AMAL -> "أعمال"; Kind.QURAN -> "القرآن" }

/** The reader body itself is laid out left-to-right in Flutter (no Directionality wrapper). */
@Composable
private fun Ltr(content: @Composable () -> Unit) = CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Ltr, content = content)

private const val BAR_TOP = 9f
private const val BAR = 66f
private const val EYEBROW_H = 30f
private const val CHIP_H = 32f
private const val BOTTOM_GAP = 30f

private fun heroTitleSize(title: String) = if (title.length > 22) 30f else 36f

@Composable
fun ReaderScreen(e: Entry) {
    val clipboard = LocalClipboardManager.current
    val haptic = LocalHapticFeedback.current
    val density = LocalDensity.current
    val palette = ReaderPalette.resolve(AppState.readerTheme, AppState.dark)
    val ui = LocalUiFont.current
    val arabic = LocalArabicFont.current
    var fontSize by remember(e.kind) { mutableFloatStateOf(AppState.fontSize(e.kind)) }
    val lh = AppState.lineHeight
    val showTr = AppState.showTranslation
    var showSettings by remember { mutableStateOf(false) }
    var actionSection by remember { mutableStateOf<Section?>(null) }
    val state = rememberLazyListState()

    val title = e.displayTitle
    val source = when (e.kind) {
        Kind.QURAN -> if (e.arabicName.isBlank()) "" else "سُورَةُ ${e.arabicName.trim()} · ${e.versesCount} آیه"
        Kind.AMAL -> e.source.trim()
        else -> ""
    }
    val sections = e.sections
    val numbers = remember(e) { var n = 0; sections.map { if (it.isInstruction) null else ++n } }
    val showBismillah = remember(e) {
        if (e.kind == Kind.AMAL) false else {
            val first = sections.firstOrNull { !it.isInstruction }
            first != null && first.arabic.isNotBlank() && !STRIP_MARKS.replace(first.arabic, "").startsWith("بسم")
        }
    }
    val meta = remember(e) {
        val count = numbers.count { it != null }
        var words = 0
        for (s in sections) if (s.arabic.isNotBlank()) words += s.arabic.trim().split(WORDS).size
        val minutes = max(1, (words / 110.0).roundToInt())
        buildList {
            if (count > 0) add(
                if (e.kind == Kind.QURAN) Icons.Rounded.AutoStories to "${faDigits(count)} آیه"
                else Icons.Rounded.Layers to "${faDigits(count)} بخش"
            )
            if (words > 0) add(Icons.Rounded.Schedule to "حدود ${faDigits(minutes)} دقیقه")
        }
    }
    fun trVisible(s: Section) = (showTr || s.isInstruction) && s.translation.isNotBlank()
    fun sectionText(s: Section, arabicOnly: Boolean = false): String = buildString {
        if (s.arabic.isNotBlank()) appendLine(s.arabic.trim())
        if (!arabicOnly && trVisible(s)) { appendLine(); appendLine("ترجمه:"); appendLine(s.translation.trim()) }
    }.trim()
    fun allText(): String = buildString {
        appendLine(title)
        if (e.kind == Kind.AMAL && e.source.isNotBlank()) appendLine(e.source.trim())
        appendLine()
        for (s in sections) {
            if (s.arabic.isNotBlank()) appendLine(s.arabic.trim())
            if (trVisible(s)) { appendLine(); appendLine("ترجمه:"); appendLine(s.translation.trim()) }
            appendLine()
        }
    }.trim()
    fun copy(text: String, msg: String) {
        if (text.isEmpty()) return
        clipboard.setText(AnnotatedString(text))
        Snack.show(msg, 2000)
    }

    // ── hero geometry (same measurement as _buildAppBar) ──
    val measurer = rememberTextMeasurer()
    val screenW = LocalConfiguration.current.screenWidthDp.toFloat()
    val top = with(density) { WindowInsets.statusBars.getTop(this).toDp() }
    val contentW = with(density) { max(120f, screenW - 44f).dp.roundToPx() }
    val baseStyle = LocalTextStyle.current
    val titleH = remember(title, contentW) {
        val r = measurer.measure(
            title, baseStyle.merge(TextStyle(fontFamily = Fonts.display, fontSize = heroTitleSize(title).sp, lineHeight = 1.4.em)),
            maxLines = 2, constraints = Constraints(maxWidth = contentW),
        )
        with(density) { r.size.height.toDp().value }
    }
    val sourceH = remember(source, contentW, ui) {
        if (source.isEmpty()) 0f else {
            val r = measurer.measure(source, baseStyle.merge(TextStyle(fontFamily = ui, fontSize = 13.5.sp, lineHeight = 1.6.em)), maxLines = 2, constraints = Constraints(maxWidth = contentW))
            with(density) { r.size.height.toDp().value } + 4f
        }
    }
    val contentH = EYEBROW_H + 10f + titleH + sourceH + 16f + CHIP_H
    val expanded = BAR_TOP + 44f + 20f + contentH + BOTTOM_GAP
    val minExt = top + BAR.dp
    val maxExt = max(minExt.value + 1f, (top + expanded.dp).value).dp
    val rangePx = with(density) { (maxExt - minExt).toPx() }
    val shrink by remember(rangePx) {
        derivedStateOf { if (state.firstVisibleItemIndex > 0) rangePx else min(state.firstVisibleItemScrollOffset.toFloat(), rangePx) }
    }
    val t = if (rangePx <= 0f) 1f else (shrink / rangePx).coerceIn(0f, 1f)
    val heroH = with(density) { (maxExt.toPx() - shrink).toDp() }

    val progress by remember {
        derivedStateOf {
            val info = state.layoutInfo
            val total = info.totalItemsCount
            val scrolled = state.firstVisibleItemIndex > 0 || state.firstVisibleItemScrollOffset > 0
            if (!state.canScrollForward && scrolled) 1f else if (total <= 1 || !scrolled) 0f else {
                val first = state.firstVisibleItemIndex
                val size = info.visibleItemsInfo.firstOrNull()?.size?.coerceAtLeast(1) ?: 1
                val frac = first + state.firstVisibleItemScrollOffset.toFloat() / size
                val visible = info.visibleItemsInfo.size.coerceAtLeast(1)
                (frac / (total - visible + 1).coerceAtLeast(1)).coerceIn(0f, 1f)
            }
        }
    }

    Box(Modifier.fillMaxSize().background(palette.background)) {
        LazyColumn(state = state, modifier = Modifier.fillMaxSize()) {
            item(key = "__hero") { Spacer(Modifier.height(maxExt)) }
            item(key = "bism") {
                if (showBismillah) Bismillah(palette, arabic, fontSize + 5) else Spacer(Modifier.height(26.dp))
            }
            itemsIndexed(sections) { i, s ->
                val prev = if (i > 0) sections[i - 1] else null
                Column(Modifier.fillMaxWidth().padding(horizontal = 22.dp)) {
                    if (palette.continuous) {
                        if (!s.isInstruction) {
                            if (!(i == 0 && sections.size <= 2)) {
                                ModernDivider(if (sections.size > 2) numbers[i] else null, palette.ink.copy(alpha = 0.08f), palette.primary, ui, if (i == 0) 4.dp else 30.dp)
                            }
                        } else if (prev != null) Spacer(Modifier.height(26.dp))
                    } else if (prev != null) {
                        if (!prev.isInstruction && !s.isInstruction) SectionSeparator(palette.gold) else Spacer(Modifier.height(22.dp))
                    }
                    val clickMod = Modifier.combinedClickable(
                        interactionSource = remember { MutableInteractionSource() }, indication = null,
                        onClick = {}, onLongClick = { haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); actionSection = s },
                    )
                    if (s.isInstruction) {
                        InstructionNote(s.translation, palette, ui, fontSize * 0.64f, clickMod)
                    } else {
                        Column(Modifier.fillMaxWidth().then(clickMod)) {
                            val n = numbers[i]
                            if (n != null && sections.size > 2 && !palette.continuous) {
                                Box(Modifier.fillMaxWidth().padding(bottom = 10.dp), contentAlignment = Alignment.Center) { NumberBadge(n, palette.gold, ui) }
                            }
                            val repeat = s.repeatLabel?.trim().orEmpty()
                            if (repeat.isNotEmpty()) {
                                Box(Modifier.fillMaxWidth().padding(bottom = 12.dp), contentAlignment = Alignment.Center) { RepeatPill(repeat, palette, ui) }
                            }
                            val arabicSize = fontSize + 3
                            s.arabic.split(PARA_SPLIT).map { it.trim() }.filter { it.isNotEmpty() }.forEachIndexed { pi, p ->
                                Text(
                                    p, fontFamily = arabic, color = palette.ink, fontSize = arabicSize.sp, lineHeight = lh.em,
                                    fontWeight = FontWeight.Medium, textAlign = TextAlign.Center, letterSpacing = 0.sp,
                                    modifier = Modifier.fillMaxWidth().padding(top = if (pi == 0) 0.dp else (arabicSize * 0.15f).dp),
                                )
                            }
                            Column(Modifier.fillMaxWidth().animateContentSize(tween(260))) {
                                if (trVisible(s)) {
                                    if (palette.continuous) Spacer(Modifier.height(16.dp))
                                    else Box(Modifier.fillMaxWidth().padding(vertical = 14.dp), contentAlignment = Alignment.Center) { GoldHairline(palette.gold, 120.dp) }
                                    Text(
                                        s.translation.trim(), fontFamily = ui, color = palette.translation, fontSize = max(13f, fontSize * 0.68f).sp,
                                        lineHeight = max(1.9f, lh - 0.25f).em, textAlign = TextAlign.Justify, modifier = Modifier.fillMaxWidth(),
                                    )
                                }
                            }
                        }
                    }
                }
            }
            item(key = "pad") { Spacer(Modifier.height(110.dp)) }
            item(key = "end") { Ending(e.kind, palette, ui) }
            item { Spacer(Modifier.navigationBarsPadding()) }
        }

        ReaderHero(
            palette, ui, top, heroH, t, title, source, e.kind, meta, progress, e.key,
            onBack = { Nav.pop() }, onCopy = { copy(allText(), "متن با موفقیت کپی شد.") }, onSettings = { showSettings = true },
        )

        Box(Modifier.align(AbsoluteAlignment.BottomLeft).navigationBarsPadding().absolutePadding(left = 16.dp, bottom = 16.dp)) {
            ReaderFab(palette) { showSettings = true }
        }
    }

    if (showSettings) {
        val sheet = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ModalBottomSheet(
            onDismissRequest = { showSettings = false }, sheetState = sheet, containerColor = palette.sheet,
            shape = RoundedCornerShape(topStart = 30.dp, topEnd = 30.dp), dragHandle = null, tonalElevation = 0.dp,
        ) {
            ReaderSettings(palette, ui, fontSize) { v ->
                val nv = v.coerceIn(AppState.MIN_FONT, AppState.MAX_FONT).roundToInt().toFloat()
                if (nv != fontSize) { fontSize = nv; AppState.setFontSize(e.kind, nv) }
            }
        }
    }
    val act = actionSection
    if (act != null) {
        val sheet = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ModalBottomSheet(
            onDismissRequest = { actionSection = null }, sheetState = sheet, containerColor = palette.sheet,
            shape = RoundedCornerShape(topStart = 30.dp, topEnd = 30.dp), dragHandle = null, tonalElevation = 0.dp,
        ) {
            Column(Modifier.navigationBarsPadding().padding(start = 18.dp, end = 18.dp, bottom = 14.dp)) {
                SheetHandle(palette)
                SheetHeader(palette, ui, if (act.isInstruction) "توضیح" else "این بخش", "گزینه‌های کپی", Icons.Rounded.ContentCopy)
                Spacer(Modifier.height(14.dp))
                SheetCard(palette, PaddingValues(vertical = 4.dp)) {
                    SheetTile(Icons.Rounded.ContentCopy, if (act.isInstruction) "کپی متن" else "کپی این بخش", palette, ui) { actionSection = null; copy(sectionText(act), "بخش کپی شد.") }
                    if (!act.isInstruction && trVisible(act)) SheetTile(Icons.Rounded.FormatQuote, "کپی فقط متن عربی", palette, ui) { actionSection = null; copy(sectionText(act, true), "متن عربی کپی شد.") }
                    SheetTile(Icons.Rounded.CopyAll, "کپی کل متن", palette, ui) { actionSection = null; copy(allText(), "متن با موفقیت کپی شد.") }
                }
            }
        }
    }
}

// ───────────────────────── Hero (_ReaderHero) ─────────────────────────

private fun lerpF(a: Float, b: Float, t: Float) = a + (b - a) * t

@Composable
private fun ReaderHero(
    palette: ReaderPalette, ui: FontFamily, top: Dp, height: Dp, t: Float, title: String, source: String, kind: Kind,
    meta: List<Pair<ImageVector, String>>, progress: Float, favKey: String,
    onBack: () -> Unit, onCopy: () -> Unit, onSettings: () -> Unit,
) {
    val dark = palette.isDark
    val gold = if (dark) palette.gold else BrandC.goldLight
    val fade = (1 - t * 2.2f).coerceIn(0f, 1f)
    val collapsedFade = ((t - 0.55f) / 0.45f).coerceIn(0f, 1f)
    val radius = lerpF(34f, 24f, t).dp
    val density = LocalDensity.current
    val titleSize = heroTitleSize(title)
    val shadow = Shadow(Color(0x33000000), Offset(0f, 3f * density.density), 10f * density.density)
    HeroPanel(
        Modifier.fillMaxWidth().height(height),
        bottomRadius = radius, ornamentSize = 260.dp, ornamentAlign = Offset(-1.3f, 0.1f),
        colors = if (dark) listOf(Color(0xff0c3830), Color(0xff082520), Color(0xff041210)) else listOf(Color(0xff128070), Color(0xff0b6457), Color(0xff06433a)),
        patternOpacity = if (dark) 0.05f else 0.075f, glowAlpha = if (dark) 0.06f else 0.14f,
        ornamentColor = gold.copy(alpha = if (dark) 0.10f else 0.12f), edgeAlpha = if (dark) 0.85f else 0.75f,
        shadow = ShadowSpec((if (dark) Color.Black else BrandC.tealDeep).copy(alpha = if (dark) 0.5f else 0.16f * (1 - t * 0.4f)), 30.dp, 12.dp),
    ) {
        Text(
            kindGlyph(kind), fontFamily = Fonts.family("Amiri"), fontSize = 104.sp, lineHeight = 1.1.em, color = gold, maxLines = 1, softWrap = false,
            modifier = Modifier.align(AbsoluteAlignment.BottomLeft).absolutePadding(left = 16.dp, bottom = 16.dp).alpha(fade * (if (dark) 0.13f else 0.16f)),
        )
        // expanded content
        Box(
            Modifier.fillMaxSize().absolutePadding(left = 22.dp, right = 22.dp, top = top + (BAR_TOP + 48f).dp, bottom = BOTTOM_GAP.dp)
                .clipToBounds(),
            contentAlignment = Alignment.BottomCenter,
        ) {
            Column(
                Modifier.fillMaxWidth().wrapContentHeight(Alignment.Bottom, unbounded = true)
                    .graphicsLayer { translationY = t * 18f * density.density; alpha = fade },
            ) {
                Row(
                    Modifier.height(EYEBROW_H.dp).clip(RoundedCornerShape(15.dp)).background(gold.copy(alpha = 0.14f))
                        .border(1.dp, gold.copy(alpha = 0.45f), RoundedCornerShape(15.dp)).padding(horizontal = 12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    EightPointStar(10.dp, gold)
                    Spacer(Modifier.width(7.dp))
                    Text(kindLabel(kind), fontFamily = ui, color = gold, fontSize = 12.5.sp, lineHeight = 1.2.em, fontWeight = FontWeight.Bold)
                }
                Spacer(Modifier.height(10.dp))
                Text(
                    title, textAlign = TextAlign.Right, maxLines = 2, modifier = Modifier.fillMaxWidth(),
                    style = LocalTextStyle.current.merge(TextStyle(fontFamily = Fonts.display, color = Color.White, fontSize = titleSize.sp, lineHeight = 1.4.em, shadow = shadow)),
                )
                if (source.isNotEmpty()) {
                    Spacer(Modifier.height(4.dp))
                    Text(source, textAlign = TextAlign.Right, maxLines = 2, fontFamily = ui, fontSize = 13.5.sp, lineHeight = 1.6.em, color = Color.White.copy(alpha = 0.78f), modifier = Modifier.fillMaxWidth())
                }
                Spacer(Modifier.height(16.dp))
                Row(Modifier.height(CHIP_H.dp)) {
                    meta.forEachIndexed { i, m ->
                        if (i > 0) Spacer(Modifier.width(8.dp))
                        Row(
                            Modifier.height(CHIP_H.dp).clip(RoundedCornerShape(16.dp)).background(Color.White.copy(alpha = 0.12f))
                                .border(1.dp, Color.White.copy(alpha = 0.18f), RoundedCornerShape(16.dp)).padding(horizontal = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(m.first, null, tint = gold, modifier = Modifier.size(15.dp))
                            Spacer(Modifier.width(6.dp))
                            Text(m.second, fontFamily = ui, color = Color.White, fontSize = 12.5.sp, lineHeight = 1.2.em, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
        // collapsed title
        Box(
            Modifier.fillMaxWidth().absolutePadding(right = (20f + 44f + 12f).dp, left = (3 * 52f + 8f).dp, top = top + BAR_TOP.dp).height(44.dp).alpha(collapsedFade),
            contentAlignment = AbsoluteAlignment.CenterRight,
        ) {
            Text(
                title, maxLines = 1, overflow = TextOverflow.Ellipsis, textAlign = TextAlign.Right,
                style = LocalTextStyle.current.merge(TextStyle(fontFamily = Fonts.display, color = Color.White, fontSize = 20.sp, lineHeight = 1.3.em, shadow = shadow)),
            )
        }
        // top bar
        Row(
            Modifier.fillMaxWidth().absolutePadding(left = 16.dp, right = 16.dp, top = top + BAR_TOP.dp).height(44.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            GlassButton(Icons.AutoMirrored.Rounded.ArrowBack, onBack)
            Spacer(Modifier.weight(1f))
            GlassButton(Icons.Rounded.Tune, onSettings)
            Spacer(Modifier.width(8.dp))
            GlassButton(Icons.Rounded.CopyAll, onCopy)
            Spacer(Modifier.width(8.dp))
            GlassButton(null, {}) { FavoriteButton(favKey, 22.dp, Color.White) }
        }
        // progress
        Box(Modifier.align(Alignment.BottomCenter).fillMaxWidth().height(3.dp), contentAlignment = AbsoluteAlignment.CenterRight) {
            Box(Modifier.fillMaxWidth(progress.coerceIn(0f, 1f)).fillMaxHeight().background(Brush.horizontalGradient(listOf(gold.copy(alpha = 0.75f), gold))))
        }
    }
}


// ───────────────────────── Body pieces ─────────────────────────

@Composable
private fun Bismillah(palette: ReaderPalette, arabic: FontFamily, size: Float) {
    val color = if (palette.isDark) palette.gold else palette.primary
    Column(Modifier.fillMaxWidth().padding(start = 22.dp, end = 22.dp, top = 30.dp, bottom = 26.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.Center) {
            if (!palette.continuous) { EightPointStar(10.dp, palette.gold); Spacer(Modifier.width(14.dp)) }
            Text(BISMILLAH, fontFamily = arabic, fontSize = size.sp, lineHeight = 1.9.em, color = color, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center, letterSpacing = 0.sp, modifier = Modifier.weight(1f, fill = false))
            if (!palette.continuous) { Spacer(Modifier.width(14.dp)); EightPointStar(10.dp, palette.gold) }
        }
        if (!palette.continuous) { Spacer(Modifier.height(6.dp)); GoldHairline(palette.gold, 180.dp) }
    }
}

@Composable
private fun ModernDivider(number: Int?, line: Color, accent: Color, ui: FontFamily, topGap: Dp) {
    Row(Modifier.fillMaxWidth().padding(top = topGap, bottom = 22.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f).height(1.dp).background(line))
        if (number != null) {
            Box(
                Modifier.padding(horizontal = 12.dp).widthIn(min = 30.dp).height(26.dp).clip(RoundedCornerShape(13.dp))
                    .background(accent.copy(alpha = 0.08f)).padding(horizontal = 9.dp),
                contentAlignment = Alignment.Center,
            ) { Text(faDigits(number), fontFamily = ui, fontSize = 12.sp, lineHeight = 1.em, fontWeight = FontWeight.Bold, color = accent) }
        } else Spacer(Modifier.width(12.dp))
        Box(Modifier.weight(1f).height(1.dp).background(line))
    }
}

@Composable
private fun InstructionNote(text: String, palette: ReaderPalette, ui: FontFamily, fontSize: Float, modifier: Modifier) {
    val lines = text.split(LINE_SPLIT).map { it.trim() }.filter { it.isNotEmpty() }
    val size = max(13f, fontSize)
    Row(
        modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(palette.noteBackground)
            .border(1.5.dp, palette.noteBorder, RoundedCornerShape(14.dp)).padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(Icons.Outlined.Info, null, tint = palette.noteIcon, modifier = Modifier.padding(top = (size * 0.35f).dp).size(18.dp))
        Spacer(Modifier.width(10.dp))
        Column(Modifier.weight(1f)) {
            Text("توضیح", fontFamily = ui, fontSize = max(11f, size * 0.78f).sp, fontWeight = FontWeight.ExtraBold, color = palette.noteIcon, modifier = Modifier.fillMaxWidth().padding(bottom = 4.dp))
            for (l in lines) {
                if (URL_LINE.matches(l)) {
                    Text(l, textAlign = TextAlign.Right, fontSize = 11.sp, lineHeight = 1.8.em, color = palette.muted, style = LocalTextStyle.current.copy(textDirection = TextDirection.Ltr), modifier = Modifier.fillMaxWidth())
                } else {
                    Text(l, textAlign = TextAlign.Justify, fontFamily = ui, fontSize = size.sp, lineHeight = 1.95.em, color = palette.noteText, modifier = Modifier.fillMaxWidth())
                }
            }
        }
    }
}

@Composable
private fun RepeatPill(label: String, palette: ReaderPalette, ui: FontFamily) {
    Row(
        Modifier.clip(RoundedCornerShape(20.dp)).background(palette.gold.copy(alpha = 0.10f))
            .border(1.dp, palette.gold.copy(alpha = 0.45f), RoundedCornerShape(20.dp)).padding(horizontal = 12.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(Icons.Rounded.Repeat, null, tint = palette.gold, modifier = Modifier.size(14.dp))
        Spacer(Modifier.width(6.dp))
        Text(label, fontFamily = ui, fontSize = 12.5.sp, fontWeight = FontWeight.SemiBold, color = if (palette.isDark) palette.gold else palette.ink)
    }
}

@Composable
private fun Ending(kind: Kind, palette: ReaderPalette, ui: FontFamily) {
    Column(Modifier.fillMaxWidth().padding(bottom = 40.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Ltr {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.width(56.dp).height(1.dp).background(Brush.horizontalGradient(listOf(palette.gold.copy(alpha = 0f), palette.gold.copy(alpha = 0.55f)))))
                Spacer(Modifier.width(10.dp))
                EightPointStar(9.dp, palette.gold.copy(alpha = 0.6f))
                Spacer(Modifier.width(8.dp))
                EightPointStar(15.dp, palette.gold)
                Spacer(Modifier.width(8.dp))
                EightPointStar(9.dp, palette.gold.copy(alpha = 0.6f))
                Spacer(Modifier.width(10.dp))
                Box(Modifier.width(56.dp).height(1.dp).background(Brush.horizontalGradient(listOf(palette.gold.copy(alpha = 0.55f), palette.gold.copy(alpha = 0f)))))
            }
        }
        Spacer(Modifier.height(12.dp))
        Box(
            Modifier.clip(RoundedCornerShape(20.dp)).background(palette.gold.copy(alpha = if (palette.isDark) 0.10f else 0.08f))
                .border(1.dp, palette.gold.copy(alpha = 0.35f), RoundedCornerShape(20.dp)).padding(horizontal = 16.dp, vertical = 6.dp)
        ) {
            Text(
                if (kind == Kind.QURAN) "صَدَقَ اللّٰهُ الْعَلِيُّ الْعَظِيمُ" else "التماس دعا",
                fontFamily = ui, fontSize = 12.5.sp, fontWeight = FontWeight.SemiBold,
                color = if (palette.isDark) palette.gold else palette.muted,
            )
        }
    }
}

/** _ReaderFab — sits bottom-left (startFloat in an LTR scaffold). */
@Composable
private fun ReaderFab(palette: ReaderPalette, onClick: () -> Unit) {
    val dark = palette.isDark
    val accent = if (dark) palette.gold else palette.primary
    val shape = RoundedCornerShape(28.dp)
    Tile(
        Modifier.height(54.dp), shape = shape,
        color = if (dark) Color(0xff0c1d19).copy(alpha = 0.86f) else Color.White.copy(alpha = 0.86f),
        border = BorderStroke(1.dp, if (dark) palette.gold.copy(alpha = 0.28f) else BrandC.teal.copy(alpha = 0.10f)),
        shadows = listOf(ShadowSpec((if (dark) Color.Black else BrandC.tealDeep).copy(alpha = if (dark) 0.5f else 0.16f), 24.dp, 10.dp)),
        scale = 0.94f, onClick = onClick,
    ) {
        Ltr {
            Row(Modifier.fillMaxHeight().padding(start = 7.dp, top = 7.dp, end = 18.dp, bottom = 7.dp), verticalAlignment = Alignment.CenterVertically) {
                Box(
                    Modifier.size(40.dp).clip(CircleShape)
                        .background(trbl(if (dark) listOf(Color(0xff1a8a77), Color(0xff0d5247)) else listOf(BrandC.tealBright, BrandC.tealDeep))),
                    contentAlignment = Alignment.Center,
                ) { Icon(Icons.Rounded.Tune, null, tint = Color.White, modifier = Modifier.size(20.dp)) }
                Spacer(Modifier.width(10.dp))
                Text("Aa", fontSize = 18.sp, lineHeight = 1.1.em, fontWeight = FontWeight.ExtraBold, color = accent)
            }
        }
    }
}

// ───────────────────────── Sheets ─────────────────────────

@Composable
private fun SheetHandle(p: ReaderPalette) {
    Box(Modifier.fillMaxWidth().padding(top = 12.dp, bottom = 16.dp), contentAlignment = Alignment.Center) {
        Box(Modifier.width(42.dp).height(4.5.dp).clip(RoundedCornerShape(3.dp)).background(p.muted.copy(alpha = 0.35f)))
    }
}

@Composable
private fun SheetHeader(p: ReaderPalette, ui: FontFamily, eyebrow: String, title: String, icon: ImageVector) {
    val dark = p.isDark
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(
            Modifier.size(46.dp).clip(RoundedCornerShape(16.dp))
                .background(trbl(if (dark) listOf(Color(0xff16705f), Color(0xff0a3d35)) else listOf(BrandC.tealBright, BrandC.tealDeep)))
                .border(1.dp, BrandC.gold.copy(alpha = 0.45f), RoundedCornerShape(16.dp)),
            contentAlignment = Alignment.Center,
        ) { Icon(icon, null, tint = BrandC.goldLight, modifier = Modifier.size(21.dp)) }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                EightPointStar(8.dp, p.gold)
                Spacer(Modifier.width(6.dp))
                Text(eyebrow, fontFamily = ui, fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = p.gold)
            }
            Spacer(Modifier.height(2.dp))
            Text(title, fontFamily = Fonts.display, fontSize = 21.sp, lineHeight = 1.35.em, color = p.ink)
        }
    }
}

@Composable
private fun SheetCard(p: ReaderPalette, padding: PaddingValues = PaddingValues(start = 14.dp, top = 12.dp, end = 14.dp, bottom = 14.dp), content: @Composable ColumnScope.() -> Unit) {
    val dark = p.isDark
    Column(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp))
            .background(if (dark) Color.White.copy(alpha = 0.04f) else p.ink.copy(alpha = 0.03f))
            .border(1.dp, if (dark) p.gold.copy(alpha = 0.14f) else p.ink.copy(alpha = 0.07f), RoundedCornerShape(20.dp))
            .padding(padding),
        content = content,
    )
}

@Composable
private fun SheetTile(icon: ImageVector, label: String, p: ReaderPalette, ui: FontFamily, onClick: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).clickable(onClick = onClick).padding(horizontal = 12.dp, vertical = 9.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            Modifier.size(38.dp).clip(RoundedCornerShape(13.dp)).background(p.gold.copy(alpha = 0.12f))
                .border(1.dp, p.gold.copy(alpha = 0.3f), RoundedCornerShape(13.dp)),
            contentAlignment = Alignment.Center,
        ) { Icon(icon, null, tint = p.gold, modifier = Modifier.size(19.dp)) }
        Spacer(Modifier.width(12.dp))
        Text(label, fontFamily = ui, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = p.ink, modifier = Modifier.weight(1f))
        Icon(Icons.Rounded.ChevronRight, null, tint = p.muted.copy(alpha = 0.7f), modifier = Modifier.size(20.dp))
    }
}

@Composable
private fun SheetSectionTitle(icon: ImageVector, text: String, p: ReaderPalette, ui: FontFamily, trailing: (@Composable () -> Unit)? = null) {
    Row(Modifier.fillMaxWidth().padding(bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, null, tint = p.gold, modifier = Modifier.size(17.dp))
        Spacer(Modifier.width(7.dp))
        Text(text, fontFamily = ui, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, color = p.ink)
        Spacer(Modifier.weight(1f))
        trailing?.invoke()
    }
}

@Composable
private fun ReaderSettings(p0: ReaderPalette, ui: FontFamily, fontSize: Float, onFont: (Float) -> Unit) {
    val p = ReaderPalette.resolve(AppState.readerTheme, AppState.dark)
    val accent = if (p.isDark) p.gold else p.primary
    Column(
        Modifier.fillMaxWidth().background(p.sheet).navigationBarsPadding().verticalScroll(rememberScrollState())
            .padding(start = 18.dp, end = 18.dp, bottom = 18.dp)
    ) {
        SheetHandle(p)
        SheetHeader(p, ui, "متن و نمایش", "تنظیمات مطالعه", Icons.Rounded.Tune)
        Spacer(Modifier.height(16.dp))
        SheetCard(p) {
            SheetSectionTitle(Icons.Rounded.FormatSize, "اندازهٔ متن", p, ui) {
                Box(Modifier.clip(RoundedCornerShape(12.dp)).background(accent.copy(alpha = 0.12f)).padding(horizontal = 10.dp, vertical = 2.dp)) {
                    Text(faDigits(fontSize.roundToInt()), fontFamily = ui, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, color = accent)
                }
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                StepButton("A-", false, p, fontSize > AppState.MIN_FONT) { onFont(fontSize - 1) }
                Slider(
                    value = fontSize, onValueChange = { onFont(it) },
                    valueRange = AppState.MIN_FONT..AppState.MAX_FONT, steps = (AppState.MAX_FONT - AppState.MIN_FONT).toInt() - 1,
                    colors = SliderDefaults.colors(
                        thumbColor = accent, activeTrackColor = accent, inactiveTrackColor = accent.copy(alpha = 0.18f),
                        activeTickColor = Color.White.copy(alpha = 0.5f), inactiveTickColor = accent.copy(alpha = 0.4f),
                    ),
                    modifier = Modifier.weight(1f).padding(horizontal = 6.dp),
                )
                StepButton("A+", true, p, fontSize < AppState.MAX_FONT) { onFont(fontSize + 1) }
            }
        }
        Spacer(Modifier.height(12.dp))
        SheetCard(p) {
            SheetSectionTitle(Icons.Rounded.FormatLineSpacing, "فاصلهٔ سطرها", p, ui)
            Segmented(p, ui, listOf(1.9f to "فشرده", 2.2f to "متعادل", 2.5f to "باز"), AppState.lineHeight) { AppState.setLine(it) }
        }
        Spacer(Modifier.height(12.dp))
        SheetCard(p) {
            SheetSectionTitle(Icons.Outlined.Palette, "حالت نمایش", p, ui)
            Row {
                listOf(
                    Triple(ReaderTheme.AUTO, "خودکار", null),
                    Triple(ReaderTheme.LIGHT, "روشن", ReaderPalette.light),
                    Triple(ReaderTheme.SEPIA, "کرم", ReaderPalette.sepia),
                    Triple(ReaderTheme.NIGHT, "شب", ReaderPalette.night),
                ).forEach { (mode, label, preview) ->
                    Box(Modifier.weight(1f).padding(horizontal = 3.dp)) {
                        ThemeOption(label, preview, AppState.readerTheme == mode, p, ui) { AppState.applyReaderTheme(mode) }
                    }
                }
            }
        }
        Spacer(Modifier.height(12.dp))
        SheetCard(p, PaddingValues(start = 14.dp, top = 10.dp, end = 10.dp, bottom = 10.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Rounded.Translate, null, tint = p.gold, modifier = Modifier.size(17.dp))
                Spacer(Modifier.width(7.dp))
                Column(Modifier.weight(1f)) {
                    Text("نمایش ترجمه", fontFamily = ui, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, color = p.ink)
                    Spacer(Modifier.height(2.dp))
                    Text("توضیحات و دستورها همیشه نمایش داده می‌شوند", fontFamily = ui, fontSize = 11.5.sp, lineHeight = 1.5.em, color = p.muted)
                }
                Switch(
                    checked = AppState.showTranslation, onCheckedChange = { AppState.setTranslation(it) },
                    colors = SwitchDefaults.colors(checkedThumbColor = Color.White, checkedTrackColor = accent, checkedBorderColor = accent),
                )
            }
        }
    }
}

@Composable
private fun StepButton(label: String, big: Boolean, p: ReaderPalette, enabled: Boolean, onClick: () -> Unit) {
    Tile(
        Modifier.size(44.dp), shape = RoundedCornerShape(14.dp), color = p.sheet,
        border = BorderStroke(1.dp, p.gold.copy(alpha = 0.4f)), scale = 0.9f, onClick = if (enabled) onClick else null,
    ) {
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Text(label, fontSize = if (big) 17.sp else 13.sp, fontWeight = FontWeight.ExtraBold, color = if (enabled) p.ink else p.muted.copy(alpha = 0.5f), style = LocalTextStyle.current.copy(textDirection = TextDirection.Ltr))
        }
    }
}

@Composable
private fun Segmented(p: ReaderPalette, ui: FontFamily, options: List<Pair<Float, String>>, value: Float, onChange: (Float) -> Unit) {
    val dark = p.isDark
    val index = options.indexOfFirst { kotlin.math.abs(it.first - value) < 0.01f }
    val pos by animateFloatAsState(index.coerceAtLeast(0).toFloat(), tween(320), label = "seg")
    Box(
        Modifier.fillMaxWidth().height(46.dp).clip(RoundedCornerShape(23.dp))
            .background(if (dark) Color.White.copy(alpha = 0.05f) else BrandC.teal.copy(alpha = 0.06f))
            .border(1.dp, if (dark) p.gold.copy(alpha = 0.14f) else p.ink.copy(alpha = 0.07f), RoundedCornerShape(23.dp)).padding(4.dp)
    ) {
        BoxWithConstraints(Modifier.fillMaxSize()) {
            val w = maxWidth / options.size
            if (index >= 0) {
                Box(
                    Modifier.offset(x = w * pos).width(w).fillMaxHeight().clip(RoundedCornerShape(23.dp))
                        .background(trbl(if (dark) listOf(Color(0xff16705f), Color(0xff0c4a40)) else listOf(BrandC.tealBright, BrandC.teal)))
                        .border(1.dp, BrandC.gold.copy(alpha = 0.45f), RoundedCornerShape(23.dp))
                )
            }
            Row(Modifier.fillMaxSize()) {
                options.forEach { (v, label) ->
                    val sel = kotlin.math.abs(v - value) < 0.01f
                    Box(
                        Modifier.weight(1f).fillMaxHeight().clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onChange(v) },
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(label, fontFamily = ui, fontSize = 13.sp, fontWeight = if (sel) FontWeight.ExtraBold else FontWeight.SemiBold, color = if (sel) Color.White else p.translation)
                    }
                }
            }
        }
    }
}

@Composable
private fun ThemeOption(label: String, preview: ReaderPalette?, selected: Boolean, palette: ReaderPalette, ui: FontFamily, onClick: () -> Unit) {
    val accent = if (palette.isDark) palette.gold else palette.primary
    Tile(
        Modifier.fillMaxWidth(), shape = RoundedCornerShape(18.dp),
        color = if (selected) accent.copy(alpha = 0.10f) else Color.Transparent,
        border = BorderStroke(if (selected) 1.6.dp else 1.dp, if (selected) accent.copy(alpha = 0.8f) else palette.muted.copy(alpha = 0.22f)),
        scale = 0.94f, onClick = onClick,
    ) {
        Column(Modifier.fillMaxWidth().padding(start = 4.dp, top = 10.dp, end = 4.dp, bottom = 8.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Box {
                Box(
                    Modifier.size(40.dp).clip(CircleShape)
                        .background(
                            if (preview == null) Brush.horizontalGradient(0f to Color(0xfffaf6ef), 0.5f to Color(0xfffaf6ef), 0.5f to Color(0xff0b1513), 1f to Color(0xff0b1513))
                            else Brush.horizontalGradient(listOf(preview.background, preview.background))
                        )
                        .border(1.dp, palette.muted.copy(alpha = 0.35f), CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    if (preview == null) Icon(Icons.Rounded.BrightnessAuto, null, tint = palette.gold, modifier = Modifier.size(17.dp))
                    else Text("ع", fontFamily = Fonts.family("Amiri"), fontSize = 17.sp, lineHeight = 1.2.em, color = preview.ink)
                }
                if (selected) {
                    Box(
                        Modifier.align(AbsoluteAlignment.BottomRight).offsetAbs(4.dp, 3.dp).size(18.dp).clip(CircleShape).background(accent)
                            .border(2.dp, palette.sheet, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) { Icon(Icons.Rounded.Check, null, tint = if (palette.isDark) palette.sheet else Color.White, modifier = Modifier.size(11.dp)) }
                }
            }
            Spacer(Modifier.height(7.dp))
            Text(label, fontFamily = ui, fontSize = 12.sp, fontWeight = if (selected) FontWeight.ExtraBold else FontWeight.SemiBold, color = if (selected) accent else palette.ink)
        }
    }
}

private fun Modifier.offsetAbs(x: Dp, y: Dp) = this.absoluteOffset(x = x, y = y)
