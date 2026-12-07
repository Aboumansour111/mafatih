package ir.mafatih.mafatih_yamani

import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.LocalContentColor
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
import androidx.compose.ui.text.PlatformTextStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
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

}

/** Flutter `Brand` palette (ui_kit.dart) — exact values. */
object BrandC {
    val teal = Color(0xff0b6457)
    val tealBright = Color(0xff13806f)
    val tealDeep = Color(0xff074a40)
    val tealInk = Color(0xff042d27)
    val mint = Color(0xff63c7b6)
    val gold = Color(0xffc9a45c)
    val goldLight = Color(0xffe9d29e)
    val goldDeep = Color(0xff9e7b36)
    val ivory = Color(0xfff7f3ea)
    val ivoryDeep = Color(0xffefe8da)
    val ink = Color(0xff061210)
    val inkSoft = Color(0xff0a1a17)
    val darkCard = Color(0xff0f211d)
    val darkCardHigh = Color(0xff152b26)
}

/** Theme-aware colour helpers — mirror of Flutter `Brand.*(context)`. */
class Brand(val dark: Boolean) {
    /** Brand.background */
    val background = if (dark) BrandC.ink else BrandC.ivory
    /** Brand.card */
    val card = if (dark) BrandC.darkCard else Color.White
    val cardHigh = if (dark) BrandC.darkCardHigh else Color(0xfffdfcf9)
    /** Brand.text */
    val text = if (dark) Color(0xfff2f6f3) else Color(0xff15241f)
    /** Brand.textSoft */
    val textSecondary = if (dark) Color(0xffa9bfb8) else Color(0xff5d6d68)
    /** Brand.textMuted */
    val textMuted = if (dark) Color(0xff718a83) else Color(0xff8d9a96)
    /** Brand.accent (mint / teal) */
    val primary = if (dark) BrandC.mint else BrandC.teal
    /** Brand.goldOf */
    val accent = if (dark) BrandC.goldLight else BrandC.goldDeep
    val gold = accent
    /** Brand.hairline */
    val hairline = if (dark) BrandC.goldLight.copy(alpha = 0.09f) else Color(0xff0b6457).copy(alpha = 0.08f)
    val tint = primary.copy(alpha = if (dark) 0.14f else 0.09f)
    /** Brand.hero */
    val hero = if (dark) listOf(Color(0xff0e4c42), Color(0xff08332d), Color(0xff051f1b))
    else listOf(Color(0xff128070), Color(0xff0b6457), Color(0xff06433a))
    /** Gradient used by selected pills / nav buttons. */
    val selectedGradient = if (dark) listOf(Color(0xff1a8a77), Color(0xff0d5247)) else listOf(BrandC.tealBright, BrandC.tealDeep)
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
            Color(0xff0b6457), Color(0xffe3efe9), Color(0x8c0b6457), Color(0xff1d3a34), Color(0xff0b6457),
            listOf(Color(0xff0f7364), Color(0xff073f38)), Color(0xffffffff),
        )
        val sepia = ReaderPalette(
            false, Color(0xfff8f2e6), Color(0xff2a1f15), Color(0xff665441), Color(0xff978670), Color(0xffa27b27),
            Color(0xff0b6457), Color(0xffeedfc0), Color(0x99a27b27), Color(0xff3f3020), Color(0xff8f6a1c),
            listOf(Color(0xff0d6559), Color(0xff06352f)), Color(0xfffffaf1),
        )
        val night = ReaderPalette(
            true, Color(0xff0b1513), Color(0xffeee4c8), Color(0xffa9b9b3), Color(0xff74877f), Color(0xffd6b14e),
            Color(0xff4db6ac), Color(0xff2a2515), Color(0x99d6b14e), Color(0xffecd9a4), Color(0xffd6b14e),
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

private val FlutterLineHeight = LineHeightStyle(LineHeightStyle.Alignment.Proportional, LineHeightStyle.Trim.None)

/** Flutter Material-2021 default text style (DefaultTextStyle = bodyMedium). */
fun flutterBodyStyle(f: FontFamily) = TextStyle(
    fontFamily = f, fontSize = 14.sp, lineHeight = 1.43.em, letterSpacing = 0.25.sp,
    fontWeight = FontWeight.Normal, lineHeightStyle = FlutterLineHeight,
    platformStyle = PlatformTextStyle(includeFontPadding = false),
)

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
            LocalTextStyle provides flutterBodyStyle(ui),
            LocalContentColor provides brand.text,
            LocalBrand provides brand,
            LocalUiFont provides ui,
            LocalArabicFont provides arabic,
            LocalLayoutDirection provides LayoutDirection.Rtl,
            content = content,
        )
    }
}
