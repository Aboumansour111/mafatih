package ir.mafatih.mafatih_yamani

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection

object AppColors {
    val teal = Color(0xff00695c)
    val tealDeep = Color(0xff004d43)
    val tealDarkest = Color(0xff003f38)
    val tealLight = Color(0xff4db6ac)
    val tealMid = Color(0xff26a69a)
    val cream = Color(0xfffaf6ef)
    val creamDeep = Color(0xfff3ecdf)
    val gold = Color(0xffc9a45c)
    val goldSoft = Color(0xffe3cc97)
    val goldDark = Color(0xffa8843f)
    val darkBackground = Color(0xff0a1614)
    val darkSurface = Color(0xff12211e)
    val darkSurfaceHigh = Color(0xff1a2e29)
    val darkSurfaceLow = Color(0xff0e1c19)
    val darkTextPrimary = Color(0xfff1f7f4)
    val darkTextSecondary = Color(0xffc5d8d2)
    val darkTextMuted = Color(0xff8aa39c)
    val ink = Color(0xff12332e)

    fun heroGradient(primary: Color, dark: Boolean): List<Color> = listOf(
        if (dark) lerp(primary, Color(0xff061814), 0.42f) else lerp(primary, Color.White, 0.06f),
        lerp(primary, if (dark) Color(0xff061814) else tealDarkest, if (dark) 0.78f else 0.58f),
    )

    val goldGradient = listOf(Color(0xffcfa955), Color(0xff9c7631))
    val roseGradient = listOf(Color(0xffc56b7c), Color(0xff8e3b52))
}

/** Brand: theme-aware colour helpers (mirror of Flutter Brand/ui_kit). */
class Brand(val dark: Boolean) {
    val background = if (dark) AppColors.darkBackground else AppColors.cream
    val card = if (dark) AppColors.darkSurface else Color.White
    val cardHigh = if (dark) AppColors.darkSurfaceHigh else Color(0xfff7f4ee)
    val text = if (dark) AppColors.darkTextPrimary else Color(0xff1b2a27)
    val textSecondary = if (dark) AppColors.darkTextSecondary else Color(0xff5b6b67)
    val textMuted = if (dark) AppColors.darkTextMuted else Color(0xff8a9894)
    val primary = if (dark) AppColors.tealLight else AppColors.teal
    val accent = if (dark) AppColors.goldSoft else AppColors.goldDark
    val gold = if (dark) AppColors.goldSoft else AppColors.gold
    val hairline = if (dark) Color.White.copy(alpha = 0.06f) else AppColors.teal.copy(alpha = 0.08f)
    val tint = if (dark) AppColors.tealLight.copy(alpha = 0.12f) else AppColors.teal.copy(alpha = 0.08f)
    val hero = AppColors.heroGradient(AppColors.teal, dark)
}

val LocalBrand = staticCompositionLocalOf { Brand(false) }
val LocalUiFont = staticCompositionLocalOf<FontFamily> { FontFamily.Default }
val LocalArabicFont = staticCompositionLocalOf<FontFamily> { FontFamily.Default }

class FontOption(val name: String, val family: String, val description: String)

object Fonts {
    const val DEFAULT_UI = "Vazirmatn"
    const val DEFAULT_ARABIC = "NotoNaskhArabic"
    const val SAME_AS_UI = "ui"

    val uiOptions = listOf(
        FontOption("وزیرمتن", "Vazirmatn", "مدرن و خوانا"),
        FontOption("شبنم", "Shabnam", "نرم و دوستانه"),
        FontOption("ساحل", "Sahel", "ساده و متعادل"),
        FontOption("صمیم", "Samim", "صمیمی و خوش‌خوان"),
        FontOption("استعداد", "Estedad", "مدرن و رسمی"),
        FontOption("نوتو کوفی", "NotoKufiArabic", "هندسی و امروزی"),
    )
    val arabicOptions = listOf(
        FontOption("نوتو نسخ", "NotoNaskhArabic", "نسخ روان و خوانا"),
        FontOption("امیری", "Amiri", "نسخ کلاسیک و سنتی"),
        FontOption("شهرزاد", "ScheherazadeNew", "درشت با اعراب واضح"),
        FontOption("همانند فونت برنامه", SAME_AS_UI, "استفاده از فونت انتخاب‌شده برنامه"),
    )

