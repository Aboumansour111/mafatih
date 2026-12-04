package ir.mafatih.mafatih_yamani

import android.content.Context
import android.util.JsonReader
import android.util.JsonToken
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import org.json.JSONArray
import java.io.InputStreamReader
import java.util.Calendar
import java.util.concurrent.ConcurrentHashMap

// ───────────────────────── Models ─────────────────────────

enum class Kind { DUA, AMAL, ZIYARAT, QURAN }

class Section(val arabic: String, val translation: String, val repeatLabel: String?) {
    val isInstruction: Boolean get() = arabic.isBlank()
}

class Entry(
    val kind: Kind,
    val id: String,
    val title: String,
    val category: String,
    val subcategory: String,
    val source: String,
    val sections: List<Section>,
    val surahNumber: Int = 0,
    val arabicName: String = "",
    val versesCount: Int = 0,
) {
    val key: String = when (kind) {
        Kind.DUA -> "dua:$id"
        Kind.AMAL -> "amal:$id"
        Kind.ZIYARAT -> "ziyarat:$id"
        Kind.QURAN -> "quran_$surahNumber"
    }

    /** Item.title */
    val displayTitle: String get() = if (kind == Kind.QURAN) "سوره $title" else title

    /** Item.kind */
    val kindLabel: String
        get() = when (kind) {
            Kind.DUA -> if (category == "other") "ملحقات" else "دعا"
            Kind.AMAL -> when (category) {
                "maaref" -> "حدیث و توصیه"
                "other" -> "ملحقات"
                else -> "اعمال"
            }
            Kind.ZIYARAT -> "زیارت"
            Kind.QURAN -> "قرآن"
        }
}

class SubCategory(val id: String, val title: String, val icon: String)
class Category(val id: String, val title: String, val icon: String, val subcategories: List<SubCategory>)

class LibraryData(
    val duas: List<Entry>,
    val amals: List<Entry>,
    val ziyarat: List<Entry>,
    val quran: List<Entry>,
    val categories: List<Category>,
) {
    private val byKey = HashMap<String, Entry>()

    init {
        for (list in listOf(duas, amals, ziyarat, quran)) for (e in list) byKey.putIfAbsent(e.key, e)
    }

    fun find(key: String): Entry? = byKey[key]
    fun surah(n: Int): Entry? = byKey["quran_$n"]
    fun category(id: String): Category? = categories.firstOrNull { it.id == id }
}

// ───────────────────────── Loading ─────────────────────────

object Library {
    val state = MutableStateFlow<LibraryData?>(null)
    val error = MutableStateFlow<String?>(null)
    private var started = false
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    fun load(context: Context) {
        if (started) return
        started = true
        val app = context.applicationContext
        scope.launch {
            try {
                val corrections = async { readCorrections(app) }
                val cats = async { readCategories(app) }
                val duas = async { readDuas(app, corrections.await()) }
                val amals = async { readList(app, "data/amals.json") { parseAmal(it) }.let { sortByPersianTitle(it) } }
                val ziy = async { readList(app, "data/ziyarat.json") { parseZiyarat(it) }.let { sortByPersianTitle(it) } }
                val quran = async { readList(app, "data/quran.json") { parseSurah(it) } }
                state.value = LibraryData(duas.await(), amals.await(), ziy.await(), quran.await(), cats.await())
            } catch (t: Throwable) {
                error.value = t.toString()
            }
        }
    }

    private fun readAny(r: JsonReader): Any? = when (r.peek()) {
        JsonToken.BEGIN_ARRAY -> {
            val l = ArrayList<Any?>()
            r.beginArray()
            while (r.hasNext()) l.add(readAny(r))
            r.endArray()
            l
        }
        JsonToken.BEGIN_OBJECT -> {
            val m = HashMap<String, Any?>()
            r.beginObject()
            while (r.hasNext()) m[r.nextName()] = readAny(r)
            r.endObject()
            m
        }
        JsonToken.STRING, JsonToken.NUMBER -> r.nextString()
        JsonToken.BOOLEAN -> r.nextBoolean()
        JsonToken.NULL -> { r.nextNull(); null }
        else -> { r.skipValue(); null }
    }

