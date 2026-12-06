package ir.mafatih.mafatih_yamani

import android.content.Context
import android.content.SharedPreferences
import android.util.Base64
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONArray
import java.io.ByteArrayInputStream
import java.io.ObjectInputStream

/**
 * SharedPreferences compatible with Flutter's shared_preferences plugin
 * (file "FlutterSharedPreferences", keys prefixed "flutter."), so favorites,
 * reading history and settings survive the upgrade from the Flutter build.
 */
object Prefs {
    private const val LIST_PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIGxpc3Qu"
    private const val DOUBLE_PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBEb3VibGUu"
    private lateinit var sp: SharedPreferences

    fun init(ctx: Context) {
        sp = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
    }

    private fun k(key: String) = "flutter.$key"
    private fun raw(key: String): Any? = try { sp.all[k(key)] } catch (_: Throwable) { null }

    fun getBool(key: String, def: Boolean): Boolean = raw(key) as? Boolean ?: def
    fun setBool(key: String, v: Boolean) = sp.edit().putBoolean(k(key), v).apply()

    fun getInt(key: String, def: Int): Int = (raw(key) as? Number)?.toInt() ?: def
    fun setInt(key: String, v: Int) = sp.edit().putLong(k(key), v.toLong()).apply()

    fun getString(key: String): String? = (raw(key) as? String)?.takeIf { !it.startsWith(LIST_PREFIX) && !it.startsWith(DOUBLE_PREFIX) }
    fun setString(key: String, v: String) = sp.edit().putString(k(key), v).apply()

    fun getDouble(key: String, def: Double): Double {
        val r = raw(key)
        if (r is String && r.startsWith(DOUBLE_PREFIX)) return r.substring(DOUBLE_PREFIX.length).toDoubleOrNull() ?: def
        if (r is Number) return r.toDouble()
        return def
    }

    fun setDouble(key: String, v: Double) = sp.edit().putString(k(key), DOUBLE_PREFIX + v.toString()).apply()

    fun getStringList(key: String): MutableList<String> {
        val r = raw(key)
        try {
            if (r is String && r.startsWith("$LIST_PREFIX!")) {
                val arr = JSONArray(r.substring(LIST_PREFIX.length + 1))
                return MutableList(arr.length()) { arr.getString(it) }
            }
            if (r is String && r.startsWith(LIST_PREFIX)) {
                val bytes = Base64.decode(r.substring(LIST_PREFIX.length), Base64.DEFAULT)
                ObjectInputStream(ByteArrayInputStream(bytes)).use { o ->
                    val l = o.readObject() as? List<*>
                    return l?.mapNotNull { it as? String }?.toMutableList() ?: mutableListOf()
                }
            }
            if (r is Set<*>) return r.mapNotNull { it as? String }.toMutableList()
        } catch (_: Throwable) {
        }
        return mutableListOf()
    }

    fun setStringList(key: String, v: List<String>) =
        sp.edit().putString(k(key), "$LIST_PREFIX!" + JSONArray(v).toString()).apply()

    fun remove(key: String) = sp.edit().remove(k(key)).apply()
}

enum class ReaderTheme(val key: String) { AUTO("auto"), LIGHT("light"), SEPIA("sepia"), NIGHT("night") }

object AppState {
    var dark by mutableStateOf(false)
    var uiFont by mutableStateOf(Fonts.DEFAULT_UI)
    var arabicFont by mutableStateOf(Fonts.DEFAULT_ARABIC)
    val favorites = mutableStateListOf<String>()
    val recents = mutableStateListOf<String>()
    val recentSearches = mutableStateListOf<String>()
    var dhikrCount by mutableIntStateOf(0)
    var dhikrTarget by mutableIntStateOf(100)
    var dhikrText by mutableStateOf<String?>(null)

    var readerTheme by mutableStateOf(ReaderTheme.AUTO)
    var showTranslation by mutableStateOf(true)
    var lineHeight by mutableFloatStateOf(2.2f)

