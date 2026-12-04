package ir.mafatih.mafatih_yamani

import android.widget.Toast
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.max
import kotlin.math.roundToInt

private const val BISMILLAH = "بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ"
private val STRIP_MARKS = Regex("[\\u064B-\\u065F\\u0670\\u0640\\u06D6-\\u06ED\\s\\[\\]«»()]")
private val PARA_SPLIT = Regex("\\n\\s*\\n")
private val WORDS = Regex("\\s+")

private fun kindLabel(k: Kind) = when (k) { Kind.DUA -> "دعا"; Kind.ZIYARAT -> "زیارت"; Kind.AMAL -> "اعمال"; Kind.QURAN -> "قرآن کریم" }
private fun kindGlyph(k: Kind) = when (k) { Kind.DUA -> "دعاء"; Kind.ZIYARAT -> "زيارة"; Kind.AMAL -> "أعمال"; Kind.QURAN -> "القرآن" }

@Composable
fun ReaderScreen(e: Entry) {
    val ctx = LocalContext.current
    val clipboard = LocalClipboardManager.current
    val haptic = LocalHapticFeedback.current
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
    val source = if (e.kind == Kind.QURAN) (if (e.arabicName.isEmpty()) "" else "سُورَةُ ${e.arabicName} · ${e.versesCount} آیه") else e.source
    val sections = e.sections
    val numbers = remember(e) { var n = 0; sections.map { if (it.isInstruction) null else ++n } }
    val showBismillah = remember(e) {
        if (e.kind == Kind.AMAL) false else {
            val first = sections.firstOrNull { !it.isInstruction }
            first != null && !STRIP_MARKS.replace(first.arabic, "").startsWith("بسم")
        }
    }
    val (count, minutes) = remember(e) {
        var words = 0
        for (s in sections) if (s.arabic.isNotBlank()) words += s.arabic.trim().split(WORDS).size
        numbers.count { it != null } to max(1, (words / 110.0).roundToInt())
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
        Toast.makeText(ctx, msg, Toast.LENGTH_SHORT).show()
    }

    val progress by remember {
        derivedStateOf {
            val info = state.layoutInfo
            val total = info.totalItemsCount
            if (total <= 1) 0f else {
                val first = state.firstVisibleItemIndex
                val size = info.visibleItemsInfo.firstOrNull()?.size?.coerceAtLeast(1) ?: 1
                val frac = first + state.firstVisibleItemScrollOffset.toFloat() / size
                val visible = info.visibleItemsInfo.size.coerceAtLeast(1)
                (frac / (total - visible + 1).coerceAtLeast(1)).coerceIn(0f, 1f).let { if (!state.canScrollForward) 1f else it }
            }
        }
    }
    val collapsed by remember { derivedStateOf { state.firstVisibleItemIndex > 0 } }

    Box(Modifier.fillMaxSize().background(palette.background)) {
        LazyColumn(state = state, modifier = Modifier.fillMaxSize()) {
            item {
                ReaderHero(e, palette, title, source, count, minutes, onBack = { Nav.pop() }, onCopy = { copy(allText(), "متن با موفقیت کپی شد.") }, onSettings = { showSettings = true })
            }
            if (showBismillah) item {
                Column(Modifier.fillMaxWidth().padding(top = 26.dp, bottom = 4.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(BISMILLAH, fontFamily = arabic, fontSize = (fontSize + 4).sp, color = palette.primary, textAlign = TextAlign.Center, lineHeight = ((fontSize + 4) * 1.9f).sp)
                    Spacer(Modifier.height(8.dp))
                    GoldHairline(palette.gold, 110.dp)
                }
            }
            itemsIndexed(sections) { i, s ->
                Column(Modifier.fillMaxWidth().padding(horizontal = 18.dp)) {
                    if (i > 0 || showBismillah) {
                        if (palette.continuous && !s.isInstruction && !sections[i - (if (i > 0) 1 else 0)].isInstruction && i > 0) SectionSeparator(palette.gold)
                        else Spacer(Modifier.height(18.dp))
                    } else Spacer(Modifier.height(22.dp))
                    val clickMod = Modifier.combinedClickable(
                        interactionSource = remember { MutableInteractionSource() }, indication = null,
                        onClick = {}, onLongClick = { haptic.performHapticFeedback(HapticFeedbackType.LongPress); actionSection = s },
                    )
                    if (s.isInstruction) {
                        InstructionNote(s.translation.trim(), palette, fontSize, clickMod)
                    } else {
                        val card = !palette.continuous
                        Column(
                            Modifier.fillMaxWidth()
                                .then(if (card) Modifier.clip(RoundedCornerShape(22.dp)).background(palette.sheet).border(1.dp, palette.gold.copy(alpha = 0.12f), RoundedCornerShape(22.dp)).padding(18.dp) else Modifier)
                                .then(clickMod)
                                .animateContentSize()
                        ) {
                            val n = numbers[i]
                            if (n != null && sections.size > 2 && !palette.continuous) {
                                Box(Modifier.fillMaxWidth().padding(bottom = 10.dp), contentAlignment = Alignment.Center) { NumberBadge(n, palette.gold, font = ui) }
                            }
                            val repeat = s.repeatLabel?.trim().orEmpty()
                            if (repeat.isNotEmpty()) {
                                Box(Modifier.fillMaxWidth().padding(bottom = 12.dp), contentAlignment = Alignment.Center) {
                                    Row(
                                        Modifier.clip(RoundedCornerShape(16.dp)).background(palette.gold.copy(alpha = if (palette.isDark) 0.14f else 0.1f))
                                            .border(1.dp, palette.gold.copy(alpha = 0.35f), RoundedCornerShape(16.dp)).padding(horizontal = 12.dp, vertical = 4.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                    ) {
                                        Icon(Icons.Rounded.Repeat, null, tint = palette.gold, modifier = Modifier.size(14.dp))
                                        Spacer(Modifier.width(5.dp))
                                        Text(repeat, color = palette.gold, fontFamily = ui, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                                    }
                                }
                            }
                            val arabicSize = fontSize + 3
                            s.arabic.split(PARA_SPLIT).map { it.trim() }.filter { it.isNotEmpty() }.forEachIndexed { pi, p ->
                                Text(
                                    p, fontFamily = arabic, color = palette.ink, fontSize = arabicSize.sp, lineHeight = (arabicSize * lh).sp,
                                    fontWeight = FontWeight.Medium, textAlign = TextAlign.Center,
                                    modifier = Modifier.fillMaxWidth().padding(top = if (pi == 0) 0.dp else (arabicSize * 0.15f).dp),
                                )
                            }
                            if (trVisible(s)) {
                                if (palette.continuous) Spacer(Modifier.height(16.dp))
                                else Box(Modifier.fillMaxWidth().padding(vertical = 14.dp), contentAlignment = Alignment.Center) { GoldHairline(palette.gold, 120.dp) }
                                val ts = max(13f, fontSize * 0.68f)
                                Text(
                                    s.translation.trim(), fontFamily = ui, color = palette.translation, fontSize = ts.sp,
                                    lineHeight = (ts * max(1.9f, lh - 0.25f)).sp, textAlign = TextAlign.Justify, modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }
                }
            }
            item { Ending(e.kind, palette) }
            item { Spacer(Modifier.navigationBarsPadding().height(90.dp)) }
        }

        // collapsed top bar + reading progress
        AnimatedVisibility(collapsed, enter = fadeIn(), exit = fadeOut()) {
            Column(Modifier.fillMaxWidth().background(Brush.linearGradient(palette.headerGradient))) {
                Row(Modifier.statusBarsPadding().padding(horizontal = 8.dp, vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
                    RoundIconButton(Icons.AutoMirrored.Rounded.ArrowBack, { Nav.pop() }, size = 38.dp)
                    Spacer(Modifier.width(10.dp))
                    Text(title, color = Color.White, fontFamily = ui, fontSize = 16.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
                    FavButton(e.key, palette)
                    Spacer(Modifier.width(6.dp))
                    RoundIconButton(Icons.Rounded.TextFields, { showSettings = true }, size = 38.dp)
                }
                Box(Modifier.fillMaxWidth().height(2.5.dp).background(Color.White.copy(alpha = 0.1f))) {
                    Box(Modifier.fillMaxWidth(progress).fillMaxHeight().background(palette.headerGold))
                }
            }
        }

        // FAB «تنظیم متن»
        Row(
            Modifier.align(Alignment.BottomStart).navigationBarsPadding().padding(18.dp)
                .clip(RoundedCornerShape(26.dp)).background(Brush.linearGradient(palette.headerGradient))
                .clickable { showSettings = true }.padding(horizontal = 16.dp, vertical = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(Icons.Rounded.TextFields, null, tint = palette.headerGold, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(8.dp))
            Text("تنظیم متن", color = Color.White, fontFamily = ui, fontSize = 13.sp, fontWeight = FontWeight.Bold)
        }
    }

    if (showSettings) {
        ModalBottomSheet(onDismissRequest = { showSettings = false }, containerColor = palette.sheet, dragHandle = { SheetHandle(palette) }) {
            ReaderSettings(palette, fontSize) { v -> fontSize = v; AppState.setFontSize(e.kind, v) }
        }
    }
    val act = actionSection
    if (act != null) {
        ModalBottomSheet(onDismissRequest = { actionSection = null }, containerColor = palette.sheet, dragHandle = { SheetHandle(palette) }) {
            Column(Modifier.padding(horizontal = 18.dp).padding(bottom = 26.dp)) {
                SheetHeader(palette, if (act.isInstruction) "توضیح" else "این بخش", "گزینه‌های کپی", Icons.Rounded.ContentCopy)
                SheetTile(Icons.Rounded.ContentCopy, if (act.isInstruction) "کپی متن" else "کپی این بخش", palette) { copy(sectionText(act), "بخش کپی شد."); actionSection = null }
                if (!act.isInstruction) SheetTile(Icons.Rounded.Translate, "کپی فقط متن عربی", palette) { copy(sectionText(act, true), "متن عربی کپی شد."); actionSection = null }
                SheetTile(Icons.Rounded.LibraryBooks, "کپی کل متن", palette) { copy(allText(), "متن با موفقیت کپی شد."); actionSection = null }
            }
        }
    }
}

@Composable
private fun FavButton(key: String, palette: ReaderPalette) {
    val fav = AppState.isFav(key)
    RoundIconButton(if (fav) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder, { AppState.toggleFav(key) }, tint = if (fav) Color(0xffff8fa3) else Color.White, size = 38.dp)
}

@Composable
private fun ReaderHero(e: Entry, palette: ReaderPalette, title: String, source: String, count: Int, minutes: Int, onBack: () -> Unit, onCopy: () -> Unit, onSettings: () -> Unit) {
    val ui = LocalUiFont.current
    Box(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(bottomStart = 30.dp, bottomEnd = 30.dp)).background(Brush.linearGradient(palette.headerGradient))
    ) {
        PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.06f))
        Text(
            kindGlyph(e.kind), fontFamily = LocalArabicFont.current, fontSize = 70.sp, fontWeight = FontWeight.Bold, maxLines = 1,
            color = palette.headerGold.copy(alpha = 0.12f), modifier = Modifier.align(Alignment.BottomEnd).padding(end = 14.dp),
        )
        Column(Modifier.statusBarsPadding().padding(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 24.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                RoundIconButton(Icons.AutoMirrored.Rounded.ArrowBack, onBack, size = 40.dp)
                Spacer(Modifier.weight(1f))
                FavButton(e.key, palette)
                Spacer(Modifier.width(8.dp))
                RoundIconButton(Icons.Rounded.ContentCopy, onCopy, size = 38.dp)
                Spacer(Modifier.width(8.dp))
                RoundIconButton(Icons.Rounded.Tune, onSettings, size = 38.dp)
            }
            Spacer(Modifier.height(18.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                EightPointStar(8.dp, palette.headerGold)
                Spacer(Modifier.width(6.dp))
                Text(kindLabel(e.kind), color = palette.headerGold, fontFamily = ui, fontSize = 12.5.sp, fontWeight = FontWeight.Bold)
            }
            Spacer(Modifier.height(4.dp))
            Text(title, color = Color.White, fontFamily = ui, fontSize = 25.sp, lineHeight = 38.sp, fontWeight = FontWeight.ExtraBold)
            if (source.isNotBlank()) {
                Spacer(Modifier.height(4.dp))
                Text(source, color = Color.White.copy(alpha = 0.7f), fontFamily = ui, fontSize = 12.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
            }
            Spacer(Modifier.height(14.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                if (count > 0) {
                    if (e.kind == Kind.QURAN) HeroChip("${faDigits(count)} آیه", Icons.Rounded.AutoStories, palette.headerGold)
                    else HeroChip("${faDigits(count)} بخش", Icons.Rounded.Layers, palette.headerGold)
                    HeroChip("حدود ${faDigits(minutes)} دقیقه", Icons.Rounded.Schedule, palette.headerGold)
                }
            }
        }
    }
}

@Composable
private fun InstructionNote(text: String, palette: ReaderPalette, fontSize: Float, modifier: Modifier) {
    if (text.isEmpty()) return
    val ts = max(13f, fontSize * 0.68f)
    Row(
        modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(palette.noteBackground)
            .border(1.dp, palette.noteBorder, RoundedCornerShape(18.dp)).padding(14.dp),
    ) {
        Icon(Icons.Rounded.Info, null, tint = palette.noteIcon, modifier = Modifier.size(18.dp).padding(top = 2.dp))
        Spacer(Modifier.width(10.dp))
        Text(
            text, color = palette.noteText, fontFamily = LocalUiFont.current, fontSize = ts.sp, lineHeight = (ts * 1.95f).sp,
            textAlign = TextAlign.Justify, modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun Ending(kind: Kind, palette: ReaderPalette) {
    Column(Modifier.fillMaxWidth().padding(top = 34.dp, bottom = 40.dp), horizontalAlignment = Alignment.CenterHorizontally) {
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
        Spacer(Modifier.height(12.dp))
        Box(
            Modifier.clip(RoundedCornerShape(20.dp)).background(palette.gold.copy(alpha = if (palette.isDark) 0.10f else 0.08f))
                .border(1.dp, palette.gold.copy(alpha = 0.35f), RoundedCornerShape(20.dp)).padding(horizontal = 16.dp, vertical = 6.dp)
        ) {
            Text(
                if (kind == Kind.QURAN) "صَدَقَ اللّٰهُ الْعَلِيُّ الْعَظِيمُ" else "التماس دعا",
                fontFamily = LocalUiFont.current, fontSize = 12.5.sp, fontWeight = FontWeight.SemiBold,
                color = if (palette.isDark) palette.gold else palette.muted,
            )
        }
    }
}

// ───────────────────────── Sheets ─────────────────────────

@Composable
private fun SheetHandle(p: ReaderPalette) {
    Box(Modifier.padding(vertical = 10.dp).width(40.dp).height(4.dp).clip(CircleShape).background(p.muted.copy(alpha = 0.4f)))
}

@Composable
private fun SheetHeader(p: ReaderPalette, eyebrow: String, title: String, icon: ImageVector) {
    Row(Modifier.padding(bottom = 16.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(42.dp).clip(RoundedCornerShape(14.dp)).background(p.primary.copy(alpha = 0.12f)), contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = p.primary, modifier = Modifier.size(22.dp))
        }
        Spacer(Modifier.width(12.dp))
        Column {
            Text(eyebrow, color = p.gold, fontSize = 12.sp, fontWeight = FontWeight.Bold, fontFamily = LocalUiFont.current)
            Text(title, color = p.ink, fontSize = 18.sp, fontWeight = FontWeight.ExtraBold, fontFamily = LocalUiFont.current)
        }
    }
}

@Composable
private fun SheetTile(icon: ImageVector, label: String, p: ReaderPalette, onClick: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().padding(vertical = 4.dp).clip(RoundedCornerShape(16.dp)).background(p.background)
            .clickable(onClick = onClick).padding(horizontal = 14.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, null, tint = p.primary, modifier = Modifier.size(20.dp))
        Spacer(Modifier.width(12.dp))
        Text(label, color = p.ink, fontSize = 14.5.sp, fontWeight = FontWeight.SemiBold, fontFamily = LocalUiFont.current)
    }
}

@Composable
private fun SectionLabel(icon: ImageVector, text: String, p: ReaderPalette) {
    Row(Modifier.padding(top = 18.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, null, tint = p.gold, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(8.dp))
        Text(text, color = p.ink, fontSize = 14.sp, fontWeight = FontWeight.Bold, fontFamily = LocalUiFont.current)
    }
}

@Composable
private fun ReaderSettings(p: ReaderPalette, fontSize: Float, onFont: (Float) -> Unit) {
    val ui = LocalUiFont.current
    Column(Modifier.padding(horizontal = 18.dp).padding(bottom = 28.dp)) {
        SheetHeader(p, "متن و نمایش", "تنظیمات مطالعه", Icons.Rounded.TextFields)

        SectionLabel(Icons.Rounded.FormatSize, "اندازهٔ متن", p)
        Row(verticalAlignment = Alignment.CenterVertically) {
            StepButton("ا", false, p, fontSize > AppState.MIN_FONT) { onFont((fontSize - 1).coerceAtLeast(AppState.MIN_FONT)) }
            Slider(
                value = fontSize, onValueChange = { onFont(it.roundToInt().toFloat()) },
                valueRange = AppState.MIN_FONT..AppState.MAX_FONT, steps = (AppState.MAX_FONT - AppState.MIN_FONT).toInt() - 1,
                colors = SliderDefaults.colors(thumbColor = p.primary, activeTrackColor = p.primary, inactiveTrackColor = p.primary.copy(alpha = 0.15f), activeTickColor = Color.Transparent, inactiveTickColor = Color.Transparent),
                modifier = Modifier.weight(1f).padding(horizontal = 10.dp),
            )
            StepButton("ا", true, p, fontSize < AppState.MAX_FONT) { onFont((fontSize + 1).coerceAtMost(AppState.MAX_FONT)) }
        }
        Text(faDigits(fontSize.roundToInt()), color = p.muted, fontSize = 12.sp, fontFamily = ui, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.Center)

        SectionLabel(Icons.Rounded.FormatLineSpacing, "فاصلهٔ سطرها", p)
        Segmented(p, listOf(1.9f to "فشرده", 2.2f to "متعادل", 2.5f to "باز"), AppState.lineHeight) { AppState.setLine(it) }

        SectionLabel(Icons.Rounded.Palette, "حالت نمایش", p)
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            listOf(
                Triple(ReaderTheme.AUTO, "خودکار", null),
                Triple(ReaderTheme.LIGHT, "روشن", ReaderPalette.light),
                Triple(ReaderTheme.SEPIA, "کرم", ReaderPalette.sepia),
                Triple(ReaderTheme.NIGHT, "شب", ReaderPalette.night),
            ).forEach { (mode, label, preview) ->
                val sel = AppState.readerTheme == mode
                Column(
                    Modifier.weight(1f).clip(RoundedCornerShape(16.dp))
                        .border(if (sel) 2.dp else 1.dp, if (sel) p.primary else p.muted.copy(alpha = 0.25f), RoundedCornerShape(16.dp))
                        .clickable { AppState.applyReaderTheme(mode) }.padding(vertical = 10.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    val bg = preview?.background
                    Box(
                        Modifier.size(38.dp).clip(CircleShape)
                            .background(if (bg != null) Brush.linearGradient(listOf(bg, bg)) else Brush.linearGradient(listOf(ReaderPalette.sepia.background, ReaderPalette.night.background)))
                            .border(1.dp, p.muted.copy(alpha = 0.3f), CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (preview != null) Text("ع", color = preview.ink, fontFamily = LocalArabicFont.current, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                        else Icon(Icons.Rounded.BrightnessAuto, null, tint = AppColors.gold, modifier = Modifier.size(18.dp))
                    }
                    Spacer(Modifier.height(6.dp))
                    Text(label, color = if (sel) p.primary else p.ink, fontSize = 12.sp, fontWeight = if (sel) FontWeight.Bold else FontWeight.Medium, fontFamily = ui)
                }
            }
        }

        Spacer(Modifier.height(18.dp))
        Row(
            Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(p.background).padding(horizontal = 14.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(Icons.Rounded.Translate, null, tint = p.gold, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f)) {
                Text("نمایش ترجمه", color = p.ink, fontSize = 14.sp, fontWeight = FontWeight.Bold, fontFamily = ui)
                Text("توضیحات و دستورها همیشه نمایش داده می‌شوند", color = p.muted, fontSize = 11.5.sp, fontFamily = ui)
            }
            Switch(
                checked = AppState.showTranslation, onCheckedChange = { AppState.setTranslation(it) },
                colors = SwitchDefaults.colors(checkedThumbColor = Color.White, checkedTrackColor = p.primary),
            )
        }
    }
}

@Composable
private fun StepButton(label: String, big: Boolean, p: ReaderPalette, enabled: Boolean, onClick: () -> Unit) {
    Box(
        Modifier.size(42.dp).clip(CircleShape).background(p.primary.copy(alpha = if (enabled) 0.12f else 0.05f))
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Text(label, color = p.primary.copy(alpha = if (enabled) 1f else 0.35f), fontSize = if (big) 22.sp else 14.sp, fontWeight = FontWeight.Bold, fontFamily = LocalUiFont.current)
    }
}

@Composable
private fun Segmented(p: ReaderPalette, options: List<Pair<Float, String>>, value: Float, onChange: (Float) -> Unit) {
    Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(p.background).padding(4.dp)) {
        options.forEach { (v, label) ->
            val sel = kotlin.math.abs(v - value) < 0.01f
            Box(
                Modifier.weight(1f).clip(RoundedCornerShape(12.dp)).background(if (sel) p.primary else Color.Transparent)
                    .clickable { onChange(v) }.padding(vertical = 10.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(label, color = if (sel) Color.White else p.ink, fontSize = 13.sp, fontWeight = FontWeight.Bold, fontFamily = LocalUiFont.current)
            }
        }
    }
}