    /** Streams a top-level array (or an object with an "items" array) and maps each element. */
    private fun readList(ctx: Context, path: String, map: (Map<String, Any?>) -> Entry): List<Entry> {
        val out = ArrayList<Entry>()
        JsonReader(InputStreamReader(ctx.assets.open(path), Charsets.UTF_8).buffered(1 shl 16)).use { r ->
            fun readArray() {
                r.beginArray()
                while (r.hasNext()) {
                    @Suppress("UNCHECKED_CAST")
                    val m = readAny(r) as? Map<String, Any?>
                    if (m != null) out.add(map(m))
                }
                r.endArray()
            }
            if (r.peek() == JsonToken.BEGIN_ARRAY) readArray() else {
                r.beginObject()
                while (r.hasNext()) {
                    if (r.nextName() == "items" && r.peek() == JsonToken.BEGIN_ARRAY) readArray() else r.skipValue()
                }
                r.endObject()
            }
        }
        return out
    }

    @Suppress("UNCHECKED_CAST")
    private fun readCorrections(ctx: Context): Map<String, Map<String, Any?>> =
        JsonReader(InputStreamReader(ctx.assets.open("data/dua_corrections.json"), Charsets.UTF_8)).use { r ->
            (readAny(r) as? Map<String, Any?>)?.mapNotNull { (k, v) -> (v as? Map<String, Any?>)?.let { k to it } }?.toMap()
                ?: emptyMap()
        }

    private fun readDuas(ctx: Context, corrections: Map<String, Map<String, Any?>>): List<Entry> {
        val list = readList(ctx, "data/duas.json") { m ->
            val c = corrections[m["id"]?.toString()]
            parseDua(if (c != null) m + c else m)
        }
        return sortByPersianTitle(list)
    }

