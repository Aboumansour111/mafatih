package ir.mafatih.mafatih_yamani

import android.content.Intent
import android.net.Uri
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.scale
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLinkStyles
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.withLink
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

// ───────────────────────── Dhikr counter ─────────────────────────

private val DHIKR_PRESETS = listOf(
    "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ الْأَئِمَّةِ وَالْمَهْدِيِّينَ وَسَلِّمْ تَسْلِيمًا",
    "اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ",
    "سُبْحَانَ اللَّهِ",
    "الْحَمْدُ لِلَّهِ",
    "اللَّهُ أَكْبَرُ",
    "أَسْتَغْفِرُ اللَّهَ",
    "لَا إِلٰهَ إِلَّا اللَّهُ",
    "يَا عَلِيُّ",
    "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ",
)
private val DHIKR_TARGETS = listOf(100, 40, 313, 1000)

@Composable
fun DhikrScreen() {
    val b = LocalBrand.current
    val dark = b.dark
    val haptic = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    var confirmReset by remember { mutableStateOf(false) }
    var pickDhikr by remember { mutableStateOf(false) }
    val count = AppState.dhikrCount
    val target = AppState.dhikrTarget
    val dhikr = AppState.dhikrText ?: DHIKR_PRESETS.first()
    val completed = target > 0 && count > 0 && count % target == 0
    val prog = if (target <= 0) 0f else (count % target).toFloat() / target
    val ringValue = if (count == 0) 0f else if (prog == 0f) 1f else prog
    val rounds = if (target > 0) count / target else 0
    val remaining = if (target > 0) target - (count % target) else 0
    val pulse = remember { Animatable(1f) }
    val ripple = remember { Animatable(1f) }
    val conf = LocalConfiguration.current
    val W = conf.screenWidthDp.toFloat()
    val H = conf.screenHeightDp.toFloat()
    val ring = min(W * 0.80f, max(220f, H * 0.40f))
    val top = with(LocalDensity.current) { WindowInsets.statusBars.getTop(this).toDp() }

    fun tap() {
        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
        AppState.dhikrCount = AppState.dhikrCount + 1
        if (AppState.dhikrText == null) AppState.dhikrText = dhikr
        AppState.saveDhikr()
        scope.launch { pulse.snapTo(0.95f); pulse.animateTo(1f, spring(dampingRatio = 0.3f, stiffness = 400f)) }
        scope.launch { ripple.snapTo(0f); ripple.animateTo(1f, tween(650, easing = LinearEasing)) }
        val t = AppState.dhikrTarget
        if (t > 0 && AppState.dhikrCount % t == 0) haptic.performHapticFeedback(HapticFeedbackType.LongPress)
    }

    Box(
        Modifier.fillMaxSize().background(
            Brush.verticalGradient(if (dark) listOf(Color(0xff0c2f29), Color(0xff071a17), Color(0xff040e0c)) else listOf(Color(0xff11806f), Color(0xff0a5a4f), Color(0xff053a33)))
        )
    ) {
        IslamicPattern(Modifier.matchParentSize(), opacity = 0.05f, tile = 44.dp)
        Box(Modifier.matchParentSize().drawBehind {
            val r = 0.6f * W * density
            val c = Offset(size.width / 2, H * 0.18f * density + r)
            drawCircle(Brush.radialGradient(listOf(BrandC.goldLight.copy(alpha = if (dark) 0.10f else 0.14f), BrandC.goldLight.copy(alpha = 0f)), c, r), r, c)
        })
        Column(
            Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(top = top + 8.dp, bottom = BottomSpace),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            // header
            Row(Modifier.fillMaxWidth().padding(horizontal = 18.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("تسبیح دیجیتال", color = BrandC.goldLight, fontSize = 12.5.sp, fontWeight = FontWeight.ExtraBold)
                    Text("ذکرشمار", fontFamily = Fonts.display, color = Color.White, fontSize = 32.sp, lineHeight = 1.35.em)
                }
                GlassButton(Icons.Rounded.RestartAlt, { confirmReset = true })
                Spacer(Modifier.width(8.dp))
                ThemeGlassButton()
            }
            Spacer(Modifier.height(6.dp))
            // dhikr card
            Box(Modifier.padding(horizontal = 18.dp)) {
                Tile(
                    Modifier.fillMaxWidth(), shape = RoundedCornerShape(24.dp), color = Color.White.copy(alpha = 0.08f),
                    border = BorderStroke(1.dp, Color.White.copy(alpha = 0.14f)), scale = 0.98f, onClick = { pickDhikr = true },
                ) {
                    Row(Modifier.absolutePadding(left = 16.dp, top = 10.dp, right = 12.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                        AnimatedContent(dhikr, Modifier.weight(1f), transitionSpec = { fadeIn(tween(280)) togetherWith fadeOut(tween(200)) }, label = "dh") { d ->
                            Text(
                                d, textAlign = TextAlign.Center, maxLines = 3, fontFamily = LocalArabicFont.current,
                                fontSize = if (d.length > 60) 16.5.sp else 22.sp, lineHeight = 1.9.em, fontWeight = FontWeight.Bold,
                                color = Color.White, modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        Spacer(Modifier.width(8.dp))
                        Box(Modifier.size(34.dp).clip(CircleShape).background(BrandC.goldLight.copy(alpha = 0.16f)), contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.SwapVert, null, tint = BrandC.goldLight, modifier = Modifier.size(19.dp))
                        }
                    }
                }
            }
            Spacer(Modifier.height(10.dp))
            // counter
            val inner = ring * 0.70f
            val ringAnim by animateFloatAsState(ringValue, tween(420, easing = FastOutSlowInEasing), label = "ring")
            Box(
                Modifier.size((ring + 20).dp).scale(pulse.value)
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { tap() },
                contentAlignment = Alignment.Center,
            ) {
                if (ripple.value < 1f) {
                    val d = inner + (ring - inner + 30) * ripple.value
                    Box(
                        Modifier.size(d.dp).alpha((1 - ripple.value) * 0.6f).border(2.dp, BrandC.goldLight, CircleShape)
                    )
                }
                Canvas(Modifier.size(ring.dp)) {
                    val c = center
                    val st = 10.dp.toPx()
                    val r = size.minDimension / 2 - 14.dp.toPx()
                    val tick = BrandC.goldLight.copy(alpha = 0.35f)
                    for (i in 0 until 60) {
                        val a = (PI * 2 / 60) * i
                        val o = r + st / 2 + 5.dp.toPx()
                        val l = (if (i % 5 == 0) 6 else 3).dp.toPx()
                        val dx = cos(a).toFloat(); val dy = sin(a).toFloat()
                        drawLine(tick, Offset(c.x + dx * o, c.y + dy * o), Offset(c.x + dx * (o + l), c.y + dy * (o + l)), 1.2.dp.toPx(), StrokeCap.Round)
                    }
                    drawCircle(Color.White.copy(alpha = 0.12f), r, c, style = Stroke(st))
                    if (ringAnim > 0f) {
                        rotate(-90f, c) {
                            drawArc(
                                Brush.sweepGradient(listOf(BrandC.goldLight, Color(0xfff5e3b5), BrandC.goldLight), c),
                                0f, 360f * ringAnim.coerceIn(0f, 1f), false, Offset(c.x - r, c.y - r), Size(r * 2, r * 2),
                                style = Stroke(st, cap = StrokeCap.Round),
                            )
                        }
                    }
                }
                val innerBorder by animateDpAsState(if (completed) 2.4.dp else 1.2.dp, tween(420), label = "ib")
                Box(
                    Modifier.size(inner.dp)
                        .boxShadow(CircleShape, (if (completed) BrandC.gold else Color.Black).copy(alpha = if (completed) 0.45f else 0.25f), 40.dp, 18.dp)
                        .clip(CircleShape)
                        .drawBehind {
                            val rc = Offset(size.width / 2 * (1 + 0.3f), size.height / 2 * (1 - 0.4f))
                            drawRect(Brush.radialGradient(listOf(Color.White.copy(alpha = 0.20f), Color.White.copy(alpha = 0.05f)), rc, size.minDimension))
                            val pad = size.minDimension * 0.08f
                            drawRosette(center, size.minDimension / 2 - pad, BrandC.goldLight.copy(alpha = 0.10f))
                        }
                        .border(innerBorder, if (completed) BrandC.goldLight else Color.White.copy(alpha = 0.25f), CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        AnimatedContent(
                            count, transitionSpec = {
                                (slideInVertically(tween(220)) { (it * 0.45f).toInt() } + fadeIn(tween(220))) togetherWith
                                    (slideOutVertically(tween(220)) { -(it * 0.45f).toInt() } + fadeOut(tween(220)))
                            }, label = "cnt",
                        ) { n ->
                            Text(faDigits(n), color = Color.White, fontSize = (inner * 0.30f).sp, fontWeight = FontWeight.Black, lineHeight = 1.25.em)
                        }
                        Text("از ${faDigits(target)}", color = BrandC.goldLight, fontSize = 14.sp, fontWeight = FontWeight.ExtraBold)
                        Spacer(Modifier.height(4.dp))
                        AnimatedContent(completed, transitionSpec = { fadeIn(tween(280)) togetherWith fadeOut(tween(280)) }, label = "st") { c ->
                            Text(
                                if (c) "تقبّل الله" else "برای شمارش لمس کن",
                                color = if (c) BrandC.goldLight else Color.White.copy(alpha = 0.65f), fontSize = 12.sp,
                                fontWeight = if (c) FontWeight.ExtraBold else FontWeight.Normal,
                            )
                        }
                    }
                }
            }
            Spacer(Modifier.height(14.dp))
            Row(Modifier.padding(horizontal = 18.dp)) {
                GlassStat("دور کامل", faDigits(rounds), Modifier.weight(1f))
                Spacer(Modifier.width(10.dp))
                GlassStat("باقی‌مانده", faDigits(remaining), Modifier.weight(1f))
                Spacer(Modifier.width(10.dp))
                GlassStat("مجموع", faDigits(count), Modifier.weight(1f))
            }
            Spacer(Modifier.height(14.dp))
            Box(Modifier.padding(horizontal = 18.dp)) {
                TargetSelector(target) { t -> haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); AppState.dhikrTarget = t; AppState.saveDhikr() }
            }
        }
    }

    if (confirmReset) {
        AlertDialog(
            onDismissRequest = { confirmReset = false },
            containerColor = if (dark) AppColors.darkSurface else Color.White,
            shape = RoundedCornerShape(26.dp),
            title = { Text("بازنشانی شمارنده", color = b.text, fontSize = 20.sp, fontWeight = FontWeight.Bold) },
            text = { Text("شمارش فعلی پاک شود؟", color = b.textSecondary, fontSize = 16.sp) },
            dismissButton = { TextButton({ confirmReset = false }) { Text("خیر", fontWeight = FontWeight.Bold, color = b.primary) } },
            confirmButton = {
                FilledPillButton("بله", null) { AppState.dhikrCount = 0; AppState.saveDhikr(); confirmReset = false }
            },
        )
    }
    if (pickDhikr) {
        val sheet = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ModalBottomSheet(
            onDismissRequest = { pickDhikr = false }, sheetState = sheet, containerColor = Color.Transparent,
            dragHandle = null, shape = RoundedCornerShape(0.dp), tonalElevation = 0.dp,
        ) {
            DhikrSheet(dhikr) { p ->
                if (p != dhikr) { haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); AppState.dhikrText = p; AppState.saveDhikr() }
                pickDhikr = false
            }
        }
    }
}


