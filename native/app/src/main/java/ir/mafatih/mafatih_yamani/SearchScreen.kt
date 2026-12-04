package ir.mafatih.mafatih_yamani

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ManageSearch
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext

private val SEARCH_DIACRITICS = Regex("[\\u064B-\\u065F\\u0670]")
private val WS = Regex("\\s+")

/** Port of _normalize in search_screen.dart */
fun searchNormalize(t: String): String = t.trim().lowercase()
    .replace('ي', 'ی').replace('ى', 'ی').replace('ك', 'ک').replace('ة', 'ه').replace('ۀ', 'ه')
    .replace('ؤ', 'و').replace('إ', 'ا').replace('أ', 'ا').replace('ٱ', 'ا')
    .replace(SEARCH_DIACRITICS, "").replace('\u200c', ' ').replace(WS, " ")

class SearchHit(val entry: Entry, val subtitle: String, val snippet: String?)

private val GROUPS = listOf(
    Triple(Kind.DUA, "ادعیه", Icons.Rounded.AutoStories),
    Triple(Kind.AMAL, "اعمال", Icons.Rounded.CalendarMonth),
    Triple(Kind.ZIYARAT, "زیارات", Icons.Rounded.Mosque),
    Triple(Kind.QURAN, "قرآن کریم", Icons.AutoMirrored.Rounded.MenuBook),
)
private val SUGGESTIONS = listOf("کمیل", "عاشورا", "توسل", "ندبه", "عهد", "جامعه کبیره", "یس", "صلوات", "حرز", "جوشن", "نماز شب", "استخاره")

private fun snippetOf(text: String, nq: String): String? {
    val lines = text.split('\n')
    for (l in lines) {
        val n = searchNormalize(l)
        val i = n.indexOf(nq)
        if (i >= 0) {
            val start = (i - 40).coerceAtLeast(0)
            val end = (i + nq.length + 60).coerceAtMost(n.length)
            return (if (start > 0) "…" else "") + n.substring(start, end) + (if (end < n.length) "…" else "")
        }
    }
    return null
}

private fun runSearch(lib: LibraryData, query: String, content: Boolean): List<SearchHit> {
    val nq = searchNormalize(query)
    if (nq.isEmpty()) return emptyList()
    val out = ArrayList<SearchHit>()
    fun scan(list: List<Entry>, sub: (Entry) -> String) {
        for (e in list) {
            if (searchNormalize(e.title).contains(nq) || (e.kind == Kind.QURAN && searchNormalize(e.arabicName).contains(nq))) {
                out.add(SearchHit(e, sub(e), null)); continue
            }
            if (!content) continue
            for (s in e.sections) {
                val sn = if (searchNormalize(s.arabic).contains(nq)) snippetOf(s.arabic, nq)
                else if (searchNormalize(s.translation).contains(nq)) snippetOf(s.translation, nq) else null
                if (sn != null) { out.add(SearchHit(e, sub(e), sn)); break }
            }
        }
    }
    scan(lib.duas) { "دعا" }
    scan(lib.amals) { "اعمال" }
    scan(lib.ziyarat) { "زیارت" }
    scan(lib.quran) { "قرآن کریم • سوره ${faDigits(it.surahNumber)}" }
    return out
}

