package ir.mafatih.mafatih_yamani

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.automirrored.rounded.OpenInNew
import androidx.compose.material.icons.automirrored.rounded.Send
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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLinkStyles
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withLink
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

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
    val haptic = LocalHapticFeedback.current
    var confirmReset by remember { mutableStateOf(false) }
    var pickDhikr by remember { mutableStateOf(false) }
    val count = AppState.dhikrCount
    val target = AppState.dhikrTarget
    val dhikr = AppState.dhikrText ?: DHIKR_PRESETS.first()
    val completed = count > 0 && target > 0 && count % target == 0
    val progress = if (target <= 0 || count == 0) 0f else if (completed) 1f else (count % target).toFloat() / target

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        PageHero("ذکرشمار", "تسبیح دیجیتال", "سبحان", actions = {
            RoundIconButton(Icons.Rounded.Refresh, { confirmReset = true })
        })
        // selected dhikr
        SoftCard(Modifier.fillMaxWidth().padding(16.dp), onClick = { pickDhikr = true }) {
            Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(
                    dhikr, fontFamily = LocalArabicFont.current, color = b.text, fontSize = 19.sp, lineHeight = 34.sp,
                    textAlign = TextAlign.Center, modifier = Modifier.weight(1f),
                )
                Icon(Icons.Rounded.ExpandMore, null, tint = b.textMuted)
            }
        }
        // ring
        Box(
            Modifier.fillMaxWidth().padding(vertical = 8.dp),
            contentAlignment = Alignment.Center,
        ) {
            Box(
                Modifier.size(260.dp).clip(CircleShape)
                    .background(Brush.radialGradient(if (b.dark) listOf(Color(0xff1a302b), Color(0xff0e1c19)) else listOf(Color.White, Color(0xfff3ecdf))))
                    .clickable {
                        val next = AppState.dhikrCount + 1
                        AppState.dhikrCount = next
                        if (AppState.dhikrText == null) AppState.dhikrText = dhikr
                        haptic.performHapticFeedback(if (target > 0 && next % target == 0) HapticFeedbackType.LongPress else HapticFeedbackType.TextHandleMove)
                        AppState.saveDhikr()
                    },
                contentAlignment = Alignment.Center,
            ) {
                ProgressRing(progress, Modifier.fillMaxSize().padding(10.dp), b.primary.copy(alpha = 0.1f), listOf(AppColors.tealMid, AppColors.gold, AppColors.tealMid), 12.dp)
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(faDigits(count), color = b.text, fontSize = 58.sp, fontWeight = FontWeight.ExtraBold)
                    Text("از ${faDigits(target)}", color = b.textMuted, fontSize = 14.sp)
                    Spacer(Modifier.height(8.dp))
                    Text(if (completed) "تقبّل الله" else "برای شمارش لمس کن", color = if (completed) b.accent else b.textSecondary, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                }
            }
        }
        // stats
        Row(Modifier.padding(horizontal = 16.dp, vertical = 12.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            Stat("دور کامل", faDigits(if (target > 0) count / target else 0), Modifier.weight(1f))
            Stat("باقی‌مانده", faDigits(if (target <= 0) 0 else if (completed) 0 else target - count % target), Modifier.weight(1f))
            Stat("مجموع", faDigits(count), Modifier.weight(1f))
        }
        // targets
        Text("هدف", color = b.text, fontWeight = FontWeight.Bold, fontSize = 14.sp, modifier = Modifier.padding(horizontal = 20.dp, vertical = 6.dp))
        Row(Modifier.padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            DHIKR_TARGETS.forEach { t ->
                Box(Modifier.weight(1f)) {
                    Pill(faDigits(t), target == t) { AppState.dhikrTarget = t; AppState.saveDhikr() }
                }
            }
        }
        Spacer(Modifier.height(BottomSpace))
    }

    if (confirmReset) {
        AlertDialog(
            onDismissRequest = { confirmReset = false },
            title = { Text("بازنشانی شمارنده") },
            text = { Text("شمارش فعلی پاک شود؟") },
            dismissButton = { TextButton({ confirmReset = false }) { Text("خیر") } },
            confirmButton = {
                TextButton({ AppState.dhikrCount = 0; AppState.saveDhikr(); confirmReset = false }) { Text("بله") }
            },
        )
    }
    if (pickDhikr) {
        ModalBottomSheet(onDismissRequest = { pickDhikr = false }, containerColor = b.card) {
            LazyColumn(Modifier.padding(horizontal = 16.dp).padding(bottom = 24.dp)) {
                item { Text("انتخاب ذکر", color = b.text, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, modifier = Modifier.padding(bottom = 12.dp)) }
                items(DHIKR_PRESETS.size) { i ->
                    val p = DHIKR_PRESETS[i]
                    val sel = p == dhikr
                    Box(
                        Modifier.fillMaxWidth().padding(vertical = 4.dp).clip(RoundedCornerShape(16.dp))
                            .background(if (sel) b.tint else b.background)
                            .border(1.dp, if (sel) b.primary.copy(alpha = 0.5f) else b.hairline, RoundedCornerShape(16.dp))
                            .clickable {
                                if (p != dhikr) AppState.dhikrCount = 0
                                AppState.dhikrText = p; AppState.saveDhikr(); pickDhikr = false
                            }.padding(14.dp),
                    ) {
                        Text(p, fontFamily = LocalArabicFont.current, color = b.text, fontSize = 17.sp, lineHeight = 30.sp, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth())
                    }
                }
            }
        }
    }
}