@Composable
private fun GlassStat(label: String, value: String, modifier: Modifier) {
    Column(
        modifier.height(66.dp).clip(RoundedCornerShape(20.dp)).background(Color.White.copy(alpha = 0.08f))
            .border(1.dp, Color.White.copy(alpha = 0.12f), RoundedCornerShape(20.dp)),
        verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(value, color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Black, lineHeight = 1.3.em)
        Text(label, color = Color.White.copy(alpha = 0.65f), fontSize = 11.5.sp)
    }
}

@Composable
private fun TargetSelector(value: Int, onChange: (Int) -> Unit) {
    val index = DHIKR_TARGETS.indexOf(value)
    Box(
        Modifier.fillMaxWidth().height(52.dp).clip(RoundedCornerShape(26.dp)).background(Color.Black.copy(alpha = 0.18f))
            .border(1.dp, Color.White.copy(alpha = 0.10f), RoundedCornerShape(26.dp)).padding(4.dp)
    ) {
        BoxWithConstraints(Modifier.fillMaxSize()) {
            val w = maxWidth / (DHIKR_TARGETS.size + 1)
            if (index >= 0) {
                val x by animateDpAsState(w * (index + 1), tween(360, easing = FastOutSlowInEasing), label = "tgt")
                Box(
                    Modifier.offset(x = x).width(w).fillMaxHeight().clip(RoundedCornerShape(22.dp))
                        .background(Brush.horizontalGradient(listOf(BrandC.goldLight, BrandC.gold)))
                )
            }
            Row(Modifier.fillMaxSize()) {
                Box(Modifier.width(w).fillMaxHeight(), contentAlignment = Alignment.Center) {
                    Text("هدف", color = Color.White.copy(alpha = 0.7f), fontSize = 12.5.sp, fontWeight = FontWeight.Bold)
                }
                DHIKR_TARGETS.forEach { t ->
                    Box(
                        Modifier.width(w).fillMaxHeight().clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onChange(t) },
                        contentAlignment = Alignment.Center,
                    ) { Text(faDigits(t), color = if (t == value) BrandC.tealInk else Color.White, fontSize = 15.sp, fontWeight = FontWeight.Black) }
                }
            }
        }
    }
}