@Composable
fun SearchScreen(lib: LibraryData?) {
    val b = LocalBrand.current
    val focus = LocalFocusManager.current
    var query by rememberSaveable { mutableStateOf("") }
    var content by rememberSaveable { mutableStateOf(false) }
    var typeFilter by rememberSaveable { mutableStateOf<String?>(null) }
    var results by remember { mutableStateOf<List<SearchHit>?>(null) }
    var busy by remember { mutableStateOf(false) }
    val expanded = remember { mutableStateMapOf<String, Boolean>() }

    LaunchedEffect(query, content, lib) {
        if (lib == null || query.isBlank()) { results = null; busy = false; return@LaunchedEffect }
        delay(250)
        busy = true
        results = withContext(Dispatchers.Default) { runSearch(lib, query, content) }
        busy = false
    }

    LazyColumn(Modifier.fillMaxSize()) {
        item {
            PageHero("جستجو", "کتابخانه را بگردید") {
                Row(
                    Modifier.weight(1f).height(52.dp).clip(RoundedCornerShape(26.dp)).background(Color.White)
                        .padding(horizontal = 16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(Icons.Rounded.Search, null, tint = AppColors.teal, modifier = Modifier.size(22.dp))
                    Spacer(Modifier.width(10.dp))
                    Box(Modifier.weight(1f)) {
                        if (query.isEmpty()) Text("دعا، زیارت، عمل یا سوره…", color = Color(0xff8a9894), fontSize = 15.sp)
                        BasicTextField(
                            value = query, onValueChange = { query = it; typeFilter = null },
                            singleLine = true,
                            textStyle = TextStyle(color = Color(0xff1b2a27), fontSize = 15.sp, fontFamily = LocalUiFont.current),
                            cursorBrush = SolidColor(AppColors.teal),
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                            keyboardActions = KeyboardActions(onSearch = { AppState.addSearch(query); focus.clearFocus() }),
                            modifier = Modifier.fillMaxWidth(),
                        )
                    }
                    if (query.isNotEmpty()) {
                        Icon(
                            Icons.Rounded.Close, "پاک کردن", tint = Color(0xff5b6b67),
                            modifier = Modifier.size(22.dp).clip(RoundedCornerShape(11.dp)).clickable { query = "" },
                        )
                    }
                }
            }
        }
        item {
            Row(Modifier.padding(16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Pill("فقط در عنوان‌ها", !content, Icons.Rounded.Title) { content = false }
                Pill("عنوان و محتوا", content, Icons.AutoMirrored.Rounded.ManageSearch) { content = true }
            }
        }
        if (lib == null) { item { SoftLoader() }; return@LazyColumn }

        val res = results
        if (query.isBlank() || res == null) {
            if (busy || (query.isNotBlank() && res == null)) { item { SoftLoader() } }
            else {
                if (AppState.recentSearches.isNotEmpty()) {
                    item { BlockHeader("جستجوهای اخیر", null, "پاک کردن") { AppState.clearSearches() } }
                    item {
                        FlowRow(Modifier.padding(horizontal = 16.dp).padding(bottom = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            AppState.recentSearches.forEach { q -> Pill(q, false, Icons.Rounded.History) { query = q } }
                        }
                    }
                }
                item { BlockHeader("پرجستجوها", "پیشنهاد برای شما") }
                item {
                    FlowRow(Modifier.padding(horizontal = 16.dp).padding(bottom = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        SUGGESTIONS.forEach { q -> Pill(q, false, Icons.Rounded.TrendingUp) { query = q } }
                    }
                }
                item { BlockHeader("مرور بر اساس دسته") }
                val counts = mapOf(
                    "duas" to lib.duas.count { it.category == "duas" },
                    "amal" to lib.amals.count { it.category == "amal" },
                    "ziyarat" to lib.ziyarat.count { it.category == "ziyarat" },
                    "maaref" to lib.amals.count { it.category == "maaref" },
                    "quran" to lib.quran.size,
                    "other" to lib.duas.count { it.category == "other" } + lib.amals.count { it.category == "other" },
                )
                items(lib.categories.filter { it.id != "favorite" }, key = { "cat" + it.id }) { c ->
                    SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 5.dp), radius = 18.dp, onClick = { Nav.openCategory(c) }) {
                        Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                            IconBox(categoryIcon(c.icon), 40.dp)
                            Spacer(Modifier.width(12.dp))
                            Text(c.title, color = b.text, fontSize = 15.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                            Text(faDigits(counts[c.id] ?: 0), color = b.textMuted, fontSize = 13.sp)
                            Icon(Icons.Rounded.ChevronLeft, null, tint = b.textMuted)
                        }
                    }
                }
            }
        } else if (res.isEmpty()) {
            item { EmptyState(Icons.Rounded.SearchOff, "نتیجه‌ای پیدا نشد", "عبارت دیگری را امتحان کنید یا جستجو در محتوا را فعال کنید.") }
        } else {
            val byType = res.groupBy { it.entry.kind }
            val groups = GROUPS.filter { byType[it.first] != null }
            item {
                LazyRow(contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 8.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    item { Pill("همه نتایج", typeFilter == null, null, res.size) { typeFilter = null } }
                    items(groups, key = { it.first.name }) { g -> Pill(g.second, typeFilter == g.first.name, g.third, byType[g.first]!!.size) { typeFilter = g.first.name } }
                }
            }
            for (g in groups) {
                if (typeFilter != null && typeFilter != g.first.name) continue
                val hits = byType[g.first]!!
                val showAll = typeFilter != null || expanded[g.first.name] == true
                val shown = if (showAll) hits else hits.take(5)
                item(key = "h" + g.first.name) { GroupHeader(g.second, g.third, hits.size) }
                items(shown, key = { g.first.name + it.entry.key }) { h -> HitRow(h, query) }
                if (!showAll && hits.size > 5) item(key = "m" + g.first.name) {
                    Box(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 6.dp), contentAlignment = Alignment.Center) {
                        Pill("مشاهده همه ${faDigits(hits.size)} مورد", false, Icons.Rounded.ExpandMore) { expanded[g.first.name] = true }
                    }
                }
            }
        }
        item { Spacer(Modifier.height(BottomSpace)) }
    }
}

@Composable
private fun GroupHeader(title: String, icon: ImageVector, count: Int) {
    val b = LocalBrand.current
    Row(Modifier.padding(start = 20.dp, end = 20.dp, top = 14.dp, bottom = 6.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, null, tint = b.accent, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(8.dp))
        Text(title, color = b.text, fontSize = 16.sp, fontWeight = FontWeight.ExtraBold)
        Spacer(Modifier.width(8.dp))
        Text(faDigits(count), color = b.textMuted, fontSize = 13.sp)
    }
}

@Composable
private fun HitRow(h: SearchHit, query: String) {
    val b = LocalBrand.current
    val nq = searchNormalize(query)
    SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 4.dp), radius = 18.dp, onClick = { AppState.addSearch(query); Nav.open(h.entry) }) {
        Row(Modifier.padding(12.dp), verticalAlignment = Alignment.Top) {
            IconBox(entryIcon(h.entry), 38.dp, radius = 12.dp)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(highlight(h.entry.displayTitle, nq, b.accent), color = b.text, fontSize = 15.sp, fontWeight = FontWeight.Bold, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Text(h.subtitle, color = b.textMuted, fontSize = 11.5.sp)
                if (h.snippet != null) {
                    Spacer(Modifier.height(4.dp))
                    Text(
                        highlight(h.snippet, nq, b.accent), color = b.textSecondary, fontSize = 13.sp, lineHeight = 22.sp,
                        maxLines = 3, overflow = TextOverflow.Ellipsis, fontFamily = LocalArabicFont.current,
                    )
                }
            }
        }
    }
}

private fun highlight(text: String, nq: String, color: Color) = buildAnnotatedString {
    val i = if (nq.isEmpty()) -1 else text.indexOf(nq)
    if (i < 0) { append(text); return@buildAnnotatedString }
    append(text.substring(0, i))
    withStyle(SpanStyle(color = color, fontWeight = FontWeight.ExtraBold, background = color.copy(alpha = 0.12f))) { append(text.substring(i, i + nq.length)) }
    append(text.substring(i + nq.length))
}