    const val MIN_FONT = 18f
    const val MAX_FONT = 30f
    const val DEFAULT_FONT = 22f
    val LINE_HEIGHTS = listOf(1.9f, 2.2f, 2.5f)

    fun load() {
        dark = Prefs.getBool("dark_mode", false)
        uiFont = Prefs.getString("app_font")?.takeIf { f -> Fonts.uiOptions.any { it.family == f } } ?: Fonts.DEFAULT_UI
        arabicFont = Prefs.getString("arabic_font")?.takeIf { f -> Fonts.arabicOptions.any { it.family == f } } ?: Fonts.DEFAULT_ARABIC
        favorites.clear(); favorites.addAll(Prefs.getStringList("favorite_ids"))
        recents.clear(); recents.addAll(Prefs.getStringList("recent_reads"))
        recentSearches.clear(); recentSearches.addAll(Prefs.getStringList("recent_searches"))
        dhikrCount = Prefs.getInt("dhikr_count", 0)
        dhikrTarget = Prefs.getInt("dhikr_target", 100)
        dhikrText = Prefs.getString("dhikr_text")
        readerTheme = ReaderTheme.entries.firstOrNull { it.key == Prefs.getString("reader_theme") } ?: ReaderTheme.AUTO
        showTranslation = Prefs.getBool("reader_show_translation", true)
        val lh = Prefs.getDouble("reader_line_height", 2.2).toFloat()
        lineHeight = LINE_HEIGHTS.firstOrNull { kotlin.math.abs(it - lh) < 0.01f } ?: 2.2f
    }

    fun toggleDark() { dark = !dark; Prefs.setBool("dark_mode", dark) }
    fun setUi(f: String) { uiFont = f; Prefs.setString("app_font", f) }
    fun setArabic(f: String) { arabicFont = f; Prefs.setString("arabic_font", f) }

    fun isFav(key: String) = favorites.contains(key)
    fun toggleFav(key: String): Boolean {
        val now = if (favorites.remove(key)) false else { favorites.add(key); true }
        Prefs.setStringList("favorite_ids", favorites.toList())
        return now
    }

    fun addRecent(key: String) {
        if (key.isEmpty()) return
        recents.remove(key); recents.add(0, key)
        while (recents.size > 12) recents.removeAt(recents.lastIndex)
        Prefs.setStringList("recent_reads", recents.toList())
    }

    fun addSearch(q0: String) {
        val q = q0.trim()
        if (q.length < 2) return
        recentSearches.remove(q); recentSearches.add(0, q)
        while (recentSearches.size > 8) recentSearches.removeAt(recentSearches.lastIndex)
        Prefs.setStringList("recent_searches", recentSearches.toList())
    }

    fun clearSearches() { recentSearches.clear(); Prefs.remove("recent_searches") }

    fun saveDhikr() {
        Prefs.setInt("dhikr_count", dhikrCount)
        Prefs.setInt("dhikr_target", dhikrTarget)
        dhikrText?.let { Prefs.setString("dhikr_text", it) }
    }

    private fun fontKey(kind: Kind) = when (kind) {
        Kind.DUA -> "dua_font_size"; Kind.QURAN -> "quran_font_size"
        Kind.ZIYARAT -> "ziyarat_font_size"; Kind.AMAL -> "amal_font_size"
    }

    fun fontSize(kind: Kind): Float = Prefs.getDouble(fontKey(kind), DEFAULT_FONT.toDouble()).toFloat().coerceIn(MIN_FONT, MAX_FONT)
    fun setFontSize(kind: Kind, v: Float) = Prefs.setDouble(fontKey(kind), v.toString().toDouble())
    fun applyReaderTheme(t: ReaderTheme) { readerTheme = t; Prefs.setString("reader_theme", t.key) }
    fun setTranslation(v: Boolean) { showTranslation = v; Prefs.setBool("reader_show_translation", v) }
    fun setLine(v: Float) { lineHeight = v; Prefs.setDouble("reader_line_height", v.toString().toDouble()) }
}