@Composable
private fun DhikrSheet(current: String, onPick: (String) -> Unit) {
    val b = LocalBrand.current
    val maxH = (LocalConfiguration.current.screenHeightDp * 0.8f).dp
    Column(
        Modifier.absolutePadding(left = 10.dp, right = 10.dp, bottom = 10.dp).navigationBarsPadding().heightIn(max = maxH)
            .clip(RoundedCornerShape(30.dp)).background(if (b.dark) BrandC.darkCard else BrandC.ivory)
            .padding(start = 16.dp, end = 16.dp, top = 10.dp, bottom = 16.dp)
    ) {
        Box(Modifier.align(Alignment.CenterHorizontally).width(44.dp).height(5.dp).clip(RoundedCornerShape(3.dp)).background(b.textMuted.copy(alpha = 0.4f)))
        Spacer(Modifier.height(14.dp))
        Text("انتخاب ذکر", color = b.text, fontWeight = FontWeight.Black, fontSize = 19.sp)
        Spacer(Modifier.height(12.dp))
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            itemsIndexed(DHIKR_PRESETS) { _, p ->
                val sel = p == current
                Row(
                    Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(if (sel) b.primary.copy(alpha = 0.12f) else b.card)
                        .clickable { onPick(p) }.padding(horizontal = 14.dp, vertical = 10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(p, fontFamily = LocalArabicFont.current, color = b.text, fontSize = 17.sp, lineHeight = 1.8.em, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                    if (sel) Icon(Icons.Rounded.CheckCircle, null, tint = b.primary, modifier = Modifier.size(24.dp))
                }
            }
        }
    }
}

// ───────────────────────── Premium app bar (ui_kit PremiumAppBar) ─────────────────────────

@Composable
private fun PremiumAppBar(title: String, subtitle: String?, icon: ImageVector?, actions: @Composable RowScope.() -> Unit = {}) {
    val top = with(LocalDensity.current) { WindowInsets.statusBars.getTop(this).toDp() }
    val h = top + 60.dp + (if (subtitle != null) 74.dp else 54.dp)
    HeroPanel(Modifier.fillMaxWidth().height(h), ornamentSize = 190.dp, ornamentAlign = Offset(-1.18f, 0.9f)) {
        Column(Modifier.fillMaxSize().padding(start = 16.dp, end = 16.dp, top = top + 8.dp)) {
            Row(Modifier.height(48.dp).fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                GlassButton(Icons.Rounded.ArrowForward, { Nav.pop() })
                Spacer(Modifier.weight(1f))
                actions()
            }
            Spacer(Modifier.height(10.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (icon != null) {
                    Box(
                        Modifier.width(4.dp).height(if (subtitle != null) 46.dp else 28.dp).clip(RoundedCornerShape(4.dp))
                            .background(Brush.verticalGradient(listOf(BrandC.goldLight, BrandC.gold)))
                    )
                    Spacer(Modifier.width(12.dp))
                }
                Column(Modifier.weight(1f)) {
                    Text(title, color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 1.4.em, maxLines = 1)
                    if (subtitle != null) Text(subtitle, color = Color.White.copy(alpha = 0.74f), fontSize = 13.sp, lineHeight = 1.7.em, maxLines = 1)
                }
            }
        }
    }
}

// ───────────────────────── Settings ─────────────────────────

@Composable
fun SettingsScreen() {
    val b = LocalBrand.current
    Column(Modifier.fillMaxSize().background(b.background)) {
        PremiumAppBar("تنظیمات", "فونت‌های فارسی و عربی برای مطالعه راحت‌تر", Icons.Rounded.Tune) { ThemeGlassButton() }
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 24.dp, bottom = 30.dp + with(LocalDensity.current) { WindowInsets.navigationBars.getBottom(this).toDp() }),
        ) {
            item { SectionLabel("فونت برنامه", "فونت عنوان‌ها، منوها و ترجمه‌های فارسی را انتخاب کنید.", Modifier.padding(horizontal = 4.dp)) }
            item { Spacer(Modifier.height(14.dp)) }
            item {
                FontGroup(Fonts.uiOptions.map<FontOption, @Composable () -> Unit> { o ->
                    { FontRow(o, "مَفاتیح یمانی", Fonts.family(o.family), 20, AppState.uiFont == o.family) { AppState.setUi(o.family) } }
                })
            }
            item { Spacer(Modifier.height(28.dp)) }
            item { SectionLabel("فونت متن عربی", "برای متن دعاها، زیارات، اعمال و آیات قرآن.", Modifier.padding(horizontal = 4.dp)) }
            item { Spacer(Modifier.height(14.dp)) }
            item {
                FontGroup(Fonts.arabicOptions.map<FontOption, @Composable () -> Unit> { o ->
                    { FontRow(o, "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ", Fonts.arabicFamily(o.family, AppState.uiFont), 21, AppState.arabicFont == o.family) { AppState.setArabic(o.family) } }
                })
            }
            item { Spacer(Modifier.height(24.dp)) }
            item {
                Row(
                    Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(b.accent.copy(alpha = 0.08f))
                        .border(1.dp, b.accent.copy(alpha = 0.22f), RoundedCornerShape(18.dp)).padding(16.dp),
                    verticalAlignment = Alignment.Top,
                ) {
                    Icon(Icons.Outlined.Info, null, tint = b.accent, modifier = Modifier.size(21.dp))
                    Spacer(Modifier.width(10.dp))
                    Text(
                        "تغییرات بلافاصله اعمال و برای دفعات بعد ذخیره می‌شوند. همه فونت‌ها داخل برنامه هستند و بدون اینترنت کار می‌کنند.",
                        color = b.textSecondary, fontSize = 12.5.sp, lineHeight = 1.9.em, textAlign = TextAlign.Right, modifier = Modifier.weight(1f),
                    )
                }
            }
        }
    }
}

