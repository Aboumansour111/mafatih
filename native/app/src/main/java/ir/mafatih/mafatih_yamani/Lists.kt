package ir.mafatih.mafatih_yamani

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// ───────────────────────── Category ─────────────────────────

private class CatMeta(val eyebrow: String, val glyph: String, val unit: String, val featured: String?)

private class Chip(val id: String, val title: String, val icon: ImageVector, val count: Int)

private fun catMeta(id: String) = when (id) {
    "duas" -> CatMeta("دعا و نیایش", "دعاء", "دعا", "مشهور")
    "amal" -> CatMeta("اعمال و مناسبت‌ها", "أعمال", "عمل", "اعمال ماهانه")
    "ziyarat" -> CatMeta("زیارت‌نامه‌ها", "زيارة", "زیارت", "مشهور")
    "maaref" -> CatMeta("احادیث، سخنان و توصیه‌ها", "حديث", "مورد", null)
    else -> CatMeta("ادعیه و اعمال تکمیلی", "ملحقات", "مورد", null)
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
    val b = LocalBrand.current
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
            out.add(Chip(s.id, s.title, categoryIcon(s.icon), counts[s.id] ?: 0)); used.add(s.id)
        }
        counts.keys.filter { it.isNotEmpty() && it !in used }.sorted().forEach { out.add(Chip(it, it, subIcon(it), counts[it]!!)) }
        if ((counts[""] ?: 0) > 0) out.add(Chip("", otherLabel(id), Icons.Rounded.MoreHoriz, counts[""]!!))
        out
    }
    var selected by rememberSaveable { mutableStateOf<String?>(null) }
    fun subTitle(s: String) = if (s.isEmpty()) otherLabel(id) else cat.subcategories.firstOrNull { it.id == s }?.title ?: s
    val visible = if (selected == null) entries else entries.filter { it.subcategory.trim() == selected }
    val featured = if (meta.featured == null || selected != null) emptyList() else entries.filter { it.subcategory.trim() == meta.featured }.take(10)

    LazyColumn(Modifier.fillMaxSize()) {
        item {
            PageHero(
                title = if (selected == null) cat.title else subTitle(selected!!),
                eyebrow = if (selected == null) meta.eyebrow else cat.title,
                glyph = meta.glyph,
                onBack = { Nav.pop() },
            ) {
                HeroChip("${faDigits(visible.size)} ${meta.unit}", Icons.Rounded.Layers, AppColors.goldSoft)
                if (chips.isNotEmpty()) HeroChip("${faDigits(chips.size)} بخش", Icons.Rounded.Category, AppColors.goldSoft)
            }
        }
        if (chips.isNotEmpty()) item {
            LazyRow(contentPadding = PaddingValues(16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                item { Pill("همه", selected == null, Icons.Rounded.GridView, entries.size) { selected = null } }
                items(chips, key = { "c" + it.id }) { c -> Pill(c.title, selected == c.id, c.icon, c.count) { selected = c.id } }
            }
        }
        if (featured.isNotEmpty()) {
            item { BlockHeader(subTitle(meta.featured!!), "برگزیده‌ها", "همه") { selected = meta.featured } }
            item {
                LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.padding(bottom = 18.dp)) {
                    items(featured, key = { "f" + it.key }) { e ->
                        Box(
                            Modifier.width(150.dp).height(110.dp).clip(RoundedCornerShape(22.dp))
                                .background(Brush.linearGradient(b.hero)).clickable { Nav.open(e) }
                        ) {
                            PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.06f), 36.dp)
                            Column(Modifier.padding(12.dp).fillMaxHeight()) {
                                Icon(entryIcon(e), null, tint = AppColors.goldSoft, modifier = Modifier.size(20.dp))
                                Spacer(Modifier.weight(1f))
                                Text(e.displayTitle, color = Color.White, fontSize = 14.sp, fontWeight = FontWeight.ExtraBold, maxLines = 2, overflow = TextOverflow.Ellipsis, lineHeight = 21.sp)
                            }
                        }
                    }
                }
            }
        }
        if (visible.isEmpty()) {
            item {
                EmptyState(
                    Icons.Rounded.Inbox, when (id) {
                        "duas" -> "هنوز دعایی در این زیرمجموعه اضافه نشده است."
                        "amal" -> "هنوز عملی در این زیرمجموعه اضافه نشده است."
                        "ziyarat" -> "هنوز زیارتی در این زیرمجموعه اضافه نشده است."
                        else -> "هنوز موردی در ملحقات اضافه نشده است."
                    }
                )
            }
        } else {
            items(visible, key = { it.key }) { e ->
                val sub = e.subcategory.trim()
                EntryRow(e, subtitle = if (sub.isEmpty()) e.kindLabel else "${e.kindLabel} • ${subTitle(sub)}")
            }
        }
        item { Spacer(Modifier.navigationBarsPadding().height(24.dp)) }
    }
}

// ───────────────────────── Quran ─────────────────────────