    private fun readCategories(ctx: Context): List<Category> {
        val text = ctx.assets.open("data/categories.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
        val arr = JSONArray(text)
        return (0 until arr.length()).map { i ->
            val o = arr.getJSONObject(i)
            val subs = o.optJSONArray("subcategories")
            Category(
                o.optString("id"), o.optString("title"), o.optString("icon"),
                if (subs == null) emptyList() else (0 until subs.length()).map { j ->
                    val s = subs.getJSONObject(j)
                    SubCategory(s.optString("id"), s.optString("title"), s.optString("icon", "more"))
                },
            )
        }
    }

    // ── field helpers (mirror Dart `json[x] ?? ''`)
    private fun Map<String, Any?>.str(k: String, def: String = ""): String = this[k]?.toString() ?: def
    private fun Map<String, Any?>.int(k: String): Int = this[k]?.toString()?.toDoubleOrNull()?.toInt() ?: 0

    @Suppress("UNCHECKED_CAST")
    private fun Map<String, Any?>.sections(): List<Section>? = (this["sections"] as? List<Any?>)?.mapNotNull { s ->
        (s as? Map<String, Any?>)?.let { Section(it.str("arabic"), it.str("translation"), it["repeatLabel"]?.toString()) }
    }

    private fun parseDua(m: Map<String, Any?>): Entry {
        val sections = m.sections() ?: createSections(m.str("arabic"), m.str("translation"))
        return Entry(
            Kind.DUA, m.str("id"), m.str("title", "دعای بدون عنوان"), m.str("category", "duas"),
            m.str("subcategory"), m.str("source"), sections,
        )
    }

    private fun parseAmal(m: Map<String, Any?>) = Entry(
        Kind.AMAL, m.str("id"), m.str("title"), m.str("category"), m.str("subcategory"), m.str("source"),
        m.sections() ?: emptyList(),
    )

    private fun parseZiyarat(m: Map<String, Any?>) = Entry(
        Kind.ZIYARAT, m.str("id"), m.str("title"), m.str("category"), m.str("subcategory"), "",
        m.sections() ?: emptyList(),
    )

    @Suppress("UNCHECKED_CAST")
    private fun parseSurah(m: Map<String, Any?>): Entry {
        val verses = (m["verses"] as? List<Any?>)?.mapNotNull { v ->
            (v as? Map<String, Any?>)?.let { Section(it.str("arabic"), it.str("translation"), null) }
        } ?: emptyList()
        return Entry(
            Kind.QURAN, "quran_${m.int("number")}", m.str("name"), "quran", "", "", verses,
            surahNumber = m.int("number"), arabicName = m.str("arabicName"), versesCount = m.int("versesCount"),
        )
    }

    // Port of Dua._createSections (legacy single-text entries)
    private fun createSections(arabic: String, translation: String): List<Section> {
        if (arabic.isBlank()) return emptyList()
        val parts = splitText(arabic, 180)
        if (parts.isEmpty()) return emptyList()
        val tr = splitIntoParts(translation, parts.size)
        return parts.mapIndexed { i, a -> Section(a, if (i < tr.size) tr[i] else "", null) }
    }

    private fun splitText(text: String, max: Int): List<String> {
        val result = ArrayList<String>()
        var remaining = text.trim()
        while (remaining.isNotEmpty()) {
            if (remaining.length <= max) { result.add(remaining); break }
            var idx = remaining.lastIndexOf(' ', max)
            if (idx <= 0) idx = max
            result.add(remaining.substring(0, idx).trim())
            remaining = remaining.substring(idx).trim()
        }
        return result
    }

    private fun splitIntoParts(text: String, count: Int): List<String> {
        if (text.isBlank() || count <= 0) return emptyList()
        val remaining = text.trim()
        if (count == 1) return listOf(remaining)
        val result = ArrayList<String>()
        var start = 0
        for (i in 0 until count) {
            if (i == count - 1) { result.add(remaining.substring(start).trim()); break }
            val target = (remaining.length * (i + 1)) / count
            var idx = remaining.indexOf(' ', target)
            if (idx == -1) idx = target
            if (idx < start) idx = start
            result.add(remaining.substring(start, idx).trim())
            start = idx
        }
        return result
    }
}

// ───────────────────────── Persian sort (port of persian_sort.dart) ─────────────────────────

private const val PERSIAN_ALPHABET = "ابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی"
private val CHAR_MAP = mapOf(
    'ي' to "ی", 'ى' to "ی", 'ئ' to "ی", 'ك' to "ک", 'ة' to "ه", 'ۀ' to "ه", 'ؤ' to "و",
    'أ' to "ا", 'إ' to "ا", 'آ' to "ا", 'ٱ' to "ا", 'ء' to "",
    '۰' to "0", '۱' to "1", '۲' to "2", '۳' to "3", '۴' to "4", '۵' to "5", '۶' to "6", '۷' to "7", '۸' to "8", '۹' to "9",
    '٠' to "0", '١' to "1", '٢' to "2", '٣' to "3", '٤' to "4", '٥' to "5", '٦' to "6", '٧' to "7", '٨' to "8", '٩' to "9",
)
private val DIACRITICS = Regex("[\\u0610-\\u061A\\u064B-\\u065F\\u0670\\u06D6-\\u06ED\\u0640]")
private val SEPARATORS = Regex("[\\u200c\\u200d\\u200e\\u200f\\s]+")
private val PUNCTUATION = Regex("[()\\[\\]{}«»\"'\\-–—_.,،؛:;!?؟/\\\\*]")
private val keyCache = ConcurrentHashMap<String, IntArray>()

fun persianNormalize(text: String): String {
    val s = DIACRITICS.replace(text, "")
    val b = StringBuilder(s.length)
    for (ch in s) { val m = CHAR_MAP[ch]; if (m != null) b.append(m) else b.append(ch) }
    var r = PUNCTUATION.replace(b, " ")
    r = SEPARATORS.replace(r, " ").trim().lowercase()
    return r
}

private fun sortKey(text: String): IntArray = keyCache.getOrPut(text) {
    val n = persianNormalize(text)
    val codes = ArrayList<Int>(n.length)
    var i = 0
    while (i < n.length) {
        val cp = n.codePointAt(i)
        i += Character.charCount(cp)
        val idx = if (cp <= 0xFFFF) PERSIAN_ALPHABET.indexOf(cp.toChar()) else -1
        codes.add(
            when {
                cp == ' '.code -> 0x21
                cp in 0x30..0x39 -> cp
                idx >= 0 -> 0x100 + idx
                cp in 0x61..0x7a -> 0x200 + (cp - 0x61)
                else -> 0x1000 + cp
            }
        )
    }
    codes.toIntArray()
}

fun comparePersian(a: String, b: String): Int {
    val ka = sortKey(a)
    val kb = sortKey(b)
    val n = minOf(ka.size, kb.size)
    for (i in 0 until n) if (ka[i] != kb[i]) return ka[i].compareTo(kb[i])
    if (ka.size != kb.size) return ka.size.compareTo(kb.size)
    return a.compareTo(b)
}

fun sortByPersianTitle(items: List<Entry>): List<Entry> = items.sortedWith { x, y -> comparePersian(x.title, y.title) }

// ───────────────────────── Dates ─────────────────────────

private val FA_DIGITS = charArrayOf('۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹')
fun faDigits(v: Any): String = v.toString().map { if (it in '0'..'9') FA_DIGITS[it - '0'] else it }.joinToString("")

/** Dart weekday: 1 = Monday … 7 = Sunday */
fun dartWeekday(c: Calendar): Int = c.get(Calendar.DAY_OF_WEEK).let { if (it == Calendar.SUNDAY) 7 else it - 1 }

class HijriDate(val year: Int, val month: Int, val day: Int) {
    val monthName: String get() = MONTHS[month - 1]

