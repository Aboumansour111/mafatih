package ir.mafatih.mafatih_yamani

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

// ───────────────────────── Ornaments ─────────────────────────

fun DrawScope.drawStar(center: Offset, r: Float, color: Color, filled: Boolean) {
    for (k in 0..1) {
        val p = Path()
        for (i in 0..3) {
            val a = (PI / 2) * i + (PI / 4) * k - PI / 4
            val x = center.x + cos(a).toFloat() * r
            val y = center.y + sin(a).toFloat() * r
            if (i == 0) p.moveTo(x, y) else p.lineTo(x, y)
        }
        p.close()
        drawPath(p, color, style = if (filled) Fill else Stroke(width = max(0.8f, r * 0.09f)))
    }
}

@Composable
fun EightPointStar(size: Dp, color: Color, filled: Boolean = true) {
    Canvas(Modifier.size(size)) { drawStar(center, min(this.size.width, this.size.height) / 2, color, filled) }
}

@Composable
fun GoldHairline(color: Color, width: Dp = 140.dp) {
    Row(Modifier.width(width), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f).height(0.8.dp).background(Brush.horizontalGradient(listOf(color.copy(alpha = 0f), color.copy(alpha = 0.7f)))))
        Box(Modifier.padding(horizontal = 7.dp).size(5.dp).rotate(45f).background(color))
        Box(Modifier.weight(1f).height(0.8.dp).background(Brush.horizontalGradient(listOf(color.copy(alpha = 0.7f), color.copy(alpha = 0f)))))
    }
}

@Composable
fun SectionSeparator(color: Color) {
    Row(Modifier.fillMaxWidth().padding(vertical = 22.dp), horizontalArrangement = Arrangement.Center, verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(3.5.dp).clip(CircleShape).background(color.copy(alpha = 0.55f)))
        Spacer(Modifier.width(10.dp))
        EightPointStar(13.dp, color)
        Spacer(Modifier.width(10.dp))
        Box(Modifier.size(3.5.dp).clip(CircleShape).background(color.copy(alpha = 0.55f)))
    }
}

/** Faint lattice of eight-point stars used behind gradient heroes (islamic_pattern). */
@Composable
fun PatternOverlay(modifier: Modifier = Modifier, color: Color = Color.White.copy(alpha = 0.07f), cell: Dp = 46.dp) {
    Canvas(modifier) {
        val c = cell.toPx()
        var y = 0f
        var row = 0
        while (y < size.height + c) {
            var x = if (row % 2 == 0) 0f else c / 2
            while (x < size.width + c) {
                drawStar(Offset(x, y), c * 0.28f, color, false)
                x += c
            }
            y += c * 0.75f
            row++
        }
    }
}

@Composable
fun NumberBadge(number: Int, color: Color, size: Dp = 30.dp, font: FontFamily = LocalUiFont.current) {
    Box(Modifier.size(size), contentAlignment = Alignment.Center) {
        EightPointStar(size - 2.dp, color.copy(alpha = 0.65f), filled = false)
        Text(faDigits(number), fontFamily = font, fontSize = 10.5.sp, fontWeight = FontWeight.SemiBold, color = color)
    }
}

// ───────────────────────── Building blocks ─────────────────────────

@Composable
fun BlockHeader(title: String, caption: String? = null, action: String? = null, onAction: (() -> Unit)? = null) {
    val b = LocalBrand.current
    Row(Modifier.fillMaxWidth().padding(start = 20.dp, end = 20.dp, top = 4.dp, bottom = 12.dp), verticalAlignment = Alignment.Bottom) {
        Column(Modifier.weight(1f)) {
            if (caption != null) Text(caption, color = b.accent, fontSize = 12.sp, fontWeight = FontWeight.Bold)
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(title, color = b.text, fontSize = 19.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.width(8.dp))
                EightPointStar(9.dp, b.gold)
            }
        }
        if (action != null && onAction != null) {
            Row(
                Modifier.clip(RoundedCornerShape(16.dp)).background(b.tint).clickable(onClick = onAction).padding(horizontal = 12.dp, vertical = 6.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(action, color = b.primary, fontSize = 12.5.sp, fontWeight = FontWeight.Bold)
                Icon(Icons.Rounded.ChevronLeft, null, tint = b.primary, modifier = Modifier.size(16.dp))
            }
        }
    }
}

@Composable
fun SoftCard(
    modifier: Modifier = Modifier,
    radius: Dp = 22.dp,
    highlighted: Boolean = false,
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    val b = LocalBrand.current
    val shape = RoundedCornerShape(radius)
    Column(
        modifier
            .clip(shape)
            .background(b.card)
            .border(if (highlighted) 1.4.dp else 1.dp, if (highlighted) b.primary.copy(alpha = 0.45f) else b.hairline, shape)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier),
        content = content,
    )
}

