package ir.mafatih.mafatih_yamani

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.layout
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.util.Calendar

private val POPULAR = listOf(
    "dua:dua_kumayl", "ziyarat:ziyarat_ashura", "dua:dua_ahd", "dua:dua_tawassul", "dua:dua_nudba",
    "ziyarat:ziyarat_ale_yasin", "dua:dua_samat", "dua:dua_abu_hamza", "ziyarat:ziyarat_jamie_kabira",
    "dua:dua_sabah_ali", "dua:dua_mujir",
)
val FEATURED_SURAHS = listOf(36, 1, 97, 112, 78, 89, 91, 113, 114, 103)
const val DEFAULT_DHIKR = "اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ"

@Composable
fun HomeScreen(lib: LibraryData?, err: String?) {
    LazyColumn(Modifier.fillMaxSize()) {
        item { HomeHero(lib) }
        if (err != null) {
            item { EmptyState(Icons.Rounded.ErrorOutline, "خطا در بارگذاری دسته‌بندی‌ها", err, isError = true) }
        } else if (lib == null) {
            item { SoftLoader() }
        } else {
            item { Bento(lib) }
            val recents = AppState.recents.mapNotNull { lib.find(it) }
            if (recents.isNotEmpty()) item { Recents(recents) }
            item { DhikrWidget() }
            item { Popular(lib) }
            item { SurahCarousel(lib) }
            val favs = AppState.favorites.reversed().mapNotNull { lib.find(it) }
            if (favs.isNotEmpty()) item { FavStrip(favs) }
            item { Footer() }
        }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}

@Composable
private fun HomeHero(lib: LibraryData?) {
    val b = LocalBrand.current
    val now = remember { Calendar.getInstance() }
    val hour = now.get(Calendar.HOUR_OF_DAY)
    val (greet, gIcon) = when {
        hour in 4..10 -> "صبح بخیر" to Icons.Rounded.WbTwilight
        hour in 11..14 -> "ظهر بخیر" to Icons.Rounded.WbSunny
        hour in 15..18 -> "عصر بخیر" to Icons.Rounded.WbTwilight
        else -> "شب بخیر" to Icons.Rounded.Nightlight
    }
    val hijri = HijriDate.from(now)
    Column {
        Box(
            Modifier.fillMaxWidth()
                .clip(RoundedCornerShape(bottomStart = 34.dp, bottomEnd = 34.dp))
                .background(Brush.linearGradient(b.hero))
        ) {
            PatternOverlay(Modifier.matchParentSize())
            Column(Modifier.statusBarsPadding().padding(start = 18.dp, end = 18.dp, top = 10.dp, bottom = 80.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Image(
                        painterResource(R.drawable.logo), null, contentScale = ContentScale.Crop,
                        modifier = Modifier.size(50.dp).clip(CircleShape).border(1.5.dp, AppColors.goldSoft.copy(alpha = 0.7f), CircleShape),
                    )
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(gIcon, null, tint = AppColors.goldSoft, modifier = Modifier.size(15.dp))
                            Spacer(Modifier.width(5.dp))
                            Text(greet, color = Color.White.copy(alpha = 0.85f), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                        }
                        Text("مفاتیح یمانی", fontFamily = Fonts.display, color = Color.White, fontSize = 28.sp)
                    }
                    RoundIconButton(if (AppState.dark) Icons.Rounded.LightMode else Icons.Rounded.DarkMode, { AppState.toggleDark() })
                    Spacer(Modifier.width(8.dp))
                    RoundIconButton(Icons.Rounded.Settings, { Nav.push(Route.Settings) })
                }
                Spacer(Modifier.height(14.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    HeroChip(persianDateLabel(now), Icons.Rounded.CalendarMonth, AppColors.goldSoft)
                    HeroChip("${faDigits(hijri.day)} ${hijri.monthName} ${faDigits(hijri.year)}", Icons.Rounded.NightsStay, AppColors.goldSoft)
                }
                Spacer(Modifier.height(16.dp))
                Row(
                    Modifier.fillMaxWidth().height(50.dp).clip(RoundedCornerShape(25.dp))
                        .background(Color.White.copy(alpha = 0.14f))
                        .border(1.dp, Color.White.copy(alpha = 0.18f), RoundedCornerShape(25.dp))
                        .clickable { Nav.goTab(2) }.padding(horizontal = 16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(Icons.Rounded.Search, null, tint = Color.White.copy(alpha = 0.9f), modifier = Modifier.size(21.dp))
                    Spacer(Modifier.width(10.dp))
                    Text("جستجو در ادعیه، زیارات، اعمال و قرآن…", color = Color.White.copy(alpha = 0.75f), fontSize = 13.5.sp, maxLines = 1)
                }
            }
        }
        if (lib != null) Box(Modifier.pullUp(64.dp)) { Today(lib, now) } else Spacer(Modifier.height(12.dp))
    }
}

@Composable
private fun Today(lib: LibraryData, now: Calendar) {
    val (key, eyebrow) = TodayPick.dua(now)
    val featured = lib.find(key)
    val ziy = lib.find(TodayPick.ziyarat(now))
    val hijri = HijriDate.from(now)
    val month = lib.find(TodayPick.monthAmal(hijri))
    Column(Modifier.padding(horizontal = 16.dp).padding(bottom = 0.dp)) {
        if (featured != null) {
            Box(
                Modifier.fillMaxWidth().clip(RoundedCornerShape(28.dp))
                    .background(Brush.linearGradient(AppColors.goldGradient))
                    .clickable { Nav.open(featured) }
            ) {
                PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.10f))
                Column(Modifier.padding(20.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.clip(RoundedCornerShape(12.dp)).background(Color.White.copy(alpha = 0.22f)).padding(horizontal = 10.dp, vertical = 4.dp)) {
                            Text(eyebrow, color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                        }
                        Spacer(Modifier.weight(1f))
                        Text("${faDigits(featured.sections.size)} بخش", color = Color.White.copy(alpha = 0.8f), fontSize = 12.sp)
                    }
                    Spacer(Modifier.height(6.dp))
                    Text(featured.title, fontFamily = Fonts.display, color = Color.White, fontSize = 34.sp, lineHeight = 48.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(
                            "وقتی برای نیایش؛ از همین‌جا شروع کنید", color = Color.White.copy(alpha = 0.75f), fontSize = 12.5.sp,
                            maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
                        )
                        Spacer(Modifier.width(10.dp))
                        Row(
                            Modifier.height(40.dp).clip(RoundedCornerShape(20.dp)).background(Color.White).padding(horizontal = 14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text("شروع خواندن", color = Color(0xff6e5422), fontWeight = FontWeight.Black, fontSize = 13.sp)
                            Spacer(Modifier.width(4.dp))
                            Icon(Icons.Rounded.PlayArrow, null, tint = Color(0xff6e5422), modifier = Modifier.size(20.dp))
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(12.dp))
        Row {
            if (ziy != null) MiniFeature("زیارت امروز", Icons.Rounded.Mosque, ziy.displayTitle, false, Modifier.weight(1f)) { Nav.open(ziy) }
            if (ziy != null && month != null) Spacer(Modifier.width(12.dp))
            if (month != null) MiniFeature("ماه ${hijri.monthName}", Icons.Rounded.NightsStay, month.displayTitle, true, Modifier.weight(1f)) { Nav.open(month) }
        }
    }
}

@Composable
private fun MiniFeature(eyebrow: String, icon: ImageVector, title: String, gold: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val b = LocalBrand.current
    val accent = if (gold) b.accent else b.primary
    SoftCard(modifier.height(104.dp), onClick = onClick) {
        Column(Modifier.padding(14.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                IconBox(icon, 30.dp, accent, accent.copy(alpha = 0.12f), 10.dp)
                Spacer(Modifier.width(8.dp))
                Text(eyebrow, color = accent, fontSize = 12.sp, fontWeight = FontWeight.Bold, maxLines = 1)
            }
            Spacer(Modifier.height(8.dp))
            Text(title, color = b.text, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 20.sp)
        }
    }
}

private enum class TileStyle { TEAL, GOLD, INK, LIGHT, ROSE }

@Composable
private fun tile(cat: Category?, h: Dp, icon: ImageVector, count: String, style: TileStyle, modifier: Modifier = Modifier, glyph: String? = null, blurb: String? = null) {
    if (cat != null) BentoTile(cat.title, count, icon, h, style, glyph, blurb, modifier) { Nav.openCategory(cat) }
}

@Composable
private fun Bento(lib: LibraryData) {
    fun c(id: String) = lib.category(id)
    val nDuas = lib.duas.count { it.category == "duas" }
    val nAmal = lib.amals.count { it.category == "amal" }
    val nZiy = lib.ziyarat.count { it.category == "ziyarat" }
    val nMaaref = lib.amals.count { it.category == "maaref" }
    val nOther = lib.duas.count { it.category == "other" } + lib.amals.count { it.category == "other" }
    val favCount = AppState.favorites.count { lib.find(it) != null }

    Column(Modifier.padding(horizontal = 16.dp).padding(top = 26.dp, bottom = 18.dp)) {
        BlockHeader("کاوش در مفاتیح", "کتابخانه")
        Row {
            tile(c("duas"), 252.dp, Icons.Rounded.AutoStories, "${faDigits(nDuas)} دعا", TileStyle.TEAL, Modifier.weight(1f), "دعا", "ادعیه مشهور، روزانه، مناسبتی و حاجات")
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                tile(c("amal"), 120.dp, Icons.Rounded.CalendarMonth, "${faDigits(nAmal)} عمل", TileStyle.LIGHT)
                Spacer(Modifier.height(12.dp))
                tile(c("ziyarat"), 120.dp, Icons.Rounded.Mosque, "${faDigits(nZiy)} زیارت", TileStyle.INK)
            }
        }
        Spacer(Modifier.height(12.dp))
        tile(c("quran"), 116.dp, Icons.AutoMirrored.Rounded.MenuBook, "${faDigits(lib.quran.size)} سوره", TileStyle.GOLD, glyph = "القرآن الكريم")
        if (c("maaref") != null) {
            Spacer(Modifier.height(12.dp))
            tile(c("maaref"), 108.dp, Icons.Rounded.Lightbulb, "${faDigits(nMaaref)} مورد", TileStyle.INK, blurb = "احادیث، سخنان و توصیه‌های اهل‌بیت")
        }
        Spacer(Modifier.height(12.dp))
        Row {
            tile(c("other"), 108.dp, Icons.Rounded.AutoAwesome, "${faDigits(nOther)} مورد", TileStyle.LIGHT, Modifier.weight(5f))
            Spacer(Modifier.width(12.dp))
            tile(c("favorite"), 108.dp, Icons.Rounded.Favorite, if (favCount == 0) "خالی" else "${faDigits(favCount)} مورد", TileStyle.ROSE, Modifier.weight(4f))
        }
    }
}

@Composable
private fun BentoTile(title: String, count: String, icon: ImageVector, height: Dp, style: TileStyle, glyph: String?, blurb: String?, modifier: Modifier, onClick: () -> Unit) {
    val b = LocalBrand.current
    val shape = RoundedCornerShape(24.dp)
    val bg: Brush = when (style) {
        TileStyle.TEAL -> Brush.linearGradient(b.hero)
        TileStyle.GOLD -> Brush.linearGradient(AppColors.goldGradient)
        TileStyle.INK -> Brush.linearGradient(if (b.dark) listOf(Color(0xff1a302b), Color(0xff0e1c19)) else listOf(Color(0xff12332e), Color(0xff0b231f)))
        TileStyle.LIGHT -> Brush.linearGradient(listOf(b.card, b.card))
        TileStyle.ROSE -> Brush.linearGradient(AppColors.roseGradient)
    }
    val light = style == TileStyle.LIGHT
    val fg = if (light) b.text else Color.White
    val sub = if (light) b.textMuted else Color.White.copy(alpha = 0.78f)
    Box(
        modifier.fillMaxWidth().height(height).clip(shape).background(bg)
            .then(if (light) Modifier.border(1.dp, b.hairline, shape) else Modifier)
            .clickable(onClick = onClick)
    ) {
        if (!light) PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.06f))
        if (glyph != null) {
            Text(
                glyph, fontFamily = LocalArabicFont.current, fontWeight = FontWeight.Bold, maxLines = 1,
                fontSize = if (glyph.length > 4) 34.sp else 64.sp, color = fg.copy(alpha = 0.12f),
                modifier = Modifier.align(Alignment.BottomStart).padding(start = 14.dp, bottom = 6.dp),
            )
        }
        Column(Modifier.padding(16.dp).fillMaxHeight()) {
            Box(
                Modifier.size(40.dp).clip(RoundedCornerShape(13.dp)).background(if (light) b.tint else Color.White.copy(alpha = 0.18f)),
                contentAlignment = Alignment.Center,
            ) { Icon(icon, null, tint = if (light) b.primary else Color.White, modifier = Modifier.size(21.dp)) }
            Spacer(Modifier.weight(1f))
            Text(title, color = fg, fontSize = 16.sp, fontWeight = FontWeight.ExtraBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
            if (blurb != null) Text(blurb, color = sub, fontSize = 11.5.sp, lineHeight = 18.sp, maxLines = 3, overflow = TextOverflow.Ellipsis)
            Spacer(Modifier.height(3.dp))
            Text(count, color = if (light) b.accent else AppColors.goldSoft, fontSize = 12.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun Recents(data: List<Entry>) {
    val b = LocalBrand.current
    Column(Modifier.padding(bottom = 24.dp)) {
        BlockHeader("ادامه مطالعه", "از همان‌جا که ماندید")
        LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            items(data, key = { it.key }) { e ->
                SoftCard(Modifier.width(210.dp).height(128.dp), onClick = { Nav.open(e) }) {
                    Column(Modifier.padding(14.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            IconBox(entryIcon(e), 32.dp, radius = 10.dp)
                            Spacer(Modifier.width(8.dp))
                            Text(e.kindLabel, color = b.textMuted, fontSize = 11.5.sp)
                        }
                        Spacer(Modifier.height(8.dp))
                        Text(e.displayTitle, color = b.text, fontSize = 14.sp, fontWeight = FontWeight.Bold, maxLines = 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("ادامه", color = b.primary, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                            Icon(Icons.Rounded.ChevronLeft, null, tint = b.primary, modifier = Modifier.size(16.dp))
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun ProgressRing(progress: Float, modifier: Modifier, track: Color, colors: List<Color>, stroke: Dp) {
    Canvas(modifier) {
        val sw = stroke.toPx()
        val d = size.minDimension - sw
        val tl = Offset((size.width - d) / 2, (size.height - d) / 2)
        drawArc(track, 0f, 360f, false, tl, Size(d, d), style = Stroke(sw))
        if (progress > 0f) drawArc(Brush.sweepGradient(colors), -90f, 360f * progress, false, tl, Size(d, d), style = Stroke(sw, cap = StrokeCap.Round))
    }
}

@Composable
private fun DhikrWidget() {
    val count = AppState.dhikrCount
    val target = AppState.dhikrTarget
    val progress = if (target <= 0 || count == 0) 0f else if (count % target == 0) 1f else (count % target).toFloat() / target
    val rounds = if (target > 0) count / target else 0
    val dhikr = AppState.dhikrText ?: DEFAULT_DHIKR
    Box(
        Modifier.padding(horizontal = 16.dp).padding(bottom = 6.dp).fillMaxWidth()
            .clip(RoundedCornerShape(26.dp))
            .background(Brush.linearGradient(listOf(Color(0xff12332e), Color(0xff0a1f1b))))
            .clickable { Nav.goTab(4) }
    ) {
        PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.05f))
        Row(Modifier.padding(18.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(Icons.Rounded.Fingerprint, null, tint = AppColors.goldSoft, modifier = Modifier.size(18.dp))
                    Spacer(Modifier.width(6.dp))
                    Text("ذکرشمار", color = AppColors.goldSoft, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                }
                Spacer(Modifier.height(8.dp))
                Text(dhikr, fontFamily = LocalArabicFont.current, color = Color.White, fontSize = 17.sp, lineHeight = 30.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Spacer(Modifier.height(6.dp))
                Text("هدف ${faDigits(target)} • ${faDigits(rounds)} دور کامل", color = Color.White.copy(alpha = 0.65f), fontSize = 12.sp)
                Spacer(Modifier.height(10.dp))
                Row(
                    Modifier.clip(RoundedCornerShape(18.dp)).background(Color.White.copy(alpha = 0.12f)).padding(horizontal = 12.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text("ادامه شمارش", color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    Icon(Icons.Rounded.ChevronLeft, null, tint = Color.White, modifier = Modifier.size(16.dp))
                }
            }
            Spacer(Modifier.width(14.dp))
            Box(Modifier.size(104.dp), contentAlignment = Alignment.Center) {
                ProgressRing(progress, Modifier.fillMaxSize(), Color.White.copy(alpha = 0.1f), listOf(AppColors.tealLight, AppColors.goldSoft, AppColors.tealLight), 8.dp)
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(faDigits(count), color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.ExtraBold)
                    Text("از ${faDigits(target)}", color = Color.White.copy(alpha = 0.6f), fontSize = 11.sp)
                }
            }
        }
    }
}

@Composable
private fun Popular(lib: LibraryData) {
    val data = POPULAR.mapNotNull { lib.find(it) }
    if (data.isEmpty()) return
    val b = LocalBrand.current
    Column(Modifier.padding(top = 24.dp)) {
        BlockHeader("پرخواننده‌ها", "ادعیه و زیارات مشهور")
        LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            items(data, key = { it.key }) { e ->
                val zi = e.kind == Kind.ZIYARAT
                Box(
                    Modifier.width(158.dp).height(176.dp).clip(RoundedCornerShape(24.dp))
                        .background(Brush.linearGradient(if (zi) listOf(Color(0xff1d4a42), Color(0xff0b2924)) else b.hero))
                        .clickable { Nav.open(e) }
                ) {
                    PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.06f), 38.dp)
                    Column(Modifier.padding(14.dp).fillMaxHeight()) {
                        Box(Modifier.size(36.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.16f)), contentAlignment = Alignment.Center) {
                            Icon(entryIcon(e), null, tint = AppColors.goldSoft, modifier = Modifier.size(19.dp))
                        }
                        Spacer(Modifier.weight(1f))
                        Text(e.kindLabel, color = AppColors.goldSoft, fontSize = 11.5.sp, fontWeight = FontWeight.Bold)
                        Text(e.displayTitle, color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.ExtraBold, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 22.sp)
                        Text("${faDigits(e.sections.size)} بخش", color = Color.White.copy(alpha = 0.6f), fontSize = 11.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun SurahCarousel(lib: LibraryData) {
    val data = FEATURED_SURAHS.mapNotNull { lib.surah(it) }
    if (data.isEmpty()) return
    val b = LocalBrand.current
    Column(Modifier.padding(top = 26.dp)) {
        BlockHeader("سوره‌های منتخب", "قرآن کریم", "همه") { Nav.goTab(1) }
        LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            items(data, key = { it.key }) { s ->
                SoftCard(Modifier.width(124.dp), onClick = { Nav.open(s) }) {
                    Column(Modifier.padding(12.dp).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
                        NumberBadge(s.surahNumber, b.accent, 36.dp)
                        Spacer(Modifier.height(6.dp))
                        Text(s.arabicName, fontFamily = LocalArabicFont.current, color = b.text, fontSize = 18.sp, fontWeight = FontWeight.Bold, maxLines = 1)
                        Text("${faDigits(s.versesCount)} آیه", color = b.textMuted, fontSize = 11.5.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun FavStrip(data: List<Entry>) {
    Column(Modifier.padding(top = 26.dp)) {
        BlockHeader("علاقه‌مندی‌ها", "ذخیره‌شده‌های شما", "همه") { Nav.goTab(3) }
        val b = LocalBrand.current
        LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            items(data, key = { it.key }) { e ->
                SoftCard(Modifier.width(190.dp), onClick = { Nav.open(e) }) {
                    Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                        IconBox(Icons.Rounded.Favorite, 34.dp, Color(0xffd5546c), Color(0x1fd5546c), 11.dp)
                        Spacer(Modifier.width(10.dp))
                        Column {
                            Text(e.displayTitle, color = b.text, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            Text(e.kindLabel, color = b.textMuted, fontSize = 11.5.sp)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun Footer() {
    val b = LocalBrand.current
    Column(Modifier.fillMaxWidth().padding(top = 34.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Row(
            Modifier.height(46.dp).clip(RoundedCornerShape(23.dp)).background(b.card)
                .border(1.dp, b.hairline, RoundedCornerShape(23.dp))
                .clickable { Nav.push(Route.About) }.padding(horizontal = 18.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(Icons.Rounded.Info, null, tint = b.accent, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
            Text("درباره برنامه و منابع", color = b.text, fontWeight = FontWeight.Bold, fontSize = 13.sp)
        }
        Spacer(Modifier.height(18.dp))
        GoldHairline(b.gold.copy(alpha = 0.6f), 120.dp)
        Spacer(Modifier.height(8.dp))
        Text("مفاتیح یمانی", fontFamily = Fonts.display, color = b.textMuted, fontSize = 16.sp, textAlign = TextAlign.Center)
    }
}

/** Shifts content up by [d] and reports [d] less height (overlapping the hero like the Flutter layout). */
fun Modifier.pullUp(d: Dp): Modifier = this.layout { m, c ->
    val p = m.measure(c)
    val dy = d.roundToPx()
    layout(p.width, (p.height - dy).coerceAtLeast(0)) { p.place(0, -dy) }
}