@Composable
private fun Stat(label: String, value: String, modifier: Modifier) {
    val b = LocalBrand.current
    SoftCard(modifier, radius = 18.dp) {
        Column(Modifier.fillMaxWidth().padding(vertical = 12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Text(value, color = b.text, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
            Text(label, color = b.textMuted, fontSize = 12.sp)
        }
    }
}

// ───────────────────────── Settings ─────────────────────────

@Composable
fun SettingsScreen() {
    val b = LocalBrand.current
    LazyColumn(Modifier.fillMaxSize()) {
        item { PageHero("تنظیمات", "فونت‌های فارسی و عربی برای مطالعه راحت‌تر", onBack = { Nav.pop() }) }
        item { FontGroupTitle("فونت برنامه", "فونت عنوان‌ها، منوها و ترجمه‌های فارسی را انتخاب کنید.", Icons.Rounded.TextFields) }
        item {
            SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp)) {
                Fonts.uiOptions.forEach { o ->
                    FontRow(o, "مَفاتیح یمانی", Fonts.family(o.family), 17, AppState.uiFont == o.family) { AppState.setUi(o.family) }
                }
            }
        }
        item { FontGroupTitle("فونت متن عربی", "برای متن دعاها، زیارات، اعمال و آیات قرآن.", Icons.AutoMirrored.Rounded.MenuBook) }
        item {
            SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp)) {
                Fonts.arabicOptions.forEach { o ->
                    FontRow(o, "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ", Fonts.arabicFamily(o.family, AppState.uiFont), 20, AppState.arabicFont == o.family) { AppState.setArabic(o.family) }
                }
            }
        }
        item {
            Row(Modifier.padding(16.dp).clip(RoundedCornerShape(16.dp)).background(b.tint).padding(14.dp)) {
                Icon(Icons.Rounded.Info, null, tint = b.primary, modifier = Modifier.size(18.dp))
                Spacer(Modifier.width(10.dp))
                Text(
                    "تغییرات بلافاصله اعمال و برای دفعات بعد ذخیره می‌شوند. همه فونت‌ها داخل برنامه هستند و بدون اینترنت کار می‌کنند.",
                    color = b.textSecondary, fontSize = 12.5.sp, lineHeight = 22.sp,
                )
            }
        }
        item { Spacer(Modifier.navigationBarsPadding().height(24.dp)) }
    }
}

