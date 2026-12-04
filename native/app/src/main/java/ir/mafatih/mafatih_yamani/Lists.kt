package ir.mafatih.mafatih_yamani

import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.PageSize
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp

// ───────────────────────── Category ─────────────────────────

private class CatMeta(val eyebrow: String, val icon: ImageVector, val glyph: String, val unit: String, val featured: String?)

private class Chip(val id: String, val title: String, val icon: ImageVector, val count: Int)

private fun catMeta(id: String) = when (id) {
    "duas" -> CatMeta("دعا و نیایش", Icons.Rounded.AutoStories, "دعاء", "دعا", "مشهور")
    "amal" -> CatMeta("اعمال و مناسبت‌ها", Icons.Rounded.CalendarMonth, "أعمال", "عمل", "اعمال ماهانه")
    "ziyarat" -> CatMeta("زیارت‌نامه‌ها", Icons.Rounded.Mosque, "زيارة", "زیارت", "مشهور")
    "maaref" -> CatMeta("احادیث، سخنان و توصیه‌ها", Icons.Rounded.Lightbulb, "حديث", "مورد", null)
    else -> CatMeta("ادعیه و اعمال تکمیلی", Icons.Rounded.AutoAwesome, "ملحقات", "مورد", null)
}

private fun otherLabel(id: String) = when (id) {
    "duas" -> "سایر دعاها"
    "amal" -> "سایر اعمال"
    "ziyarat" -> "سایر زیارات"
    "maaref" -> "سایر احادیث و توصیه‌ها"
    else -> "سایر"
}

private fun categoryEntries(id: String, lib: LibraryData): List<Entry> = when (id) {
    "duas" -> lib.duas.filter { it.category == id }
    "amal", "maaref" -> lib.amals.filter { it.category == id }
    "ziyarat" -> lib.ziyarat.filter { it.category == id }
    "other" -> (lib.duas.filter { it.category == "other" } + lib.amals.filter { it.category == "other" })
        .sortedWith { a, b -> comparePersian(a.displayTitle, b.displayTitle) }
    else -> emptyList()
}

