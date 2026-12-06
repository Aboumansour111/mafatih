package ir.mafatih.mafatih_yamani

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.outlined.WbSunny
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.AbsoluteAlignment
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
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
    val b = LocalBrand.current
    if (err != null) {
        Box(Modifier.fillMaxSize().background(b.background), contentAlignment = Alignment.Center) {
            EmptyState(Icons.Rounded.ErrorOutline, "خطا در بارگذاری دسته‌بندی‌ها", err, isError = true)
        }
        return
    }
    LazyColumn(Modifier.fillMaxSize().background(b.background)) {
        item(key = "hero") { HeroAndToday(lib) }
        if (lib == null) {
            item { SoftLoader(Modifier.padding(vertical = 80.dp)) }
        } else {
            item(key = "bento") { Bento(lib) }
            val recents = AppState.recents.mapNotNull { lib.find(it) }
            if (recents.isNotEmpty()) item(key = "recents") { Recents(recents) }
            item(key = "dhikr") { DhikrWidget() }
            item(key = "popular") { Popular(lib) }
            item(key = "surahs") { SurahCarousel(lib) }
            val favs = AppState.favorites.reversed().mapNotNull { lib.find(it) }
            if (favs.isNotEmpty()) item(key = "favs") { FavStrip(favs) }
            item(key = "footer") { Footer() }
        }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}

// ───────────────────────── Hero + Today ─────────────────────────

private const val TODAY_H = 196f + 12f + 124f

@Composable
private fun HeroAndToday(lib: LibraryData?) {
    val now = remember { Calendar.getInstance() }
    val hour = now.get(Calendar.HOUR_OF_DAY)
    val (greet, gIcon) = when {
        hour in 4..10 -> "صبح بخیر" to Icons.Rounded.WbTwilight
        hour in 11..14 -> "ظهر بخیر" to Icons.Rounded.WbSunny
        hour in 15..18 -> "عصر بخیر" to Icons.Rounded.WbTwilight
        else -> "شب بخیر" to Icons.Rounded.Nightlight
    }
    val density = LocalDensity.current
    Box(Modifier.fillMaxWidth()) {
        Column(Modifier.fillMaxWidth()) {
            HeroPanel(
                Modifier.fillMaxWidth(), bottomRadius = 40.dp, ornamentSize = 340.dp,
                ornamentAlign = Offset(-1.55f, -0.35f), showGoldEdge = false,
            ) {
                Column(Modifier.fillMaxWidth().statusBarsPadding().padding(start = 20.dp, end = 20.dp, top = 12.dp, bottom = 92.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Logo()
                        Spacer(Modifier.weight(1f))
                        GlassButton(Icons.Rounded.Tune, { Nav.push(Route.Settings) })
                        Spacer(Modifier.width(8.dp))
                        ThemeGlassButton()
                    }
                    Spacer(Modifier.height(30.dp))
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(gIcon, null, tint = BrandC.goldLight, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(7.dp))
                        Text(greet, color = BrandC.goldLight, fontSize = 15.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 1.4.em)
                    }
                    Text(
                        "مفاتیح یمانی",
                        style = LocalTextStyle.current.merge(
                            TextStyle(
                                fontFamily = Fonts.display, color = Color.White, fontSize = 50.sp, lineHeight = 1.3.em,
                                shadow = Shadow(Color(0x40000000), Offset(0f, 5f * density.density), 14f * density.density),
                            )
                        ),
                    )
                    Spacer(Modifier.height(6.dp))
                    HeroStat(Icons.Outlined.WbSunny, persianDateLabel(now))
                    Spacer(Modifier.height(22.dp))
                    HeroSearch()
                }
            }
            Spacer(Modifier.height((TODAY_H - 66f + 30f).dp))
        }
        Box(Modifier.align(Alignment.BottomCenter).padding(bottom = 30.dp).fillMaxWidth().height(TODAY_H.dp)) {
            if (lib != null) Today(lib, now)
        }
    }
}