@Composable
private fun FontGroupTitle(title: String, subtitle: String, icon: ImageVector) {
    val b = LocalBrand.current
    Row(Modifier.padding(start = 20.dp, end = 20.dp, top = 22.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
        IconBox(icon, 38.dp, radius = 12.dp)
        Spacer(Modifier.width(10.dp))
        Column {
            Text(title, color = b.text, fontSize = 16.sp, fontWeight = FontWeight.ExtraBold)
            Text(subtitle, color = b.textMuted, fontSize = 12.sp)
        }
    }
}

@Composable
private fun FontRow(o: FontOption, preview: String, family: androidx.compose.ui.text.font.FontFamily, size: Int, selected: Boolean, onClick: () -> Unit) {
    val b = LocalBrand.current
    Row(
        Modifier.fillMaxWidth().clickable(onClick = onClick).background(if (selected) b.tint else Color.Transparent).padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(o.name, color = if (selected) b.primary else b.text, fontSize = 14.5.sp, fontWeight = FontWeight.Bold)
            Text(o.description, color = b.textMuted, fontSize = 11.5.sp)
        }
        Text(preview, fontFamily = family, color = b.text, fontSize = size.sp, maxLines = 1)
        Spacer(Modifier.width(10.dp))
        Box(
            Modifier.size(22.dp).clip(CircleShape).background(if (selected) b.primary else Color.Transparent)
                .border(1.5.dp, if (selected) b.primary else b.textMuted.copy(alpha = 0.5f), CircleShape),
            contentAlignment = Alignment.Center,
        ) { if (selected) Icon(Icons.Rounded.Check, null, tint = Color.White, modifier = Modifier.size(14.dp)) }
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
    val linkStyle = TextLinkStyles(SpanStyle(color = b.accent, fontWeight = FontWeight.Bold))
    LazyColumn(Modifier.fillMaxSize()) {
        item { PageHero("درباره ما", onBack = { Nav.pop() }) }
        item {
            Column(Modifier.fillMaxWidth().padding(top = 24.dp, bottom = 18.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Image(
                    painterResource(R.drawable.logo), null, contentScale = ContentScale.Crop,
                    modifier = Modifier.size(104.dp).clip(CircleShape).border(2.dp, b.gold.copy(alpha = 0.6f), CircleShape),
                )
                Spacer(Modifier.height(12.dp))
                Text("مفاتیح یمانی", fontFamily = Fonts.display, color = b.text, fontSize = 30.sp)
                Text("همراهی برای لحظه‌های دعا و نیایش", color = b.textMuted, fontSize = 13.sp)
            }
        }
        item {
            AboutCard(Icons.Rounded.Favorite, "معرفی") {
                val text = buildAnnotatedString {
                    append("این اپلیکیشن توسط جمعی از مؤمنین به سید احمدالحسن (ع) یمانی موعود و وصی و فرستادهٔ امام مهدی (ع) توسعه داده شده و منابع اصلی برنامه کانال‌های ")
                    withLink(LinkAnnotation.Clickable("m", linkStyle) { open(URL_MAFATIH) }) { append("«مفاتیح یمانی»") }
                    append(" و ")
                    withLink(LinkAnnotation.Clickable("a", linkStyle) { open(URL_AMAL) }) { append("«الأعمال العبادية لمجموعة الدعوة المهدوية»") }
                    append(" و کتاب «مفاتیح الجنان» شیخ عباس قمی می‌باشد.")
                }
                Text(text, color = b.text, fontSize = 15.sp, lineHeight = 30.sp, textAlign = TextAlign.Justify)
            }
        }
        item {
            AboutCard(Icons.Rounded.LibraryBooks, "منابع اصلی") {
                SourceItem("کانال مفاتیح یمانی", "منبع اصلی ادعیه و اعمال — برای ورود لمس کنید", Icons.AutoMirrored.Rounded.Send) { open(URL_MAFATIH) }
                Spacer(Modifier.height(10.dp))
                SourceItem("الأعمال العبادية لمجموعة الدعوة المهدوية", "کانال عربی اعمال عبادی — برای ورود لمس کنید", Icons.AutoMirrored.Rounded.Send) { open(URL_AMAL) }
                Spacer(Modifier.height(10.dp))
                SourceItem("مفاتیح الجنان", "اثر شیخ عباس قمی", Icons.AutoMirrored.Rounded.MenuBook, null)
            }
        }
        item {
            Column(Modifier.fillMaxWidth().padding(top = 26.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                GoldHairline(b.gold.copy(alpha = 0.6f), 130.dp)
            }
        }
        item { Spacer(Modifier.navigationBarsPadding().height(32.dp)) }
    }
}

@Composable
private fun AboutCard(icon: ImageVector, title: String, content: @Composable ColumnScope.() -> Unit) {
    val b = LocalBrand.current
    SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp)) {
        Column(Modifier.padding(18.dp)) {
            Row(Modifier.padding(bottom = 12.dp), verticalAlignment = Alignment.CenterVertically) {
                IconBox(icon, 36.dp, b.accent, b.accent.copy(alpha = 0.12f), 12.dp)
                Spacer(Modifier.width(10.dp))
                Text(title, color = b.text, fontSize = 17.sp, fontWeight = FontWeight.ExtraBold)
            }
            content()
        }
    }
}

@Composable
private fun SourceItem(title: String, subtitle: String, icon: ImageVector, onClick: (() -> Unit)?) {
    val b = LocalBrand.current
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(b.tint)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier).padding(12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconBox(icon, 38.dp, b.primary, b.card, 12.dp)
        Spacer(Modifier.width(10.dp))
        Column(Modifier.weight(1f)) {
            Text(title, color = b.text, fontSize = 14.sp, fontWeight = FontWeight.Bold)
            Text(subtitle, color = b.textMuted, fontSize = 11.5.sp)
        }
        if (onClick != null) Icon(Icons.AutoMirrored.Rounded.OpenInNew, null, tint = b.textMuted, modifier = Modifier.size(18.dp))
    }
}