@Composable
fun QuranScreen(lib: LibraryData?) {
    val b = LocalBrand.current
    var filter by rememberSaveable { mutableStateOf("all") }
    LazyColumn(Modifier.fillMaxSize()) {
        val all = lib?.quran?.sortedBy { it.surahNumber } ?: emptyList()
        item {
            PageHero("قرآن کریم", "تلاوت و تدبر", "القرآن") {
                if (lib != null) {
                    HeroChip("${faDigits(all.size)} سوره", Icons.AutoMirrored.Rounded.MenuBook, AppColors.goldSoft)
                    HeroChip("${faDigits(all.sumOf { it.versesCount })} آیه", Icons.Rounded.AutoStories, AppColors.goldSoft)
                }
            }
        }
        if (lib == null) { item { SoftLoader() }; return@LazyColumn }
        val featured = FEATURED_SURAHS.take(6).mapNotNull { lib.surah(it) }
        if (featured.isNotEmpty()) {
            item { Column { Spacer(Modifier.height(18.dp)); BlockHeader("پرخوانده‌ترین سوره‌ها", "برای شروع") } }
            item {
                LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    items(featured, key = { "f" + it.key }) { s ->
                        Box(
                            Modifier.width(168.dp).height(132.dp).clip(RoundedCornerShape(24.dp))
                                .background(Brush.linearGradient(if (s.surahNumber % 2 == 0) AppColors.goldGradient else b.hero))
                                .clickable { Nav.open(s) }
                        ) {
                            PatternOverlay(Modifier.matchParentSize(), Color.White.copy(alpha = 0.07f), 36.dp)
                            Column(Modifier.padding(14.dp).fillMaxHeight()) {
                                Text("سوره ${faDigits(s.surahNumber)}", color = Color.White.copy(alpha = 0.75f), fontSize = 11.5.sp, fontWeight = FontWeight.Bold)
                                Spacer(Modifier.weight(1f))
                                Text(s.arabicName, fontFamily = LocalArabicFont.current, color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.Bold, maxLines = 1)
                                Text("سوره ${s.title} • ${faDigits(s.versesCount)} آیه", color = Color.White.copy(alpha = 0.8f), fontSize = 11.5.sp, maxLines = 1)
                            }
                        }
                    }
                }
            }
        }
        item {
            LazyRow(contentPadding = PaddingValues(16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                item { Pill("همه سوره‌ها", filter == "all", null, all.size) { filter = "all" } }
                item { Pill("جزء سی‌ام", filter == "juz30", null, all.count { it.surahNumber >= 78 }) { filter = "juz30" } }
                item { Pill("کوتاه", filter == "short", null, all.count { it.versesCount <= 11 }) { filter = "short" } }
                item { Pill("بلند", filter == "long", null, all.count { it.versesCount >= 20 }) { filter = "long" } }
            }
        }
        val list = all.filter {
            when (filter) {
                "juz30" -> it.surahNumber >= 78
                "short" -> it.versesCount <= 11
                "long" -> it.versesCount >= 20
                else -> true
            }
        }
        items(list, key = { it.key }) { s -> EntryRow(s, subtitle = "${s.arabicName} • ${faDigits(s.versesCount)} آیه") }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}

// ───────────────────────── Favorites ─────────────────────────

private fun favType(e: Entry) = when {
    e.category == "other" -> "other"
    e.kind == Kind.DUA -> "dua"
    e.kind == Kind.AMAL -> "amal"
    e.kind == Kind.ZIYARAT -> "ziyarat"
    else -> "quran"
}

@Composable
fun FavoritesScreen(lib: LibraryData?) {
    var filter by rememberSaveable { mutableStateOf("all") }
    val favs = lib?.let { l -> AppState.favorites.reversed().mapNotNull { l.find(it) } } ?: emptyList()
    val types = listOf(
        Triple("dua", "ادعیه", Icons.Rounded.AutoStories),
        Triple("amal", "اعمال", Icons.Rounded.CalendarMonth),
        Triple("ziyarat", "زیارات", Icons.Rounded.Mosque),
        Triple("quran", "قرآن", Icons.AutoMirrored.Rounded.MenuBook),
        Triple("other", "ملحقات", Icons.Rounded.AutoAwesome),
    ).filter { t -> favs.any { favType(it) == t.first } }
    val visible = if (filter == "all") favs else favs.filter { favType(it) == filter }
    LazyColumn(Modifier.fillMaxSize()) {
        item {
            PageHero("علاقه‌مندی‌ها", "ذخیره‌شده‌های شما", colors = AppColors.roseGradient) {
                HeroChip(if (favs.isEmpty()) "مطالب محبوب خود را با لمس قلب ذخیره کنید" else "${faDigits(favs.size)} مورد", Icons.Rounded.Favorite)
            }
        }
        if (lib == null) { item { SoftLoader() }; return@LazyColumn }
        if (favs.isEmpty()) {
            item {
                EmptyState(Icons.Rounded.FavoriteBorder, "هنوز محتوایی به علاقه‌مندی‌ها اضافه نشده است.", "با لمس آیکون قلب، محتوا را اینجا ذخیره کنید.") {
                    Pill("کاوش در مفاتیح", true, Icons.Rounded.Explore) { Nav.goTab(0) }
                }
            }
        } else {
            item {
                LazyRow(contentPadding = PaddingValues(16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    item { Pill("همه", filter == "all", null, favs.size) { filter = "all" } }
                    items(types, key = { it.first }) { t -> Pill(t.second, filter == t.first, t.third, favs.count { favType(it) == t.first }) { filter = t.first } }
                }
            }
            items(visible, key = { it.key }) { e -> EntryRow(e) }
        }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}