@Composable
private fun FontGroup(rows: List<@Composable () -> Unit>) {
    val b = LocalBrand.current
    SurfaceCard(Modifier.fillMaxWidth(), radius = 22.dp, padding = PaddingValues(0.dp)) {
        rows.forEachIndexed { i, r ->
            if (i > 0) Box(Modifier.padding(horizontal = 18.dp).fillMaxWidth().height(1.dp).background(b.hairline))
            r()
        }
    }
}

@Composable
private fun FontRow(o: FontOption, preview: String, family: androidx.compose.ui.text.font.FontFamily, size: Int, selected: Boolean, onClick: () -> Unit) {
    val b = LocalBrand.current
    Row(
        Modifier.fillMaxWidth().background(if (selected) b.primary.copy(alpha = if (b.dark) 0.08f else 0.05f) else Color.Transparent)
            .clickable(onClick = onClick).absolutePadding(left = 16.dp, top = 12.dp, right = 18.dp, bottom = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(preview, fontFamily = family, color = if (selected) b.primary else b.text, fontSize = size.sp, fontWeight = FontWeight.Bold, lineHeight = 1.7.em, maxLines = 1)
            Text("${o.name} • ${o.description}", color = b.textSecondary, fontSize = 11.5.sp, lineHeight = 1.5.em)
        }
        Spacer(Modifier.width(12.dp))
        Box(
            Modifier.size(26.dp).clip(CircleShape)
                .background(if (selected) Brush.horizontalGradient(listOf(BrandC.goldLight, BrandC.gold)) else Brush.horizontalGradient(listOf(Color.Transparent, Color.Transparent)))
                .border(1.5.dp, if (selected) b.accent else b.textMuted.copy(alpha = 0.5f), CircleShape),
            contentAlignment = Alignment.Center,
        ) { if (selected) Icon(Icons.Rounded.Check, null, tint = BrandC.tealInk, modifier = Modifier.size(16.dp)) }
    }
}