@Composable
fun Pill(text: String, selected: Boolean, icon: ImageVector? = null, count: Int? = null, onClick: () -> Unit) {
    val b = LocalBrand.current
    val shape = RoundedCornerShape(20.dp)
    Row(
        Modifier
            .clip(shape)
            .background(if (selected) b.primary else b.card)
            .border(1.dp, if (selected) b.primary else b.hairline, shape)
            .clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        val fg = if (selected) (if (b.dark) Color(0xff00201c) else Color.White) else b.textSecondary
        if (icon != null) { Icon(icon, null, tint = fg, modifier = Modifier.size(16.dp)); Spacer(Modifier.width(6.dp)) }
        Text(text, color = fg, fontSize = 13.sp, fontWeight = FontWeight.Bold, maxLines = 1)
        if (count != null) {
            Spacer(Modifier.width(6.dp))
            Text(faDigits(count), color = fg.copy(alpha = 0.75f), fontSize = 11.5.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
fun HeroChip(text: String, icon: ImageVector?, tint: Color = Color.White) {
    Row(
        Modifier.clip(RoundedCornerShape(14.dp)).background(Color.White.copy(alpha = 0.13f))
            .border(1.dp, Color.White.copy(alpha = 0.16f), RoundedCornerShape(14.dp))
            .padding(horizontal = 10.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) { Icon(icon, null, tint = tint, modifier = Modifier.size(14.dp)); Spacer(Modifier.width(5.dp)) }
        Text(text, color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
    }
}

@Composable
fun RoundIconButton(icon: ImageVector, onClick: () -> Unit, tint: Color = Color.White, bg: Color = Color.White.copy(alpha = 0.14f), size: Dp = 42.dp) {
    Box(
        Modifier.size(size).clip(CircleShape).background(bg).clickable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) { Icon(icon, null, tint = tint, modifier = Modifier.size(size * 0.52f)) }
}

/** Gradient page header used by category / quran / favorites / search / dhikr / settings / about. */
@Composable
fun PageHero(
    title: String,
    eyebrow: String? = null,
    glyph: String? = null,
    onBack: (() -> Unit)? = null,
    colors: List<Color> = LocalBrand.current.hero,
    actions: @Composable RowScope.() -> Unit = {},
    chips: (@Composable RowScope.() -> Unit)? = null,
) {
    Box(
        Modifier.fillMaxWidth()
            .clip(RoundedCornerShape(bottomStart = 32.dp, bottomEnd = 32.dp))
            .background(Brush.linearGradient(colors))
    ) {
        PatternOverlay(Modifier.matchParentSize())
        if (glyph != null) {
            Text(
                glyph, fontFamily = LocalArabicFont.current, fontSize = 64.sp, color = Color.White.copy(alpha = 0.09f),
                fontWeight = FontWeight.Bold, maxLines = 1,
                modifier = Modifier.align(Alignment.BottomEnd).padding(end = 12.dp, bottom = 4.dp),
            )
        }
        Column(Modifier.statusBarsPadding().padding(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 22.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (onBack != null) RoundIconButton(Icons.AutoMirrored.Rounded.ArrowBack, onBack, size = 40.dp)
                Spacer(Modifier.weight(1f))
                actions()
            }
            Spacer(Modifier.height(if (onBack != null) 14.dp else 8.dp))
            if (eyebrow != null) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    EightPointStar(8.dp, AppColors.goldSoft)
                    Spacer(Modifier.width(6.dp))
                    Text(eyebrow, color = AppColors.goldSoft, fontSize = 12.5.sp, fontWeight = FontWeight.Bold)
                }
                Spacer(Modifier.height(4.dp))
            }
            Text(title, color = Color.White, fontSize = 26.sp, fontWeight = FontWeight.ExtraBold, maxLines = 2, overflow = TextOverflow.Ellipsis)
            if (chips != null) {
                Spacer(Modifier.height(12.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), content = chips)
            }
        }
    }
}

@Composable
fun EmptyState(icon: ImageVector, title: String, message: String? = null, isError: Boolean = false, action: (@Composable () -> Unit)? = null) {
    val b = LocalBrand.current
    Column(Modifier.fillMaxWidth().padding(horizontal = 32.dp, vertical = 48.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(76.dp).clip(CircleShape).background(if (isError) Color(0x22ff5252) else b.tint), contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = if (isError) Color(0xffe05555) else b.primary, modifier = Modifier.size(36.dp))
        }
        Spacer(Modifier.height(16.dp))
        Text(title, color = b.text, fontSize = 16.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center)
        if (message != null) {
            Spacer(Modifier.height(6.dp))
            Text(message, color = b.textMuted, fontSize = 13.sp, textAlign = TextAlign.Center, lineHeight = 22.sp)
        }
        if (action != null) { Spacer(Modifier.height(18.dp)); action() }
    }
}

@Composable
fun SoftLoader(modifier: Modifier = Modifier) {
    Box(modifier.fillMaxWidth().padding(vertical = 80.dp), contentAlignment = Alignment.Center) {
        CircularProgressIndicator(color = LocalBrand.current.primary, strokeWidth = 2.5.dp, modifier = Modifier.size(34.dp))
    }
}

@Composable
fun IconBox(icon: ImageVector, size: Dp = 44.dp, tint: Color = LocalBrand.current.primary, bg: Color = LocalBrand.current.tint, radius: Dp = 14.dp) {
    Box(Modifier.size(size).clip(RoundedCornerShape(radius)).background(bg), contentAlignment = Alignment.Center) {
        Icon(icon, null, tint = tint, modifier = Modifier.size(size * 0.5f))
    }
}

fun entryIcon(e: Entry): ImageVector = when (e.kind) {
    Kind.DUA -> Icons.Rounded.AutoStories
    Kind.AMAL -> if (e.category == "maaref") Icons.Rounded.Lightbulb else Icons.Rounded.CalendarMonth
    Kind.ZIYARAT -> Icons.Rounded.Mosque
    Kind.QURAN -> Icons.AutoMirrored.Rounded.MenuBook
}

fun categoryIcon(name: String): ImageVector = when (name) {
    "auto_stories", "dua" -> Icons.Rounded.AutoStories
    "today" -> Icons.Rounded.Today
    "event" -> Icons.Rounded.Event
    "volunteer_activism" -> Icons.Rounded.VolunteerActivism
    "view_week" -> Icons.Rounded.ViewWeek
    "calendar_month", "calendar" -> Icons.Rounded.CalendarMonth
    "mosque" -> Icons.Rounded.Mosque
    "person" -> Icons.Rounded.Person
    "groups" -> Icons.Rounded.Groups
    "maaref" -> Icons.Rounded.Lightbulb
    "quran" -> Icons.AutoMirrored.Rounded.MenuBook
    "favorite" -> Icons.Rounded.Favorite
    else -> Icons.Rounded.MoreHoriz
}

fun subIcon(sub: String): ImageVector = when (sub) {
    "تعقیبات نماز", "نمازها", "نمازهای مستحب", "نماز شب" -> Icons.Rounded.Mosque
    "اذکار و محافظت", "حرز و حفاظت", "عوذه و حفاظت", "حفظ" -> Icons.Rounded.Shield
    "سجده شکر", "حاجات", "اعمال حاجات", "حاجت و درمان" -> Icons.Rounded.VolunteerActivism
    "اعمال روزانه", "روزانه" -> Icons.Rounded.Today
    "اعمال هفتگی", "جمعه و ایام هفته", "هفتگی" -> Icons.Rounded.ViewWeek
    "اعمال ماهانه", "رجب", "شعبان", "رمضان", "شوال", "ذی‌القعده", "ذی‌الحجه", "محرم", "صفر", "ربیع‌الاول", "ربیع‌الثانی" -> Icons.Rounded.NightsStay
    "اعمال مناسبتی", "مناسبتی" -> Icons.Rounded.Event
    "ماه‌های قمری و رومی" -> Icons.Rounded.CalendarMonth
    "اذکار", "صلوات", "صلوات‌ها" -> Icons.Rounded.AutoAwesome
    "مناجات" -> Icons.Rounded.Favorite
    "میت و احتضار" -> Icons.Rounded.Spa
    "استخاره" -> Icons.Rounded.Explore
    "رزق" -> Icons.Rounded.Savings
    "قرآن" -> Icons.AutoMirrored.Rounded.MenuBook
    "مشهور" -> Icons.Rounded.AutoStories
    else -> Icons.Rounded.Bookmark
}

/** List row for any library entry (title, kind, favourite heart). */
@Composable
fun EntryRow(e: Entry, subtitle: String = e.kindLabel, onClick: () -> Unit = { Nav.open(e) }) {
    val b = LocalBrand.current
    val fav = AppState.isFav(e.key)
    SoftCard(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 5.dp), radius = 18.dp, onClick = onClick) {
        Row(Modifier.padding(horizontal = 14.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically) {
            if (e.kind == Kind.QURAN) Box(Modifier.size(44.dp), contentAlignment = Alignment.Center) { NumberBadge(e.surahNumber, b.accent, 40.dp) }
            else IconBox(entryIcon(e))
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(e.displayTitle, color = b.text, fontSize = 15.sp, fontWeight = FontWeight.Bold, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Spacer(Modifier.height(2.dp))
                Text(subtitle, color = b.textMuted, fontSize = 12.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            Box(
                Modifier.size(36.dp).clip(CircleShape).clickable { AppState.toggleFav(e.key) },
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    if (fav) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder, null,
                    tint = if (fav) Color(0xffd5546c) else b.textMuted, modifier = Modifier.size(20.dp),
                )
            }
        }
    }
}

/** Space reserved under scrolling content for the floating nav bar. */
val BottomSpace = 116.dp