    val vazirmatn = FontFamily(
        Font(R.font.vazirmatn_light, FontWeight.Light),
        Font(R.font.vazirmatn_regular, FontWeight.Normal),
        Font(R.font.vazirmatn_medium, FontWeight.Medium),
        Font(R.font.vazirmatn_semibold, FontWeight.SemiBold),
        Font(R.font.vazirmatn_bold, FontWeight.Bold),
        Font(R.font.vazirmatn_extrabold, FontWeight.ExtraBold),
    )
    private val shabnam = FontFamily(
        Font(R.font.shabnam_regular, FontWeight.Normal),
        Font(R.font.shabnam_medium, FontWeight.Medium),
        Font(R.font.shabnam_bold, FontWeight.Bold),
    )
    private val sahel = FontFamily(
        Font(R.font.sahel_regular, FontWeight.Normal),
        Font(R.font.sahel_semibold, FontWeight.SemiBold),
        Font(R.font.sahel_bold, FontWeight.Bold),
    )
    private val samim = FontFamily(
        Font(R.font.samim_regular, FontWeight.Normal),
        Font(R.font.samim_medium, FontWeight.Medium),
        Font(R.font.samim_bold, FontWeight.Bold),
    )
    private val estedad = FontFamily(
        Font(R.font.estedad_regular, FontWeight.Normal),
        Font(R.font.estedad_medium, FontWeight.Medium),
        Font(R.font.estedad_bold, FontWeight.Bold),
    )
    private val notoKufi = FontFamily(
        Font(R.font.notokufiarabic_regular, FontWeight.Normal),
        Font(R.font.notokufiarabic_medium, FontWeight.Medium),
        Font(R.font.notokufiarabic_bold, FontWeight.Bold),
    )
    private val notoNaskh = FontFamily(
        Font(R.font.notonaskharabic_regular, FontWeight.Normal),
        Font(R.font.notonaskharabic_medium, FontWeight.Medium),
        Font(R.font.notonaskharabic_bold, FontWeight.Bold),
    )
    private val amiri = FontFamily(
        Font(R.font.amiri_regular, FontWeight.Normal),
        Font(R.font.amiri_bold, FontWeight.Bold),
    )
    private val scheherazade = FontFamily(
        Font(R.font.scheherazadenew_regular, FontWeight.Normal),
        Font(R.font.scheherazadenew_bold, FontWeight.Bold),
    )
    val display = FontFamily(Font(R.font.lalezar_regular, FontWeight.Normal))

    fun family(name: String): FontFamily = when (name) {
        "Shabnam" -> shabnam
        "Sahel" -> sahel
        "Samim" -> samim
        "Estedad" -> estedad
        "NotoKufiArabic" -> notoKufi
        "NotoNaskhArabic" -> notoNaskh
        "Amiri" -> amiri
        "ScheherazadeNew" -> scheherazade
        "Lalezar" -> display
        else -> vazirmatn
    }

    fun arabicFamily(choice: String, ui: String): FontFamily = family(if (choice == SAME_AS_UI) ui else choice)
}

/** Reader palettes (port of reader_palette.dart). */
class ReaderPalette(
    val isDark: Boolean,
    val background: Color,
    val ink: Color,
    val translation: Color,
    val muted: Color,
    val gold: Color,
    val primary: Color,
    val noteBackground: Color,
    val noteBorder: Color,
    val noteText: Color,
    val noteIcon: Color,
    val headerGradient: List<Color>,
    val sheet: Color,
) {
    val continuous get() = !isDark
    val headerGold get() = if (isDark) gold else Color(0xffdcbc6a)

    companion object {
        val light = ReaderPalette(
            false, Color(0xfffcfbf8), Color(0xff15211e), Color(0xff4d5b57), Color(0xff88928e), Color(0xffa8842f),
            Color(0xff0b6457), Color(0xffecf3f0), Color(0x2e0b6457), Color(0xff2a4540), Color(0xff0b6457),
            listOf(Color(0xff0f7364), Color(0xff073f38)), Color(0xffffffff),
        )
        val sepia = ReaderPalette(
            false, Color(0xfff8f2e6), Color(0xff2a1f15), Color(0xff665441), Color(0xff978670), Color(0xffa27b27),
            Color(0xff0b6457), Color(0xffefe4cd), Color(0x40a27b27), Color(0xff4a3c2b), Color(0xff8f6a1c),
            listOf(Color(0xff0d6559), Color(0xff06352f)), Color(0xfffffaf1),
        )
        val night = ReaderPalette(
            true, Color(0xff0b1513), Color(0xffeee4c8), Color(0xffa9b9b3), Color(0xff74877f), Color(0xffd6b14e),
            Color(0xff4db6ac), Color(0xff13231f), Color(0x33d6b14e), Color(0xffc9d6d1), Color(0xffd6b14e),
            listOf(Color(0xff10302a), Color(0xff07110f)), Color(0xff12211e),
        )

        fun resolve(mode: ReaderTheme, appDark: Boolean) = when (mode) {
            ReaderTheme.LIGHT -> light
            ReaderTheme.SEPIA -> sepia
            ReaderTheme.NIGHT -> night
            ReaderTheme.AUTO -> if (appDark) night else sepia
        }
    }
}

