package ir.mafatih.mafatih_yamani

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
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
    Triple(Kind.QURAN, "قرآن کریم", Icons.Rounded.MenuBook),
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
    var focused by remember { mutableStateOf(false) }
    val q = query.trim()

    LaunchedEffect(query, content, lib) {
        if (lib == null || query.isBlank()) { results = null; busy = false; return@LaunchedEffect }
        delay(250)
        busy = true
        results = withContext(Dispatchers.Default) { runSearch(lib, query, content) }
        busy = false
    }
    fun useQuery(v: String) { query = v; typeFilter = null; AppState.addSearch(v) }

    val field: @Composable () -> Unit = {
        Box(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 12.dp)) {
            Tile(
                Modifier.fillMaxWidth().height(60.dp), shape = RoundedCornerShape(30.dp), color = b.card,
                border = BorderStroke(if (focused) 1.6.dp else 1.dp, if (focused) b.primary.copy(alpha = 0.6f) else b.hairline),
                shadows = cardShadow(b.dark, if (b.dark) 0.6f else 1f),
            ) {
                Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically) {
                    Spacer(Modifier.width(18.dp))
                    Icon(Icons.Rounded.Search, null, tint = b.primary, modifier = Modifier.size(26.dp))
                    Spacer(Modifier.width(8.dp))
                    Box(Modifier.weight(1f), contentAlignment = Alignment.CenterStart) {
                        if (query.isEmpty()) Text("دعا، زیارت، عمل یا سوره…", color = b.textMuted, fontSize = 16.sp, maxLines = 1)
                        BasicTextField(
                            value = query, onValueChange = { query = it; typeFilter = null },
                            singleLine = true,
                            textStyle = LocalTextStyle.current.merge(TextStyle(color = b.text, fontSize = 16.sp, fontWeight = FontWeight.SemiBold)),
                            cursorBrush = SolidColor(b.primary),
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                            keyboardActions = KeyboardActions(onSearch = { AppState.addSearch(query); focus.clearFocus() }),
                            modifier = Modifier.fillMaxWidth().padding(vertical = 12.dp).onFocusChanged { focused = it.isFocused },
                        )
                    }
                    if (query.isNotEmpty()) {
                        Box(Modifier.size(48.dp).clip(RoundedCornerShape(14.dp)).clickable { query = ""; typeFilter = null }, contentAlignment = Alignment.Center) {
                            Icon(Icons.Rounded.Cancel, "پاک کردن", tint = b.textMuted, modifier = Modifier.size(24.dp))
                        }
                    } else Spacer(Modifier.width(12.dp))
                }
            }
        }
    }

    Box(Modifier.fillMaxSize().background(b.background)) {
        val state = androidx.compose.foundation.lazy.rememberLazyListState()
        LazyColumn(state = state, modifier = Modifier.fillMaxSize()) {
            item(key = "header") {
                Row(Modifier.fillMaxWidth().statusBarsPadding().padding(start = 20.dp, end = 20.dp, top = 12.dp, bottom = 6.dp), verticalAlignment = Alignment.Bottom) {
                    Column(Modifier.weight(1f)) {
                        Text("کتابخانه را بگردید", color = b.accent, fontSize = 13.sp, fontWeight = FontWeight.ExtraBold)
                        Text("جستجو", fontFamily = Fonts.display, color = b.text, fontSize = 40.sp, lineHeight = 1.35.em)
                    }
                    Text(
                        if (lib == null) "" else "${faDigits(lib.duas.size + lib.amals.size + lib.ziyarat.size + lib.quran.size)} مطلب",
                        color = b.textMuted, fontSize = 12.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(bottom = 10.dp),
                    )
                }
            }
            stickyHeader(key = "field") { Box(Modifier.background(b.background).height(84.dp)) { field() } }
            item(key = "mode") {
                Box(Modifier.padding(start = 16.dp, end = 16.dp, bottom = 18.dp)) {
                    PillSelector(
                        listOf(Triple("title", "فقط در عنوان‌ها", Icons.Rounded.Title), Triple("content", "عنوان و محتوا", Icons.Rounded.ManageSearch)),
                        if (content) "content" else "title",
                    ) { content = it == "content" }
                }
            }
            val res = results
            if (lib == null || (q.isNotEmpty() && (busy || res == null))) {
                item { SoftLoader(Modifier.padding(top = 60.dp)) }
            } else if (q.isEmpty()) {
                if (AppState.recentSearches.isNotEmpty()) {
                    item { BlockHeader("جستجوهای اخیر", null, "پاک کردن") { AppState.clearSearches() } }
                    item {
                        FlowRow(Modifier.padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            AppState.recentSearches.forEach { s -> ChoicePill(s, false, Icons.Rounded.History) { useQuery(s) } }
                        }
                    }
                    item { Spacer(Modifier.height(26.dp)) }
                }
                item { BlockHeader("پرجستجوها", "پیشنهاد برای شما") }
                item {
                    FlowRow(Modifier.padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        SUGGESTIONS.forEach { s -> ChoicePill(s, false, Icons.Rounded.NorthWest) { useQuery(s) } }
                    }
                }
                item { Spacer(Modifier.height(28.dp)) }
                item { BlockHeader("مرور بر اساس دسته") }
                val counts = listOf(
                    lib.duas.count { it.category == "duas" }, lib.amals.count { it.category == "amal" },
                    lib.ziyarat.count { it.category == "ziyarat" }, lib.quran.size,
                )
                gridRows(GROUPS.indices.toList(), key = { "g$it" }) { i ->
                    val g = GROUPS[i]
                    GradientCard(Palettes.all[i], Modifier.fillMaxWidth().height(92.dp), radius = 24.dp, ornament = 110.dp, onClick = {
                        when (g.first) {
                            Kind.QURAN -> Nav.goTab(1)
                            Kind.DUA -> lib.category("duas")?.let { Nav.openCategory(it) }
                            Kind.AMAL -> lib.category("amal")?.let { Nav.openCategory(it) }
                            else -> lib.category("ziyarat")?.let { Nav.openCategory(it) }
                        }
                    }) {
                        Row(Modifier.fillMaxSize().padding(horizontal = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                            Icon(g.third, null, tint = Color.White, modifier = Modifier.size(24.dp))
                            Spacer(Modifier.width(10.dp))
                            Column(Modifier.weight(1f)) {
                                Text(g.second, color = Color.White, fontSize = 16.sp, fontWeight = FontWeight.Black, maxLines = 1)
                                Text("${faDigits(counts[i])} مطلب", color = Color.White.copy(alpha = 0.75f), fontSize = 11.5.sp)
                            }
                        }
                    }
                }
            } else if (res!!.isEmpty()) {
                item {
                    Box(Modifier.padding(top = 30.dp)) {
                        EmptyState(Icons.Rounded.SearchOff, "نتیجه‌ای پیدا نشد", "عبارت دیگری را امتحان کنید یا جستجو در محتوا را فعال کنید.")
                    }
                }
            } else {
                val byType = res.groupBy { it.entry.kind }
                val groups = GROUPS.filter { byType[it.first] != null }
                item {
                    PillRow {
                        item { ChoicePill("همه نتایج", typeFilter == null, null, res.size) { typeFilter = null } }
                        items(groups, key = { it.first.name }) { g -> ChoicePill(g.second, typeFilter == g.first.name, g.third, byType[g.first]!!.size) { typeFilter = g.first.name } }
                    }
                }
                item { Spacer(Modifier.height(18.dp)) }
                for (g in groups) {
                    if (typeFilter != null && typeFilter != g.first.name) continue
                    val hits = byType[g.first]!!
                    item(key = "grp" + g.first.name) {
                        ResultGroup(g.second, g.third, hits, if (typeFilter == null) 5 else null, q, onOpen = { h ->
                            AppState.addSearch(query); focus.clearFocus(); Nav.open(h.entry)
                        }) { typeFilter = g.first.name }
                    }
                }
            }
            item { Spacer(Modifier.height(BottomSpace)) }
        }
    }
}