@Composable
fun CategoryScreen(cat: Category, lib: LibraryData) {
    val id = cat.id
    val meta = catMeta(id)
    val entries = remember(id, lib) { categoryEntries(id, lib) }
    val chips = remember(id, lib) {
        val counts = LinkedHashMap<String, Int>()
        for (e in entries) { val s = e.subcategory.trim(); counts[s] = (counts[s] ?: 0) + 1 }
        val out = ArrayList<Chip>()
        val used = HashSet<String>()
        for (s in cat.subcategories) {
            if ((counts[s.id] ?: 0) == 0 && id != "duas" && id != "ziyarat") continue
            out.add(Chip(s.id, s.title, categoryIcon(s.icon, s.id), counts[s.id] ?: 0)); used.add(s.id)
        }
        counts.keys.filter { it.isNotEmpty() && it !in used }.sorted().forEach { out.add(Chip(it, it, subIcon(it), counts[it]!!)) }
        if ((counts[""] ?: 0) > 0) out.add(Chip("", otherLabel(id), Icons.Rounded.MoreHoriz, counts[""]!!))
        out
    }
    var selected by rememberSaveable { mutableStateOf<String?>(null) }
    BackHandler(enabled = selected != null) { selected = null }
    fun subTitle(s: String) = if (s.isEmpty()) otherLabel(id) else cat.subcategories.firstOrNull { it.id == s }?.title ?: s
    val visible = if (selected == null) entries else entries.filter { it.subcategory.trim() == selected }
    val featured = if (meta.featured == null) emptyList() else entries.filter { it.subcategory.trim() == meta.featured }.take(10)
    val state = rememberLazyListState()

    val chipRow: @Composable () -> Unit = {
        PillRow {
            item { ChoicePill("همه", selected == null, Icons.Rounded.Apps, entries.size) { selected = null } }
            items(chips, key = { "c" + it.id }) { c -> ChoicePill(c.title, selected == c.id, c.icon, c.count) { selected = c.id } }
        }
    }

    CollapsingScreen(
        hero = HeroSpec(
            title = if (selected == null) cat.title else subTitle(selected!!),
            eyebrow = if (selected == null) meta.eyebrow else cat.title,
            icon = meta.icon, expandedHeight = 236.dp, canPop = true,
            onBack = { if (selected != null) selected = null else Nav.pop() },
            bigGlyph = meta.glyph,
            actions = listOf<@Composable () -> Unit>({ ThemeGlassButton() }),
            footer = {
                LazyRow(contentPadding = PaddingValues(horizontal = 22.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    item { HeroStat(meta.icon, "${faDigits(visible.size)} ${meta.unit}") }
                    item { HeroStat(Icons.Rounded.Layers, "${faDigits(chips.size)} بخش") }
                }
            },
        ),
        state = state, stickyKey = "chips", stickyHeight = 66.dp, sticky = chipRow,
    ) {
        if (selected == null && featured.size >= 3) {
            item(key = "feat") {
                Column {
                    Spacer(Modifier.height(22.dp))
                    BlockHeader(subTitle(meta.featured!!), "برگزیده‌ها", "همه") { selected = meta.featured }
                    LazyRow(Modifier.height(168.dp), contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        itemsIndexed(featured, key = { _, e -> "f" + e.key }) { i, e ->
                            GradientCard(Palettes.all[i % Palettes.all.size], Modifier.width(176.dp).height(168.dp), ornament = 130.dp, onClick = { Nav.open(e) }) {
                                Column(Modifier.fillMaxSize().padding(16.dp)) {
                                    Icon(entryIcon(e), null, tint = BrandC.goldLight, modifier = Modifier.size(22.dp))
                                    Spacer(Modifier.weight(1f))
                                    Text(e.displayTitle, maxLines = 3, overflow = TextOverflow.Ellipsis, color = Color.White, fontSize = 17.sp, fontWeight = FontWeight.Black, lineHeight = 1.45.em)
                                }
                            }
                        }
                    }
                    Spacer(Modifier.height(10.dp))
                }
            }
        } else item(key = "gap") { Spacer(Modifier.height(10.dp)) }
        item(key = "chips") { ChipBar(66.dp) { chipRow() } }
        if (visible.isEmpty()) {
            item(key = "empty") {
                Box(Modifier.padding(top = 40.dp)) {
                    EmptyState(
                        Icons.Outlined.AutoStories, when (id) {
                            "duas" -> "هنوز دعایی در این زیرمجموعه اضافه نشده است."
                            "amal" -> "هنوز عملی در این زیرمجموعه اضافه نشده است."
                            "ziyarat" -> "هنوز زیارتی در این زیرمجموعه اضافه نشده است."
                            else -> "هنوز موردی در ملحقات اضافه نشده است."
                        }
                    )
                }
            }
        } else {
            item(key = "gtop") { Spacer(Modifier.height(6.dp)) }
            gridRows(visible, key = { it.key }) { e ->
                ContentTile(
                    e.displayTitle, entryIcon(e), e.key,
                    meta = if (selected == null) subTitle(e.subcategory.trim()) else e.kindLabel,
                ) { Nav.open(e) }
            }
        }
        item { Spacer(Modifier.navigationBarsPadding().height(28.dp)) }
    }
}

// ───────────────────────── Quran ─────────────────────────

private val QURAN_FEATURED = listOf(36, 1, 97, 112, 78, 89, 113, 114)

@Composable
fun QuranScreen(lib: LibraryData?) {
    val b = LocalBrand.current
    var filter by rememberSaveable { mutableStateOf("all") }
    val all = remember(lib) { lib?.quran?.sortedBy { it.surahNumber } ?: emptyList() }
    val total = remember(all) { all.sumOf { it.versesCount } }
    val featured = remember(lib) { QURAN_FEATURED.mapNotNull { lib?.surah(it) } }
    val list = all.filter {
        when (filter) {
            "juz30" -> it.surahNumber >= 78
            "short" -> it.versesCount <= 11
            "long" -> it.versesCount >= 20
            else -> true
        }
    }
    val chipRow: @Composable () -> Unit = {
        PillRow {
            item { ChoicePill("همه سوره‌ها", filter == "all", null, all.size) { filter = "all" } }
            item { ChoicePill("جزء سی‌ام", filter == "juz30", null, all.count { it.surahNumber >= 78 }) { filter = "juz30" } }
            item { ChoicePill("کوتاه", filter == "short", null, all.count { it.versesCount <= 11 }) { filter = "short" } }
            item { ChoicePill("بلند", filter == "long", null, all.count { it.versesCount >= 20 }) { filter = "long" } }
        }
    }
    @Suppress("DEPRECATION")
    val book = Icons.Rounded.MenuBook
    CollapsingScreen(
        hero = HeroSpec(
            title = "قرآن کریم", eyebrow = "تلاوت و تدبر", icon = book, expandedHeight = 238.dp,
            bigGlyph = "القرآن", actions = listOf<@Composable () -> Unit>({ ThemeGlassButton() }),
            footer = if (lib == null) null else ({
                LazyRow(contentPadding = PaddingValues(horizontal = 22.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    item { HeroStat(book, "${faDigits(all.size)} سوره") }
                    item { HeroStat(Icons.Rounded.FormatListNumbered, "${faDigits(total)} آیه") }
                }
            }),
        ),
        stickyKey = "chips", sticky = chipRow,
    ) {
        if (lib == null) { item { SoftLoader(Modifier.padding(vertical = 80.dp)) }; return@CollapsingScreen }
        item(key = "feat") {
            Column {
                Spacer(Modifier.height(22.dp))
                BlockHeader("پرخوانده‌ترین سوره‌ها", "برای شروع")
                val pager = rememberPagerState { featured.size }
                val width = LocalConfiguration.current.screenWidthDp.dp
                HorizontalPager(
                    pager, Modifier.fillMaxWidth().height(214.dp), pageSize = PageSize.Fixed(width * 0.84f), beyondViewportPageCount = 1,
                ) { i ->
                    Box(Modifier.absolutePadding(right = if (i == 0) 16.dp else 6.dp, left = 6.dp)) {
                        FeaturedSurah(featured[i], Palettes.all[i % Palettes.all.size])
                    }
                }
                Row(Modifier.fillMaxWidth().padding(top = 14.dp, bottom = 18.dp), horizontalArrangement = Arrangement.Center) {
                    for (i in featured.indices) {
                        val sel = i == pager.currentPage
                        val w by animateDpAsState(if (sel) 22.dp else 7.dp, tween(280), label = "dot")
                        Box(
                            Modifier.padding(horizontal = 3.dp).width(w).height(7.dp).clip(RoundedCornerShape(4.dp))
                                .background(if (sel) b.primary else b.primary.copy(alpha = 0.2f))
                        )
                    }
                }
            }
        }
        item(key = "chips") { ChipBar { chipRow() } }
        item(key = "gtop") { Spacer(Modifier.height(8.dp)) }
        gridRows(list, key = { it.key }) { s -> SurahTile(s) }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}

@Composable
private fun FeaturedSurah(s: Entry, colors: List<Color>) {
    GradientCard(colors, Modifier.fillMaxWidth().height(214.dp), radius = 30.dp, ornament = 220.dp, onClick = { Nav.open(s) }) {
        Column(Modifier.fillMaxSize().padding(horizontal = 20.dp, vertical = 18.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(
                    Modifier.height(30.dp).clip(RoundedCornerShape(15.dp)).background(Color.White.copy(alpha = 0.16f)).padding(horizontal = 12.dp),
                    contentAlignment = Alignment.Center,
                ) { Text("سوره ${faDigits(s.surahNumber)}", color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.ExtraBold) }
                Spacer(Modifier.weight(1f))
                Box(Modifier.size(40.dp), contentAlignment = Alignment.Center) { FavoriteButton(s.key, 22.dp, Color.White.copy(alpha = 0.7f)) }
            }
            Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.CenterEnd) {
                Text(s.arabicName, fontFamily = Fonts.family("Amiri"), fontSize = 46.sp, lineHeight = 1.3.em, color = BrandC.goldLight, maxLines = 1)
            }
            Row(verticalAlignment = Alignment.Bottom) {
                Column(Modifier.weight(1f)) {
                    Text("سوره ${s.title}", color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.Black, lineHeight = 1.4.em, maxLines = 1)
                    Text("${faDigits(s.versesCount)} آیه", color = Color.White.copy(alpha = 0.75f), fontSize = 12.5.sp)
                }
                Box(Modifier.size(46.dp).clip(CircleShape).background(Color.White), contentAlignment = Alignment.Center) {
                    Icon(Icons.Rounded.PlayArrow, null, tint = colors[1], modifier = Modifier.size(28.dp))
                }
            }
        }
    }
}

@Composable
private fun SurahTile(s: Entry) {
    val b = LocalBrand.current
    Tile(
        Modifier.fillMaxWidth().height(168.dp), shape = RoundedCornerShape(24.dp), color = b.card,
        border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(b.dark, 0.8f), scale = 0.96f, onClick = { Nav.open(s) },
    ) {
        Box(Modifier.matchParentSize().drawBehind {
            rosetteAt(left = (-40).dp, bottom = (-44).dp, size = 130.dp, color = b.accent.copy(alpha = if (b.dark) 0.10f else 0.13f))
        })
        Column(Modifier.fillMaxSize().absolutePadding(left = 4.dp, top = 8.dp, right = 12.dp, bottom = 14.dp)) {
            Row(verticalAlignment = Alignment.Top) {
                Box(Modifier.padding(top = 4.dp)) { StarBadge(faDigits(s.surahNumber), 38.dp, 12f) }
                Spacer(Modifier.weight(1f))
                Box(Modifier.size(42.dp), contentAlignment = Alignment.Center) { FavoriteButton(s.key, 20.dp, b.textMuted) }
            }
            Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                Text(s.arabicName, fontFamily = Fonts.family("Amiri"), fontSize = 27.sp, lineHeight = 1.3.em, maxLines = 1, color = if (b.dark) BrandC.goldLight else BrandC.goldDeep)
            }
            Text(s.title, color = b.text, fontWeight = FontWeight.Black, fontSize = 16.sp, lineHeight = 1.4.em, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text("${faDigits(s.versesCount)} آیه", color = b.textSecondary, fontSize = 12.sp)
        }
    }
}

// ───────────────────────── Favorites ─────────────────────────

private fun favType(e: Entry) = when {
    e.kind == Kind.QURAN -> "quran"
    e.kind == Kind.ZIYARAT -> "ziyarat"
    e.category == "other" -> "other"
    e.kind == Kind.DUA -> "dua"
    else -> "amal"
}

@Composable
fun FavoritesScreen(lib: LibraryData?) {
    val b = LocalBrand.current
    var filter by rememberSaveable { mutableStateOf("all") }
    val favs = lib?.let { l -> AppState.favorites.reversed().mapNotNull { l.find(it) } } ?: emptyList()
    @Suppress("DEPRECATION")
    val types = listOf(
        Triple("dua", "ادعیه", Icons.Rounded.AutoStories),
        Triple("amal", "اعمال", Icons.Rounded.CalendarMonth),
        Triple("ziyarat", "زیارات", Icons.Rounded.Mosque),
        Triple("quran", "قرآن", Icons.Rounded.MenuBook),
        Triple("other", "ملحقات", Icons.Rounded.AutoAwesome),
    )
    val counts = favs.groupingBy { favType(it) }.eachCount()
    val visible = if (filter == "all") favs else favs.filter { favType(it) == filter }
    val chipRow: @Composable () -> Unit = {
        PillRow {
            item { ChoicePill("همه", filter == "all", Icons.Rounded.Apps, favs.size) { filter = "all" } }
            types.filter { (counts[it.first] ?: 0) > 0 }.forEach { t ->
                item(key = t.first) { ChoicePill(t.second, filter == t.first, t.third, counts[t.first]) { filter = t.first } }
            }
        }
    }
    val topInset = with(LocalDensity.current) { WindowInsets.statusBars.getTop(this).toDp() }
    val bottom = BottomSpace
    CollapsingScreen(
        hero = HeroSpec(
            title = "علاقه‌مندی‌ها", eyebrow = "ذخیره‌شده‌های شما", icon = Icons.Rounded.Favorite, expandedHeight = 220.dp,
            subtitle = if (favs.isEmpty()) "مطالب محبوب خود را با لمس قلب ذخیره کنید" else "${faDigits(favs.size)} مطلب ذخیره‌شده؛ تازه‌ترین‌ها در ابتدا",
            actions = listOf<@Composable () -> Unit>({ ThemeGlassButton() }),
        ),
        stickyKey = "chips", sticky = chipRow,
    ) {
        if (lib == null) { item { SoftLoader(Modifier.padding(vertical = 80.dp)) }; return@CollapsingScreen }
        if (favs.isEmpty()) {
            item(key = "empty") {
                val h = (LocalConfiguration.current.screenHeightDp.dp - topInset - 220.dp - bottom).coerceAtLeast(0.dp)
                Box(Modifier.fillMaxWidth().heightIn(min = h).padding(bottom = 0.dp), contentAlignment = Alignment.Center) {
                    FavEmpty { Nav.goTab(0) }
                }
            }
        } else {
            item(key = "gap") { Spacer(Modifier.height(12.dp)) }
            item(key = "chips") { ChipBar { chipRow() } }
            item(key = "gtop") { Spacer(Modifier.height(6.dp)) }
            gridRows(visible, key = { it.key }) { e -> ContentTile(e.displayTitle, entryIcon(e), e.key, e.kindLabel) { Nav.open(e) } }
        }
        item { Spacer(Modifier.height(bottom)) }
    }
}

@Composable
private fun FavEmpty(onExplore: () -> Unit) {
    val b = LocalBrand.current
    Column(Modifier.padding(horizontal = 32.dp, vertical = 30.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(
            Modifier.size(150.dp).drawBehind { drawRosette(center, size.minDimension / 2, b.accent.copy(alpha = 0.4f)) },
            contentAlignment = Alignment.Center,
        ) {
            Box(Modifier.size(74.dp).clip(CircleShape).background(trbl3(b.hero)), contentAlignment = Alignment.Center) {
                Icon(Icons.Rounded.Favorite, null, tint = BrandC.goldLight, modifier = Modifier.size(32.dp))
            }
        }
        Spacer(Modifier.height(18.dp))
        Text("هنوز محتوایی به علاقه‌مندی‌ها اضافه نشده است.", textAlign = TextAlign.Center, color = b.text, fontWeight = FontWeight.Black, fontSize = 17.sp, lineHeight = 1.6.em)
        Spacer(Modifier.height(6.dp))
        Text("با لمس آیکون قلب، محتوا را اینجا ذخیره کنید.", textAlign = TextAlign.Center, color = b.textSecondary, fontSize = 13.sp)
        Spacer(Modifier.height(20.dp))
        FilledPillButton("کاوش در مفاتیح", Icons.Rounded.Explore, onExplore)
    }
}

/** Material FilledButton.icon as themed in app_theme.dart. */
@Composable
fun FilledPillButton(label: String, icon: ImageVector?, onClick: () -> Unit) {
    val b = LocalBrand.current
    Tile(
        Modifier.heightIn(min = 50.dp), shape = RoundedCornerShape(16.dp),
        color = if (b.dark) Color(0xff1e8277) else Color(0xff006a60), onClick = onClick,
    ) {
        Row(Modifier.heightIn(min = 50.dp).padding(start = 16.dp, end = 24.dp), verticalAlignment = Alignment.CenterVertically) {
            if (icon != null) { Icon(icon, null, tint = Color.White, modifier = Modifier.size(18.dp)); Spacer(Modifier.width(8.dp)) }
            Text(label, color = Color.White, fontWeight = FontWeight.Bold, fontSize = 15.sp)
        }
    }
}