// ───────────────────────── About ─────────────────────────

private const val URL_MAFATIH = "https://t.me/MAFATIH10313"
private const val URL_AMAL = "https://t.me/MahdiMedia5"

@Composable
fun AboutScreen() {
    val b = LocalBrand.current
    val ctx = LocalContext.current
    fun open(url: String) {
        try { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (_: Throwable) {}
    }
    val linkStyle = TextLinkStyles(
        SpanStyle(color = b.primary, fontWeight = FontWeight.ExtraBold, textDecoration = TextDecoration.Underline)
    )
    Box(Modifier.fillMaxSize().background(Brush.verticalGradient(if (b.dark) listOf(Color(0xff071815), BrandC.ink) else listOf(Color(0xfff4efe4), BrandC.ivory)))) {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).navigationBarsPadding().padding(bottom = 40.dp)) {
            HeroPanel(Modifier.fillMaxWidth(), bottomRadius = 36.dp, ornamentSize = 300.dp, ornamentAlign = Offset(0f, 0f)) {
                Column(
                    Modifier.fillMaxWidth().statusBarsPadding().padding(start = 18.dp, end = 18.dp, top = 10.dp, bottom = 28.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        GlassButton(Icons.Rounded.ArrowForward, { Nav.pop() })
                        Spacer(Modifier.weight(1f))
                        Text("درباره ما", color = Color.White.copy(alpha = 0.9f), fontSize = 16.sp, fontWeight = FontWeight.Bold)
                        Spacer(Modifier.weight(1f))
                        Spacer(Modifier.width(44.dp))
                    }
                    Spacer(Modifier.height(14.dp))
                    val shape = RoundedCornerShape(34.dp)
                    Box(
                        Modifier.size(118.dp).boxShadow(shape, Color.Black.copy(alpha = 0.3f), 24.dp, 12.dp).clip(shape)
                            .background(trbl(listOf(BrandC.goldLight, BrandC.goldDeep))).padding(3.dp)
                    ) {
                        Image(painterResource(R.drawable.logo), null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize().clip(RoundedCornerShape(31.dp)))
                    }
                    Spacer(Modifier.height(14.dp))
                    Text("مفاتیح یمانی", fontFamily = Fonts.display, color = Color.White, fontSize = 34.sp, lineHeight = 1.4.em)
                    Text("همراهی برای لحظه‌های دعا و نیایش", color = Color.White.copy(alpha = 0.82f), fontSize = 14.sp, lineHeight = 1.6.em)
                }
            }
            Spacer(Modifier.height(24.dp))
            Column(Modifier.padding(horizontal = 16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                AboutCard(Icons.Rounded.Favorite, "معرفی") {
                    val text = buildAnnotatedString {
                        append("این اپلیکیشن توسط جمعی از مؤمنین به سید احمدالحسن (ع) یمانی موعود و وصی و فرستادهٔ امام مهدی (ع) توسعه داده شده و منابع اصلی برنامه کانال‌های ")
                        withLink(LinkAnnotation.Clickable("m", linkStyle) { open(URL_MAFATIH) }) { append("«مفاتیح یمانی»") }
                        append(" و ")
                        withLink(LinkAnnotation.Clickable("a", linkStyle) { open(URL_AMAL) }) { append("«الأعمال العبادية لمجموعة الدعوة المهدوية»") }
                        append(" و کتاب «مفاتیح الجنان» شیخ عباس قمی می‌باشد.")
                    }
                    Text(text, color = b.text, fontSize = 15.sp, lineHeight = 2.0.em, textAlign = TextAlign.Justify, modifier = Modifier.fillMaxWidth())
                }
                Spacer(Modifier.height(16.dp))
                AboutCard(Icons.Rounded.LibraryBooks, "منابع اصلی") {
                    SourceItem("کانال مفاتیح یمانی", "منبع اصلی ادعیه و اعمال — برای ورود لمس کنید", null) { open(URL_MAFATIH) }
                    Spacer(Modifier.height(10.dp))
                    SourceItem("الأعمال العبادية لمجموعة الدعوة المهدوية", "کانال عربی اعمال عبادی — برای ورود لمس کنید", null) { open(URL_AMAL) }
                    Spacer(Modifier.height(10.dp))
                    SourceItem("مفاتیح الجنان", "اثر شیخ عباس قمی", Icons.Rounded.MenuBook, null)
                }
                Spacer(Modifier.height(26.dp))
                OrnamentDivider(b.accent.copy(alpha = 0.6f), 130.dp)
            }
        }
    }
}