private fun Typography.withFont(f: FontFamily) = Typography(
    displayLarge = displayLarge.copy(fontFamily = f), displayMedium = displayMedium.copy(fontFamily = f),
    displaySmall = displaySmall.copy(fontFamily = f), headlineLarge = headlineLarge.copy(fontFamily = f),
    headlineMedium = headlineMedium.copy(fontFamily = f), headlineSmall = headlineSmall.copy(fontFamily = f),
    titleLarge = titleLarge.copy(fontFamily = f), titleMedium = titleMedium.copy(fontFamily = f),
    titleSmall = titleSmall.copy(fontFamily = f), bodyLarge = bodyLarge.copy(fontFamily = f),
    bodyMedium = bodyMedium.copy(fontFamily = f), bodySmall = bodySmall.copy(fontFamily = f),
    labelLarge = labelLarge.copy(fontFamily = f), labelMedium = labelMedium.copy(fontFamily = f),
    labelSmall = labelSmall.copy(fontFamily = f),
)

@Composable
fun MafatihTheme(content: @Composable () -> Unit) {
    val dark = AppState.dark
    val brand = Brand(dark)
    val ui = Fonts.family(AppState.uiFont)
    val arabic = Fonts.arabicFamily(AppState.arabicFont, AppState.uiFont)
    val scheme = if (dark) darkColorScheme(
        primary = AppColors.tealLight, onPrimary = Color(0xff00201c),
        primaryContainer = Color(0xff0f3d36), onPrimaryContainer = Color(0xffb2dfd8),
        secondary = AppColors.goldSoft, tertiary = AppColors.goldSoft, onTertiary = Color(0xff2b220c),
        background = AppColors.darkBackground, surface = AppColors.darkSurface,
        surfaceContainer = Color(0xff152723), surfaceContainerHigh = Color(0xff182b27),
        surfaceContainerLow = AppColors.darkSurfaceLow, surfaceContainerLowest = Color(0xff08120f),
        onSurface = AppColors.darkTextPrimary, onSurfaceVariant = AppColors.darkTextSecondary,
        outline = Color(0xff557069), outlineVariant = Color(0xff2a403b), error = Color(0xffff7676),
    ) else lightColorScheme(
        primary = AppColors.teal, onPrimary = Color.White,
        primaryContainer = Color(0xffb2dfd8), onPrimaryContainer = Color(0xff00201c),
        secondary = AppColors.goldDark, tertiary = AppColors.goldDark,
        tertiaryContainer = Color(0xfff6ecd6), onTertiaryContainer = Color(0xff4a3a14),
        background = AppColors.cream, surface = Color.White,
        surfaceContainerLow = Color(0xfffdfbf7), surfaceContainer = Color(0xfff7f4ee),
        surfaceContainerHigh = Color(0xfff2efe8), surfaceContainerHighest = Color(0xffece9e1),
        onSurface = Color(0xff1b2a27), onSurfaceVariant = Color(0xff5b6b67),
    )
    MaterialTheme(colorScheme = scheme, typography = Typography().withFont(ui)) {
        CompositionLocalProvider(
            LocalBrand provides brand,
            LocalUiFont provides ui,
            LocalArabicFont provides arabic,
            LocalLayoutDirection provides LayoutDirection.Rtl,
            content = content,
        )
    }
}