@Composable
private fun Logo() {
    val shape = RoundedCornerShape(18.dp)
    Box(
        Modifier.size(54.dp).boxShadow(shape, Color.Black.copy(alpha = 0.28f), 14.dp, 6.dp).clip(shape)
            .background(trbl(listOf(BrandC.goldLight, BrandC.goldDeep))).padding(2.dp)
    ) {
        Image(
            painterResource(R.drawable.logo), null, contentScale = ContentScale.Crop,
            modifier = Modifier.fillMaxSize().clip(RoundedCornerShape(16.dp)),
        )
    }
}

@Composable
private fun HeroSearch() {
    Tile(
        Modifier.fillMaxWidth().height(56.dp), shape = RoundedCornerShape(28.dp), color = Color.White.copy(alpha = 0.13f),
        border = BorderStroke(1.dp, Color.White.copy(alpha = 0.22f)), scale = 0.98f, onClick = { Nav.goTab(2) },
    ) {
        Row(Modifier.fillMaxSize().padding(horizontal = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            Spacer(Modifier.width(10.dp))
            Icon(Icons.Rounded.Search, null, tint = Color.White, modifier = Modifier.size(24.dp))
            Spacer(Modifier.width(10.dp))
            Text(
                "جستجو در ادعیه، زیارات، اعمال و قرآن…", color = Color.White.copy(alpha = 0.75f), fontSize = 14.sp,
                maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
            )
            Box(
                Modifier.size(40.dp).clip(CircleShape).background(trbl(listOf(BrandC.goldLight, BrandC.gold))),
                contentAlignment = Alignment.Center,
            ) { Icon(Icons.AutoMirrored.Rounded.ArrowForward, null, tint = BrandC.tealInk, modifier = Modifier.size(20.dp)) }
        }
    }
}

@Composable
private fun Today(lib: LibraryData, now: Calendar) {
    val b = LocalBrand.current
    val (key, eyebrow) = TodayPick.dua(now)
    val featured = lib.find(key)
    val ziy = lib.find(TodayPick.ziyarat(now))
    Column(Modifier.fillMaxSize().padding(horizontal = 16.dp)) {
        if (featured != null) {
            GradientCard(
                if (b.dark) listOf(Color(0xffa8843f), Color(0xff6e5422), Color(0xff3d2e12)) else listOf(Color(0xffd0a95c), Color(0xff9c7631), Color(0xff5e4519)),
                Modifier.fillMaxWidth().height(196.dp), radius = 30.dp, ornament = 230.dp, onClick = { Nav.open(featured) },
            ) {
                Column(Modifier.fillMaxSize().padding(horizontal = 20.dp, vertical = 18.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Row(
                            Modifier.height(28.dp).clip(RoundedCornerShape(14.dp)).background(BrandC.tealDeep).padding(horizontal = 11.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(Icons.Rounded.AutoAwesome, null, tint = BrandC.goldLight, modifier = Modifier.size(14.dp))
                            Spacer(Modifier.width(5.dp))
                            Text(eyebrow, color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Black, lineHeight = 1.3.em)
                        }
                        Spacer(Modifier.weight(1f))
                        Text("${faDigits(featured.sections.size)} بند", color = Color.White.copy(alpha = 0.7f), fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                    }
                    Spacer(Modifier.weight(1f))
                    Text(
                        featured.displayTitle, fontFamily = Fonts.display, color = Color.White, fontSize = 36.sp, lineHeight = 1.35.em,
                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                    )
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
        if (ziy != null) MiniFeature("زیارت امروز", Icons.Rounded.Mosque, ziy.displayTitle, Modifier.fillMaxWidth()) { Nav.open(ziy) }
    }
}

@Composable
private fun MiniFeature(eyebrow: String, icon: ImageVector, title: String, modifier: Modifier, onClick: () -> Unit) {
    val b = LocalBrand.current
    val accent = b.primary
    Tile(
        modifier.height(124.dp), shape = RoundedCornerShape(24.dp), color = b.card,
        border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(b.dark), onClick = onClick,
    ) {
        Box(Modifier.matchParentSize().drawBehind {
            rosetteAt(left = (-30).dp, top = (-30).dp, size = 100.dp, color = accent.copy(alpha = if (b.dark) 0.16f else 0.14f))
        })
        Column(Modifier.fillMaxSize().padding(14.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(30.dp).clip(CircleShape).background(accent.copy(alpha = 0.13f)), contentAlignment = Alignment.Center) {
                    Icon(icon, null, tint = accent, modifier = Modifier.size(16.dp))
                }
                Spacer(Modifier.width(8.dp))
                Text(eyebrow, color = accent, fontSize = 12.sp, fontWeight = FontWeight.ExtraBold, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
            }
            Spacer(Modifier.weight(1f))
            Text(title, color = b.text, fontSize = 13.5.sp, fontWeight = FontWeight.ExtraBold, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 1.55.em)
        }
    }
}

// ───────────────────────── Bento ─────────────────────────

private enum class TileStyle { TEAL, GOLD, INK, LIGHT, ROSE }

@Composable
private fun Bento(lib: LibraryData) {
    fun c(id: String) = lib.category(id)
    val nDuas = lib.duas.count { it.category == "duas" }
    val nAmal = lib.amals.count { it.category == "amal" }
    val nZiy = lib.ziyarat.count { it.category == "ziyarat" }
    val nMaaref = lib.amals.count { it.category == "maaref" }
    val nOther = lib.duas.count { it.category == "other" } + lib.amals.count { it.category == "other" }
    val favCount = AppState.favorites.count { lib.find(it) != null }

    @Composable
    fun tile(cat: Category?, h: Dp, icon: ImageVector, count: String, style: TileStyle, modifier: Modifier = Modifier, glyph: String? = null, blurb: String? = null) {
        if (cat != null) BentoTile(cat.title, count, icon, h, style, glyph, blurb, modifier) { Nav.openCategory(cat) }
    }

    Column(Modifier.padding(horizontal = 16.dp)) {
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
        tile(c("quran"), 116.dp, Icons.Rounded.MenuBook, "${faDigits(lib.quran.size)} سوره", TileStyle.GOLD, glyph = "القرآن الكريم")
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
        Spacer(Modifier.height(30.dp))
    }
}

@Composable
private fun BentoTile(title: String, count: String, icon: ImageVector, height: Dp, style: TileStyle, glyph: String?, blurb: String?, modifier: Modifier, onClick: () -> Unit) {
    val b = LocalBrand.current
    val dark = b.dark
    val light = style == TileStyle.LIGHT || style == TileStyle.ROSE
    val colors: List<Color>? = when (style) {
        TileStyle.TEAL -> if (dark) listOf(Color(0xff1a7d6c), Color(0xff0d4a40), Color(0xff072d27)) else Palettes.teal
        TileStyle.GOLD -> if (dark) listOf(Color(0xffb8964f), Color(0xff7d6129), Color(0xff4a3a17)) else Palettes.gold
        TileStyle.INK -> if (dark) listOf(Color(0xff1d3832), Color(0xff13261f), Color(0xff0c1a16)) else listOf(Color(0xff2b4a43), Color(0xff16302a), Color(0xff0b1d19))
        else -> null
    }
    val fg = if (light) b.text else Color.White
    val sub = if (light) b.textSecondary else Color.White.copy(alpha = 0.75f)
    val iconColor = when (style) {
        TileStyle.ROSE -> Color(0xffd9534f)
        TileStyle.LIGHT -> b.primary
        else -> BrandC.goldLight
    }
    val compact = height < 130.dp

    val content: @Composable BoxScope.() -> Unit = {
        Column(Modifier.fillMaxSize().padding(if (compact) 14.dp else 16.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                val sz = if (compact) 36.dp else 42.dp
                val shape = RoundedCornerShape(if (compact) 12.dp else 14.dp)
                Box(
                    Modifier.size(sz).clip(shape)
                        .background(if (light) iconColor.copy(alpha = if (dark) 0.16f else 0.10f) else Color.White.copy(alpha = 0.14f))
                        .then(if (light) Modifier else Modifier.border(1.dp, BrandC.goldLight.copy(alpha = 0.35f), shape)),
                    contentAlignment = Alignment.Center,
                ) { Icon(icon, null, tint = iconColor, modifier = Modifier.size(if (compact) 19.dp else 22.dp)) }
                Spacer(Modifier.weight(1f))
                Icon(Icons.Rounded.NorthEast, null, tint = if (light) b.textMuted else Color.White.copy(alpha = 0.7f), modifier = Modifier.size(20.dp))
            }
            Spacer(Modifier.weight(1f))
            if (blurb != null) {
                Text(blurb, color = sub, fontSize = 12.sp, lineHeight = 1.6.em, maxLines = 2)
                Spacer(Modifier.height(6.dp))
            }
            Text(
                title, color = fg, fontSize = if (height > 200.dp) 26.sp else 17.sp, fontWeight = FontWeight.Black,
                lineHeight = (if (compact) 1.3 else 1.4).em, maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
            Text(count, color = if (light) b.accent else BrandC.goldLight, fontSize = 12.sp, fontWeight = FontWeight.Bold, lineHeight = (if (compact) 1.3 else 1.5).em)
        }
    }

    if (colors != null) {
        GradientCard(colors, modifier.fillMaxWidth().height(height), ornament = height * 0.9f, onClick = onClick) {
            if (glyph != null) {
                Text(
                    glyph, fontFamily = Fonts.family("Amiri"), fontSize = if (glyph.length > 4) 40.sp else 76.sp, lineHeight = 1.2.em,
                    color = Color.White.copy(alpha = 0.16f), maxLines = 1, softWrap = false,
                    modifier = Modifier.align(AbsoluteAlignment.BottomLeft).absolutePadding(left = 14.dp, bottom = if (glyph.length > 4) 10.dp else 4.dp),
                )
            }
            content()
        }
    } else {
        Tile(
            modifier.fillMaxWidth().height(height), shape = RoundedCornerShape(26.dp), color = b.card,
            border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(dark), onClick = onClick,
        ) {
            Box(Modifier.matchParentSize().drawBehind {
                rosetteAt(left = (-36).dp, bottom = (-40).dp, size = 120.dp, color = b.accent.copy(alpha = if (dark) 0.12f else 0.16f))
            })
            content()
        }
    }
}

// ───────────────────────── Recents ─────────────────────────

@Composable
private fun Recents(data: List<Entry>) {
    val b = LocalBrand.current
    Column {
        BlockHeader("ادامه مطالعه", "از همان‌جا که ماندید")
        LazyRow(Modifier.height(112.dp), contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            itemsIndexed(data, key = { _, e -> e.key }) { i, e ->
                Tile(
                    Modifier.width(236.dp).fillMaxHeight(), shape = RoundedCornerShape(24.dp), color = b.card,
                    border = BorderStroke(1.dp, if (i == 0) b.accent.copy(alpha = 0.45f) else b.hairline),
                    shadows = cardShadow(b.dark, 0.8f), onClick = { Nav.open(e) },
                ) {
                    Row(Modifier.fillMaxSize().padding(12.dp)) {
                        Box(
                            Modifier.width(56.dp).fillMaxHeight().clip(RoundedCornerShape(18.dp)).background(trbl3(b.hero)),
                            contentAlignment = Alignment.Center,
                        ) { Icon(entryIcon(e), null, tint = BrandC.goldLight, modifier = Modifier.size(24.dp)) }
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f).fillMaxHeight(), verticalArrangement = Arrangement.Center) {
                            Text(e.kindLabel, color = b.accent, fontSize = 11.5.sp, fontWeight = FontWeight.ExtraBold)
                            Text(e.displayTitle, color = b.text, fontSize = 14.sp, fontWeight = FontWeight.ExtraBold, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 1.5.em)
                            Spacer(Modifier.height(2.dp))
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(Icons.Rounded.PlayCircle, null, tint = b.primary, modifier = Modifier.size(15.dp))
                                Spacer(Modifier.width(4.dp))
                                Text("ادامه", color = b.primary, fontSize = 12.sp, fontWeight = FontWeight.ExtraBold)
                            }
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(30.dp))
    }
}

// ───────────────────────── Dhikr widget ─────────────────────────

@Composable
private fun DhikrWidget() {
    val b = LocalBrand.current
    val count = AppState.dhikrCount
    val target = AppState.dhikrTarget
    val progress = if (target <= 0 || count == 0) 0f else if (count % target == 0) 1f else (count % target).toFloat() / target
    val rounds = if (target > 0) count / target else 0
    val dhikr = AppState.dhikrText ?: DEFAULT_DHIKR
    val anim by animateFloatAsState(progress, tween(700, easing = FastOutSlowInEasing), label = "ring")
    Box(Modifier.padding(start = 16.dp, end = 16.dp, bottom = 30.dp)) {
        GradientCard(
            if (b.dark) listOf(Color(0xff173a33), Color(0xff0d241f), Color(0xff081512)) else listOf(Color(0xff21403a), Color(0xff13302a), Color(0xff0a1f1b)),
            Modifier.fillMaxWidth().height(158.dp), radius = 30.dp, ornament = 180.dp, onClick = { Nav.goTab(4) },
        ) {
            Row(Modifier.fillMaxSize().padding(horizontal = 18.dp, vertical = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f).fillMaxHeight()) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Rounded.Fingerprint, null, tint = BrandC.goldLight, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(6.dp))
                        Text("ذکرشمار", color = BrandC.goldLight, fontSize = 13.sp, fontWeight = FontWeight.ExtraBold)
                    }
                    Spacer(Modifier.weight(1f))
                    Text(dhikr, fontFamily = LocalArabicFont.current, color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold, lineHeight = 1.7.em, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    Text("هدف ${faDigits(target)} • ${faDigits(rounds)} دور کامل", color = Color.White.copy(alpha = 0.7f), fontSize = 12.sp)
                    Spacer(Modifier.height(10.dp))
                    Row(
                        Modifier.height(34.dp).clip(RoundedCornerShape(17.dp)).background(Color.White.copy(alpha = 0.12f))
                            .border(1.dp, BrandC.goldLight.copy(alpha = 0.35f), RoundedCornerShape(17.dp)).padding(horizontal = 14.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text("ادامه شمارش", color = Color.White, fontSize = 12.5.sp, fontWeight = FontWeight.ExtraBold)
                        Spacer(Modifier.width(4.dp))
                        Icon(Icons.AutoMirrored.Rounded.ArrowForward, null, tint = BrandC.goldLight, modifier = Modifier.size(16.dp))
                    }
                }
                Spacer(Modifier.width(14.dp))
                ProgressRing(anim, 112.dp, 9.dp, BrandC.goldLight, Color.White.copy(alpha = 0.12f)) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(faDigits(count), color = Color.White, fontSize = 28.sp, fontWeight = FontWeight.Black, lineHeight = 1.2.em)
                        Text("از ${faDigits(target)}", color = Color.White.copy(alpha = 0.65f), fontSize = 11.sp)
                    }
                }
            }
        }
    }
}

// ───────────────────────── Carousels ─────────────────────────

@Composable
private fun Popular(lib: LibraryData) {
    val data = POPULAR.mapNotNull { lib.find(it) }
    if (data.isEmpty()) return
    Column {
        BlockHeader("پرخواننده‌ها", "ادعیه و زیارات مشهور")
        LazyRow(Modifier.height(196.dp), contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            itemsIndexed(data, key = { _, e -> e.key }) { i, e ->
                GradientCard(Palettes.all[i % Palettes.all.size], Modifier.width(158.dp).height(196.dp), ornament = 140.dp, onClick = { Nav.open(e) }) {
                    Column(Modifier.fillMaxSize().padding(16.dp)) {
                        Box(Modifier.size(36.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.16f)), contentAlignment = Alignment.Center) {
                            Icon(entryIcon(e), null, tint = Color.White, modifier = Modifier.size(18.dp))
                        }
                        Spacer(Modifier.weight(1f))
                        Text(e.kindLabel, color = Color.White.copy(alpha = 0.75f), fontSize = 11.5.sp, fontWeight = FontWeight.Bold)
                        Text(e.displayTitle, color = Color.White, fontSize = 19.sp, fontWeight = FontWeight.Black, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 1.45.em)
                    }
                }
            }
        }
        Spacer(Modifier.height(30.dp))
    }
}

@Composable
private fun SurahCarousel(lib: LibraryData) {
    val data = FEATURED_SURAHS.mapNotNull { lib.surah(it) }
    if (data.isEmpty()) return
    val b = LocalBrand.current
    Column {
        BlockHeader("سوره‌های منتخب", "قرآن کریم", "همه") { Nav.goTab(1) }
        LazyRow(Modifier.height(150.dp), contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            items(data, key = { it.key }) { s ->
                Tile(
                    Modifier.width(124.dp).fillMaxHeight(), shape = RoundedCornerShape(26.dp), color = b.card,
                    border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(b.dark, 0.8f), onClick = { Nav.open(s) },
                ) {
                    Box(Modifier.align(AbsoluteAlignment.TopLeft).absolutePadding(left = 10.dp, top = 10.dp)) {
                        StarBadge(faDigits(s.surahNumber), 30.dp, 10f)
                    }
                    Column(Modifier.fillMaxSize().absolutePadding(left = 12.dp, top = 30.dp, right = 12.dp, bottom = 12.dp)) {
                        Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                            Text(
                                s.arabicName, fontFamily = Fonts.family("Amiri"), fontSize = 26.sp, lineHeight = 1.3.em, maxLines = 1,
                                color = if (b.dark) BrandC.goldLight else BrandC.goldDeep,
                            )
                        }
                        Text(s.title, textAlign = TextAlign.Center, color = b.text, fontWeight = FontWeight.Black, fontSize = 15.sp, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        Text("${faDigits(s.versesCount)} آیه", textAlign = TextAlign.Center, color = b.textSecondary, fontSize = 11.5.sp, modifier = Modifier.fillMaxWidth())
                    }
                }
            }
        }
        Spacer(Modifier.height(30.dp))
    }
}

@Composable
private fun FavStrip(data: List<Entry>) {
    val b = LocalBrand.current
    Column {
        BlockHeader("علاقه‌مندی‌ها", "ذخیره‌شده‌های شما", "همه") { Nav.goTab(3) }
        LazyRow(Modifier.height(52.dp), contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            items(data, key = { it.key }) { e ->
                Tile(
                    Modifier.fillMaxHeight(), shape = RoundedCornerShape(26.dp), color = b.card,
                    border = BorderStroke(1.dp, b.hairline), scale = 0.95f, onClick = { Nav.open(e) },
                ) {
                    Row(Modifier.fillMaxHeight().absolutePadding(right = 16.dp, left = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.size(36.dp).clip(CircleShape).background(Color(0xffd9534f).copy(alpha = 0.12f)), contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.Favorite, null, tint = Color(0xffd9534f), modifier = Modifier.size(17.dp))
                        }
                        Spacer(Modifier.width(10.dp))
                        Text(
                            e.displayTitle, color = b.text, fontSize = 13.5.sp, fontWeight = FontWeight.Bold, maxLines = 1,
                            overflow = TextOverflow.Ellipsis, modifier = Modifier.widthIn(max = 210.dp),
                        )
                        Spacer(Modifier.width(10.dp))
                    }
                }
            }
        }
        Spacer(Modifier.height(30.dp))
    }
}

@Composable
private fun Footer() {
    val b = LocalBrand.current
    Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
        Tile(
            Modifier.height(46.dp), shape = RoundedCornerShape(23.dp), color = b.card,
            border = BorderStroke(1.dp, b.hairline), onClick = { Nav.push(Route.About) },
        ) {
            Row(Modifier.fillMaxHeight().padding(horizontal = 18.dp), verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Outlined.Info, null, tint = b.primary, modifier = Modifier.size(18.dp))
                Spacer(Modifier.width(8.dp))
                Text("درباره برنامه و منابع", color = b.text, fontWeight = FontWeight.Bold, fontSize = 13.sp)
            }
        }
        Spacer(Modifier.height(18.dp))
        OrnamentDivider(b.accent.copy(alpha = 0.6f), 120.dp)
        Spacer(Modifier.height(8.dp))
        Text("مفاتیح یمانی", fontFamily = Fonts.display, color = b.textMuted, fontSize = 16.sp)
    }
}