    companion object {
        val MONTHS = listOf(
            "محرم", "صفر", "ربیع‌الاول", "ربیع‌الثانی", "جمادی‌الاول", "جمادی‌الثانی",
            "رجب", "شعبان", "رمضان", "شوال", "ذی‌القعده", "ذی‌الحجه",
        )

        fun from(c: Calendar): HijriDate {
            val gy = c.get(Calendar.YEAR); val gm = c.get(Calendar.MONTH) + 1; val gd = c.get(Calendar.DAY_OF_MONTH)
            val a = (14 - gm) / 12
            val y = gy + 4800 - a
            val m = gm + 12 * a - 3
            val jd = gd + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045 - 1
            var l = jd - 1948440 + 10632
            val n = (l - 1) / 10631
            l = l - 10631 * n + 354
            val j = ((10985 - l) / 5316) * ((50 * l) / 17719) + (l / 5670) * ((43 * l) / 15238)
            l = l - ((30 - j) / 15) * ((17719 * j) / 50) - (j / 16) * ((15238 * j) / 43) + 29
            val hm = (24 * l) / 709
            val hd = l - (709 * hm) / 24
            val hy = 30 * n + j - 30
            return HijriDate(hy, hm, hd)
        }
    }
}

fun persianDateLabel(c: Calendar): String {
    val gdm = intArrayOf(0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334)
    val gy = c.get(Calendar.YEAR); val gm = c.get(Calendar.MONTH) + 1; val gd = c.get(Calendar.DAY_OF_MONTH)
    val gy2 = if (gm > 2) gy + 1 else gy
    var days = 355666 + 365 * gy + ((gy2 + 3) / 4) - ((gy2 + 99) / 100) + ((gy2 + 399) / 400) + gd + gdm[gm - 1]
    var jy = -1595 + 33 * (days / 12053)
    days %= 12053
    jy += 4 * (days / 1461)
    days %= 1461
    if (days > 365) { jy += (days - 1) / 365; days = (days - 1) % 365 }
    val jm: Int; val jd: Int
    if (days < 186) { jm = 1 + days / 31; jd = 1 + days % 31 } else { jm = 7 + (days - 186) / 30; jd = 1 + (days - 186) % 30 }
    val months = listOf("فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور", "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند")
    val weekdays = listOf("دوشنبه", "سه‌شنبه", "چهارشنبه", "پنج‌شنبه", "جمعه", "شنبه", "یکشنبه")
    return "${weekdays[dartWeekday(c) - 1]} ${faDigits(jd)} ${months[jm - 1]} ${faDigits(jy)}"
}

object TodayPick {
    fun dua(c: Calendar): Pair<String, String> {
        val evening = c.get(Calendar.HOUR_OF_DAY) >= 17
        val w = dartWeekday(c)
        if (evening && w == 4) return "dua:dua_kumayl" to "ویژه شب جمعه"
        if (evening && w == 2) return "dua:dua_tawassul" to "ویژه شب چهارشنبه"
        return when (w) {
            5 -> "dua:dua_nudba" to "ویژه روز جمعه"
            6 -> "dua:dua_shanbe" to "دعای امروز"
            7 -> "dua:dua_yekshanbe" to "دعای امروز"
            1 -> "dua:dua_doshanbe" to "دعای امروز"
            2 -> "dua:dua_seshanbe" to "دعای امروز"
            3 -> "dua:dua_chaharshanbe" to "دعای امروز"
            else -> "dua:dua_panjshanbe" to "دعای امروز"
        }
    }

    fun ziyarat(c: Calendar): String = when (dartWeekday(c)) {
        6 -> "ziyarat:ziyarat_rasul_shanbe"
        7 -> "ziyarat:ziyarat_amir_yekshanbe"
        1 -> "ziyarat:ziyarat_hasan_hussein_doshanbe"
        2 -> "ziyarat:ziyarat_sajjad_baqir_sadiq_seshanbe"
        3 -> "ziyarat:ziyarat_kazem_reza_jawad_hadi"
        4 -> "ziyarat:ziyarat_askari_panjshanbe"
        else -> "ziyarat:ziyarat_mahdi_jome"
    }

    fun monthAmal(h: HijriDate): String {
        val ids = listOf(
            "amal_muharram", "amal_safar", "amal_rabi1", "amal_215", "amal_jamadi1", "amal_jamadi2",
            "amal_rajab_mushtarak", "amal_shaban_mushtarak", "amal_ramadan_mushtarak", "amal_shawal",
            "amal_dhu_qada", "amal_dhu_hijja_mushtarak",
        )
        return "amal:${ids[(h.month - 1).coerceIn(0, 11)]}"
    }
}