@Composable
private fun AboutCard(icon: ImageVector, title: String, content: @Composable ColumnScope.() -> Unit) {
    val b = LocalBrand.current
    SurfaceCard(Modifier.fillMaxWidth(), padding = PaddingValues(start = 16.dp, end = 16.dp, top = 16.dp, bottom = 18.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconMedallion(icon, 40.dp)
            Spacer(Modifier.width(12.dp))
            Text(title, fontSize = 17.sp, fontWeight = FontWeight.ExtraBold, color = b.text, modifier = Modifier.weight(1f))
        }
        Spacer(Modifier.height(12.dp))
        Box(Modifier.fillMaxWidth().height(1.dp).background(b.hairline))
        Spacer(Modifier.height(12.dp))
        content()
    }
}

/** Telegram glyph (circle + paper plane) used where Flutter shows Icons.telegram. */
@Composable
private fun TelegramGlyph(color: Color, size: Dp) {
    Box(Modifier.size(size).clip(CircleShape).background(color), contentAlignment = Alignment.Center) {
        Icon(Icons.Rounded.Send, null, tint = Color.White, modifier = Modifier.size(size * 0.55f).rotate(-30f))
    }
}

@Composable
private fun SourceItem(title: String, subtitle: String, icon: ImageVector?, onClick: (() -> Unit)?) {
    val b = LocalBrand.current
    val hasLink = onClick != null
    val shape = RoundedCornerShape(16.dp)
    Row(
        Modifier.fillMaxWidth().clip(shape).background(b.primary.copy(alpha = if (b.dark) 0.08f else 0.05f))
            .border(1.dp, if (hasLink) b.primary.copy(alpha = 0.22f) else b.hairline, shape)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier).padding(12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.size(38.dp).clip(CircleShape).background(b.primary.copy(alpha = 0.12f)), contentAlignment = Alignment.Center) {
            if (icon != null) Icon(icon, null, tint = b.primary, modifier = Modifier.size(21.dp)) else TelegramGlyph(b.primary, 19.dp)
        }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Text(title, fontSize = 14.sp, fontWeight = FontWeight.ExtraBold, color = if (hasLink) b.primary else b.text, lineHeight = 1.6.em)
            Text(subtitle, fontSize = 12.sp, color = b.textSecondary, lineHeight = 1.5.em)
        }
        if (hasLink) {
            Spacer(Modifier.width(8.dp))
            Icon(Icons.Rounded.OpenInNew, null, tint = b.accent, modifier = Modifier.size(17.dp))
        }
    }
}