@Composable
private fun ResultGroup(title: String, icon: ImageVector, results: List<SearchHit>, limit: Int?, query: String, onOpen: (SearchHit) -> Unit, onMore: () -> Unit) {
    val b = LocalBrand.current
    val shown = if (limit == null) results else results.take(limit)
    Column(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, bottom = 22.dp)) {
        Row(Modifier.padding(start = 6.dp, end = 6.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, null, tint = b.accent, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
            Text(title, color = b.text, fontWeight = FontWeight.Black, fontSize = 16.sp)
            Spacer(Modifier.width(8.dp))
            Text(faDigits(results.size), color = b.textMuted, fontWeight = FontWeight.Bold, fontSize = 13.sp)
        }
        Tile(
            Modifier.fillMaxWidth(), shape = RoundedCornerShape(24.dp), color = b.card,
            border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(b.dark, 0.7f),
        ) {
            Column {
                shown.forEachIndexed { i, r ->
                    if (i > 0) Box(Modifier.padding(start = 70.dp, end = 16.dp).fillMaxWidth().height(1.dp).background(b.hairline))
                    Row(
                        Modifier.fillMaxWidth().clickable { onOpen(r) }.padding(horizontal = 14.dp, vertical = 12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Box(Modifier.size(42.dp).clip(RoundedCornerShape(14.dp)).background(b.primary.copy(alpha = 0.1f)), contentAlignment = Alignment.Center) {
                            Icon(icon, null, tint = b.primary, modifier = Modifier.size(20.dp))
                        }
                        Spacer(Modifier.width(14.dp))
                        Column(Modifier.weight(1f)) {
                            val t = if (r.entry.kind == Kind.QURAN) r.entry.title else r.entry.displayTitle
                            Text(highlight(t, query, b.primary, b.accent), color = b.text, fontSize = 15.sp, fontWeight = FontWeight.Bold, lineHeight = 1.55.em)
                            Text(faDigits(r.subtitle), color = b.textSecondary, fontSize = 12.sp, lineHeight = 1.5.em)
                        }
                        Icon(Icons.Rounded.ChevronRight, null, tint = b.textMuted, modifier = Modifier.size(24.dp))
                    }
                }
                if (limit != null && results.size > limit) {
                    Box(
                        Modifier.fillMaxWidth().height(48.dp).background(b.primary.copy(alpha = 0.06f)).clickable(onClick = onMore),
                        contentAlignment = Alignment.Center,
                    ) { Text("مشاهده همه ${faDigits(results.size)} مورد", color = b.primary, fontWeight = FontWeight.ExtraBold, fontSize = 13.sp) }
                }
            }
        }
    }
}

private fun highlight(text: String, q: String, color: Color, gold: Color) = buildAnnotatedString {
    val i = if (q.isEmpty()) -1 else text.indexOf(q)
    if (i < 0) { append(text); return@buildAnnotatedString }
    append(text.substring(0, i))
    withStyle(SpanStyle(color = color, fontWeight = FontWeight.Black, background = gold.copy(alpha = 0.14f))) { append(text.substring(i, i + q.length)) }
    append(text.substring(i + q.length))
}
