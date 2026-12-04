package ir.mafatih.mafatih_yamani

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyListScope
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.rounded.*
import androidx.compose.material.icons.automirrored.rounded.HelpOutline
import androidx.compose.material.icons.outlined.Spa
import androidx.compose.material.icons.outlined.Savings
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.AbsoluteAlignment
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import kotlin.math.PI
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

// ═════════════════════════ Gradients / shadows (Flutter BoxDecoration) ═════════════════════════

/** LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft). */
fun trbl(colors: List<Color>, stops: List<Float>? = null): Brush {
    val s = Offset(Float.POSITIVE_INFINITY, 0f)
    val e = Offset(0f, Float.POSITIVE_INFINITY)
    return if (stops == null) Brush.linearGradient(colors, s, e)
    else Brush.linearGradient(*stops.zip(colors).toTypedArray(), start = s, end = e)
}

/** Default 3-stop list used by Brand.hero / Palettes. */
fun trbl3(colors: List<Color>) = if (colors.size == 3) trbl(colors, listOf(0f, 0.5f, 1f)) else trbl(colors)

class ShadowSpec(val color: Color, val blur: Dp, val dy: Dp)

/** Flutter BoxShadow – blur radius maps 1:1 onto Android's shadow-layer radius. */
fun Modifier.boxShadow(shape: Shape, shadows: List<ShadowSpec>): Modifier =
    if (shadows.isEmpty()) this else drawBehind {
        val outline = shape.createOutline(size, layoutDirection, this)
        val path = Path().apply { addOutline(outline) }
        drawIntoCanvas { canvas ->
            for (s in shadows) {
                if (s.color.alpha <= 0f) continue
                val paint = Paint()
                val fp = paint.asFrameworkPaint()
                fp.isAntiAlias = true
                fp.color = android.graphics.Color.TRANSPARENT
                fp.setShadowLayer(s.blur.toPx(), 0f, s.dy.toPx(), s.color.toArgb())
                canvas.nativeCanvas.drawPath(path.asAndroidPath(), fp)
            }
        }
    }

fun Modifier.boxShadow(shape: Shape, color: Color, blur: Dp, dy: Dp) = boxShadow(shape, listOf(ShadowSpec(color, blur, dy)))

/** Brand.cardShadow */
fun cardShadow(dark: Boolean, k: Float = 1f): List<ShadowSpec> = if (dark) listOf(
    ShadowSpec(Color.Black.copy(alpha = (0.35f * k).coerceIn(0f, 1f)), 22.dp, 10.dp),
) else listOf(
    ShadowSpec(Color(0xff0b4a40).copy(alpha = 0.07f * k), 26.dp, 12.dp),
    ShadowSpec(Color(0xff0b4a40).copy(alpha = 0.04f * k), 3.dp, 1.dp),
)

// ═════════════════════════ Motion (PressableScale) ═════════════════════════

@Composable
fun Modifier.pressScale(source: MutableInteractionSource, scale: Float = 0.965f): Modifier {
    val pressed by source.collectIsPressedAsState()
    val s by animateFloatAsState(
        if (pressed) scale else 1f,
        if (pressed) tween(110, easing = LinearOutSlowInEasing) else tween(260, easing = FastOutSlowInEasing),
        label = "press",
    )
    return this.graphicsLayer { scaleX = s; scaleY = s }
}

/**
 * Generic decorated, tappable box – the Compose counterpart of
 * PressableScale(Container(decoration…, child: InkWell(…))).
 */
@Composable
fun Tile(
    modifier: Modifier = Modifier,
    shape: Shape = RoundedCornerShape(24.dp),
    background: Brush? = null,
    color: Color = Color.Transparent,
    border: BorderStroke? = null,
    shadows: List<ShadowSpec> = emptyList(),
    scale: Float = 0.965f,
    onClick: (() -> Unit)? = null,
    content: @Composable BoxScope.() -> Unit,
) {
    val src = remember { MutableInteractionSource() }
    var m = if (onClick != null) modifier.pressScale(src, scale) else modifier
    m = m.boxShadow(shape, shadows).clip(shape)
    m = if (background != null) m.background(background) else m.background(color)
    if (border != null) m = m.border(border, shape)
    if (onClick != null) m = m.clickable(interactionSource = src, indication = LocalIndication.current, onClick = onClick)
    Box(m, content = content)
}

// ═════════════════════════ Ornaments (islamic_pattern / reader_palette) ═════════════════════════

/** Two overlapping squares (reader_palette EightPointStar). */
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
        drawPath(p, color, style = if (filled) Fill else Stroke(width = max(0.8f * density, r * 0.09f)))
    }
}

@Composable
fun EightPointStar(size: Dp, color: Color, filled: Boolean = true) {
    Canvas(Modifier.size(size)) { drawStar(center, min(this.size.width, this.size.height) / 2, color, filled) }
}

private fun octagramPath(c: Offset, outer: Float, innerRatio: Float): Path {
    val path = Path()
    for (i in 0 until 16) {
        val rad = if (i % 2 == 0) outer else outer * innerRatio
        val a = (PI / 8) * i - PI / 2
        val x = c.x + cos(a).toFloat() * rad
        val y = c.y + sin(a).toFloat() * rad
        if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
    }
    path.close()
    return path
}

/** islamic_pattern.dart OctagramMark */
@Composable
fun OctagramMark(size: Dp, color: Color, filled: Boolean = true) {
    Canvas(Modifier.size(size)) {
        val c = center
        drawPath(octagramPath(c, this.size.minDimension / 2, 0.62f), color, style = if (filled) Fill else Stroke(1.2.dp.toPx()))
    }
}

/** ui_kit RosettePainter */
fun DrawScope.drawRosette(c: Offset, r: Float, color: Color) {
    val st = Stroke(1.2.dp.toPx())
    for (f in listOf(1f, 0.78f)) {
        for (k in 0..1) {
            val path = Path()
            for (i in 0..3) {
                val a = (PI / 2) * i + (PI / 4) * k
                val x = c.x + cos(a).toFloat() * r * f
                val y = c.y + sin(a).toFloat() * r * f
                if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
            }
            path.close()
            drawPath(path, color, style = st)
        }
    }
    drawCircle(color, r * 0.5f, c, style = st)
    drawCircle(color, r * 0.34f, c, style = st)
    for (i in 0 until 16) {
        val a = (PI / 8) * i
        val dx = cos(a).toFloat(); val dy = sin(a).toFloat()
        drawLine(color, Offset(c.x + dx * r * 0.34f, c.y + dy * r * 0.34f), Offset(c.x + dx * r * 0.5f, c.y + dy * r * 0.5f), st.width)
    }
}

/** Rosette placed like Flutter Positioned(left/top/…, width: size, height: size); values in dp, physical. */
fun DrawScope.rosetteAt(left: Dp? = null, top: Dp? = null, right: Dp? = null, bottom: Dp? = null, size: Dp, color: Color) {
    val s = size.toPx()
    val x = when { left != null -> left.toPx(); right != null -> this.size.width - right.toPx() - s; else -> (this.size.width - s) / 2 }
    val y = when { top != null -> top.toPx(); bottom != null -> this.size.height - bottom.toPx() - s; else -> (this.size.height - s) / 2 }
    drawRosette(Offset(x + s / 2, y + s / 2), s / 2, color)
}

/** Rosette placed with a Flutter Alignment(ax, ay) inside the box. */
fun DrawScope.rosetteAligned(ax: Float, ay: Float, size: Dp, color: Color) {
    val s = size.toPx()
    val left = (this.size.width - s) * (ax + 1) / 2
    val top = (this.size.height - s) * (ay + 1) / 2
    drawRosette(Offset(left + s / 2, top + s / 2), s / 2, color)
}

/** IslamicPatternPainter, built once into a single path. */
fun islamicPatternPath(size: Size, tile: Float): Path {
    val path = Path()
    if (size.width <= 0f || size.height <= 0f) return path
    val r = tile * 0.36f
    val cols = ceil(size.width / tile).toInt() + 1
    val rows = ceil(size.height / tile).toInt() + 1
    val rr = tile * 0.12f
    for (row in 0 until rows) for (col in 0 until cols) {
        val cx = col * tile; val cy = row * tile
        for (k in 0..1) {
            for (i in 0..3) {
                val a = (PI / 2) * i + (PI / 4) * k
                val x = cx + cos(a).toFloat() * r
                val y = cy + sin(a).toFloat() * r
                if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
            }
            path.close()
        }
        path.addOval(Rect(Offset(cx, cy), r * 0.34f))
        val dx = cx + tile / 2; val dy = cy + tile / 2
        path.moveTo(dx, dy - rr); path.lineTo(dx + rr, dy); path.lineTo(dx, dy + rr); path.lineTo(dx - rr, dy); path.close()
    }
    return path
}

/**
 * IslamicPattern(color, opacity, tileSize) — optionally faded with the ShaderMask
 * gradients used by HeroPanel / PatternOverlay.
 */
@Composable
fun IslamicPattern(
    modifier: Modifier = Modifier,
    color: Color = Color.White,
    opacity: Float = 0.08f,
    tile: Dp = 46.dp,
    mask: Brush? = null,
) {
    Box(
        modifier
            .then(if (mask != null) Modifier.graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen } else Modifier)
            .drawWithCache {
                val path = islamicPatternPath(size, tile.toPx())
                val st = Stroke(1.dp.toPx())
                val c = color.copy(alpha = color.alpha * opacity)
                onDrawBehind {
                    drawPath(path, c, style = st)
                    if (mask != null) drawRect(mask, blendMode = BlendMode.DstIn)
                }
            }
    )
}

/** Mask used by HeroPanel (white → 0x55 → transparent, TR→BL). */
val heroMask: Brush get() = trbl(listOf(Color.White, Color(0x55ffffff), Color.Transparent), listOf(0f, 0.5f, 1f))

@Composable
fun GoldHairline(color: Color, width: Dp = 140.dp) {
    Row(Modifier.width(width), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f).height(0.8.dp).background(Brush.horizontalGradient(listOf(color.copy(alpha = 0f), color.copy(alpha = 0.7f)))))
        Box(Modifier.padding(horizontal = 7.dp).size(5.dp).rotate(45f).background(color))
        Box(Modifier.weight(1f).height(0.8.dp).background(Brush.horizontalGradient(listOf(color.copy(alpha = 0.7f), color.copy(alpha = 0f)))))
    }
}

/** islamic_pattern OrnamentDivider */
@Composable
fun OrnamentDivider(color: Color, width: Dp = 140.dp) {
    Row(Modifier.width(width), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f).height(1.dp).background(Brush.horizontalGradient(listOf(color.copy(alpha = 0f), color))))
        Box(Modifier.padding(horizontal = 8.dp)) { OctagramMark(11.dp, color) }
        Box(Modifier.weight(1f).height(1.dp).background(Brush.horizontalGradient(listOf(color, color.copy(alpha = 0f)))))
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

/** reader_palette SectionNumberBadge */
@Composable
fun NumberBadge(number: Int, color: Color, font: FontFamily = LocalUiFont.current) {
    Box(Modifier.size(30.dp), contentAlignment = Alignment.Center) {
        EightPointStar(28.dp, color.copy(alpha = 0.65f), filled = false)
        Text(faDigits(number), fontFamily = font, fontSize = 10.5.sp, lineHeight = 1.em, fontWeight = FontWeight.SemiBold, color = color)
    }
}

/** ui_kit StarBadge */
@Composable
fun StarBadge(label: String, size: Dp = 50.dp, fontSize: Float = 15f) {
    val b = LocalBrand.current
    val fill = b.primary.copy(alpha = if (b.dark) 0.14f else 0.08f)
    val stroke = b.accent.copy(alpha = if (b.dark) 0.75f else 0.8f)
    Box(
        Modifier.size(size).drawBehind {
            val c = center
            val r = this.size.minDimension / 2 - 1.dp.toPx()
            val path = octagramPath(c, r, 0.8f)
            drawPath(path, fill)
            drawPath(path, stroke, style = Stroke(1.3.dp.toPx(), join = StrokeJoin.Round))
            drawPath(octagramPath(c, r * 0.8f, 0.8f), stroke.copy(alpha = stroke.alpha * 0.35f), style = Stroke(0.8.dp.toPx()))
        },
        contentAlignment = Alignment.Center,
    ) {
        Text(label, color = b.primary, fontSize = fontSize.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 1.1.em)
    }
}

// ═════════════════════════ Hero panel / glass ═════════════════════════

/** ui_kit HeroPanel */
@Composable
fun HeroPanel(
    modifier: Modifier = Modifier,
    bottomRadius: Dp = 32.dp,
    ornamentSize: Dp = 220.dp,
    ornamentAlign: Offset = Offset(-1.25f, -0.2f),
    showGoldEdge: Boolean = true,
    colors: List<Color>? = null,
    patternOpacity: Float = 0.075f,
    glowAlpha: Float? = null,
    ornamentColor: Color? = null,
    edgeAlpha: Float = 0.75f,
    shadow: ShadowSpec? = null,
    content: @Composable BoxScope.() -> Unit,
) {
    val b = LocalBrand.current
    val dark = b.dark
    val shape = RoundedCornerShape(bottomStart = bottomRadius, bottomEnd = bottomRadius)
    val sh = shadow ?: ShadowSpec((if (dark) Color.Black else BrandC.tealDeep).copy(alpha = if (dark) 0.45f else 0.16f), 36.dp, 16.dp)
    val glow = glowAlpha ?: if (dark) 0.08f else 0.14f
    val orn = ornamentColor ?: BrandC.goldLight.copy(alpha = 0.12f)
    Box(modifier.boxShadow(shape, listOf(sh)).clip(shape).background(trbl3(colors ?: b.hero))) {
        IslamicPattern(Modifier.matchParentSize(), opacity = patternOpacity, tile = 46.dp, mask = heroMask)
        Box(
            Modifier.matchParentSize().drawBehind {
                val gr = 140.dp.toPx()
                val gc = Offset(size.width + 80.dp.toPx() - gr, -110.dp.toPx() + gr)
                drawCircle(Brush.radialGradient(listOf(Color.White.copy(alpha = glow), Color.White.copy(alpha = 0f)), gc, gr), gr, gc)
                if (ornamentSize > 0.dp) rosetteAligned(ornamentAlign.x, ornamentAlign.y, ornamentSize, orn)
                if (showGoldEdge) {
                    val h = 2.dp.toPx()
                    drawRect(
                        Brush.horizontalGradient(listOf(BrandC.gold.copy(alpha = 0f), BrandC.gold.copy(alpha = edgeAlpha), BrandC.gold.copy(alpha = 0f))),
                        Offset(0f, size.height - h), Size(size.width, h),
                    )
                }
            }
        )
        content()
    }
}

/** ui_kit GlassButton */
@Composable
fun GlassButton(icon: ImageVector?, onClick: () -> Unit, size: Dp = 44.dp, content: (@Composable () -> Unit)? = null) {
    val shape = RoundedCornerShape(size * 0.34f)
    Tile(
        Modifier.size(size), shape = shape, color = Color.White.copy(alpha = 0.12f),
        border = BorderStroke(1.dp, Color.White.copy(alpha = 0.16f)), scale = 0.9f, onClick = onClick,
    ) {
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            if (content != null) content() else if (icon != null) Icon(icon, null, tint = Color.White, modifier = Modifier.size(22.dp))
        }
    }
}

/** ThemeToggleButton icon (light_mode / dark_mode, 25). */
@Composable
fun ThemeToggleIcon(color: Color) {
    AnimatedContent(
        targetState = AppState.dark,
        transitionSpec = {
            (fadeIn(tween(420)) + scaleIn(tween(420), initialScale = 0.5f)) togetherWith fadeOut(tween(200))
        },
        label = "theme",
    ) { d ->
        Icon(if (d) Icons.Rounded.LightMode else Icons.Rounded.DarkMode, null, tint = color, modifier = Modifier.size(25.dp))
    }
}

/** ui_kit ThemeGlassButton */
@Composable
fun ThemeGlassButton() {
    GlassButton(null, { AppState.toggleDark() }) { ThemeToggleIcon(Color.White) }
}

/** shell_kit HeroStat */
@Composable
fun HeroStat(icon: ImageVector?, label: String) {
    Row(
        Modifier.height(34.dp).clip(RoundedCornerShape(17.dp)).background(Color.White.copy(alpha = 0.12f))
            .border(1.dp, Color.White.copy(alpha = 0.18f), RoundedCornerShape(17.dp)).padding(horizontal = 13.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) { Icon(icon, null, tint = BrandC.goldLight, modifier = Modifier.size(15.dp)); Spacer(Modifier.width(6.dp)) }
        Text(label, color = Color.White, fontSize = 12.5.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}

// ═════════════════════════ Collapsing hero scaffold (shell_kit CollapsingHero) ═════════════════════════

class HeroSpec(
    val title: String,
    val eyebrow: String? = null,
    val subtitle: String? = null,
    val icon: ImageVector? = null,
    val expandedHeight: Dp = 250.dp,
    val canPop: Boolean = false,
    val onBack: (() -> Unit)? = null,
    val bigGlyph: String? = null,
    val actions: List<@Composable () -> Unit> = emptyList(),
    val footer: (@Composable () -> Unit)? = null,
)

private fun lerpF(a: Float, b: Float, t: Float) = a + (b - a) * t

@Composable
private fun CollapsingHeroView(h: HeroSpec, top: Dp, t: Float, height: Dp) {
    val fade = (1 - t * 1.8f).coerceIn(0f, 1f)
    val radius = lerpF(34f, 24f, t).dp
    val titleSize = lerpF(40f, 21f, t)
    val leftReserve = h.actions.size * 52f + 16f
    val rightCollapsed = if (h.canPop) 20f + 44f + 12f else 20f
    val titleRight = lerpF(22f, rightCollapsed, t)
    val footerH = if (h.footer == null) 0f else 52f
    val titleBottomExpanded = 20f + footerH + (if (h.subtitle == null) 0f else 30f)
    val titleBottom = lerpF(titleBottomExpanded, 12f, t)
    HeroPanel(
        Modifier.fillMaxWidth().height(height), bottomRadius = radius, ornamentSize = 260.dp, ornamentAlign = Offset(-1.3f, 0.1f),
    ) {
        if (h.bigGlyph != null) {
            Text(
                h.bigGlyph, fontFamily = Fonts.family("Amiri"), fontSize = 96.sp, lineHeight = 1.1.em, color = BrandC.goldLight,
                maxLines = 1, softWrap = false,
                modifier = Modifier.align(AbsoluteAlignment.BottomLeft).absolutePadding(left = 18.dp, bottom = (14f + footerH).dp).alpha(fade * 0.16f),
            )
        }
        Row(
            Modifier.absolutePadding(left = 16.dp, right = 16.dp, top = top + 9.dp).height(44.dp).fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (h.canPop) GlassButton(Icons.AutoMirrored.Rounded.ArrowBack, h.onBack ?: { Nav.pop() })
            Spacer(Modifier.weight(1f))
            h.actions.forEach { a -> Spacer(Modifier.width(8.dp)); a() }
        }
        if (h.eyebrow != null) {
            Row(
                Modifier.align(AbsoluteAlignment.BottomRight).absolutePadding(right = 22.dp, bottom = (titleBottomExpanded + 54f).dp).alpha(fade),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                if (h.icon != null) {
                    Box(
                        Modifier.size(28.dp).clip(CircleShape).background(BrandC.goldLight.copy(alpha = 0.16f))
                            .border(1.dp, BrandC.goldLight.copy(alpha = 0.45f), CircleShape),
                        contentAlignment = Alignment.Center,
                    ) { Icon(h.icon, null, tint = BrandC.goldLight, modifier = Modifier.size(15.dp)) }
                    Spacer(Modifier.width(8.dp))
                }
                Text(h.eyebrow, color = BrandC.goldLight, fontSize = 13.sp, fontWeight = FontWeight.Bold, letterSpacing = 0.2.sp)
            }
        }
        Text(
            h.title, maxLines = 1, overflow = TextOverflow.Ellipsis, textAlign = TextAlign.Right,
            style = LocalTextStyle.current.merge(androidx.compose.ui.text.TextStyle(
                fontFamily = Fonts.display, color = Color.White, fontSize = titleSize.sp, lineHeight = 1.45.em,
                shadow = Shadow(Color(0x33000000), Offset(0f, 3f * LocalDensity.current.density), 10f * LocalDensity.current.density),
            )),
            modifier = Modifier.align(AbsoluteAlignment.BottomRight).fillMaxWidth()
                .absolutePadding(right = titleRight.dp, left = lerpF(22f, leftReserve, t).dp, bottom = titleBottom.dp),
        )
        if (h.subtitle != null) {
            Text(
                h.subtitle, color = Color.White.copy(alpha = 0.8f), fontSize = 13.5.sp, lineHeight = 1.6.em, maxLines = 1,
                overflow = TextOverflow.Ellipsis, textAlign = TextAlign.Right,
                modifier = Modifier.align(AbsoluteAlignment.BottomRight).fillMaxWidth()
                    .absolutePadding(left = 22.dp, right = 22.dp, bottom = (18f + footerH).dp).alpha(fade),
            )
        }
        if (h.footer != null) {
            Box(
                Modifier.align(AbsoluteAlignment.BottomLeft).fillMaxWidth().absolutePadding(bottom = 12.dp).height(40.dp).alpha(fade),
            ) { h.footer.invoke() }
        }
    }
}

/**
 * CustomScrollView with a pinned [CollapsingHero] and (optionally) one pinned
 * ChipBarDelegate. [stickyKey] is the key of the LazyColumn item that should pin.
 */
@Composable
fun CollapsingScreen(
    hero: HeroSpec,
    state: LazyListState = rememberLazyListState(),
    stickyKey: Any? = null,
    stickyHeight: Dp = 64.dp,
    sticky: (@Composable () -> Unit)? = null,
    content: LazyListScope.() -> Unit,
) {
    val b = LocalBrand.current
    val density = LocalDensity.current
    val top = with(density) { WindowInsets.statusBars.getTop(this).toDp() }
    val minExt = top + 62.dp
    val maxExt = top + hero.expandedHeight
    val rangePx = with(density) { (maxExt - minExt).toPx() }
    val shrink by remember(rangePx) {
        derivedStateOf {
            if (state.firstVisibleItemIndex > 0) rangePx else min(state.firstVisibleItemScrollOffset.toFloat(), rangePx)
        }
    }
    val t = if (rangePx <= 0f) 1f else (shrink / rangePx).coerceIn(0f, 1f)
    val heroH = with(density) { (maxExt.toPx() - shrink).toDp() }
    Box(Modifier.fillMaxSize().background(b.background)) {
        LazyColumn(state = state, modifier = Modifier.fillMaxSize()) {
            item(key = "__hero") { Spacer(Modifier.height(maxExt)) }
            content()
        }
        if (sticky != null && stickyKey != null) {
            var stickyIdx by remember(stickyKey) { mutableIntStateOf(-1) }
            LaunchedEffect(stickyKey, state) {
                snapshotFlow { state.layoutInfo.visibleItemsInfo.firstOrNull { it.key == stickyKey }?.index ?: -1 }
                    .collect { if (it >= 0) stickyIdx = it }
            }
            val heroPx = with(density) { heroH.toPx() }
            val pinned = stickyIdx >= 0 && (state.firstVisibleItemIndex > stickyIdx ||
                (state.layoutInfo.visibleItemsInfo.firstOrNull { it.key == stickyKey }?.let { it.offset < heroPx } ?: false))
            if (pinned) {
                Box(
                    Modifier.fillMaxWidth().absoluteOffset(y = heroH).height(stickyHeight).background(b.background),
                    contentAlignment = Alignment.Center,
                ) { sticky() }
            }
        }
        Box(Modifier.zIndex(2f)) { CollapsingHeroView(hero, top, t, heroH) }
    }
}

/** shell_kit PillRow */
@Composable
fun PillRow(modifier: Modifier = Modifier, content: LazyListScope.() -> Unit) {
    LazyRow(
        modifier.fillMaxWidth().height(46.dp),
        contentPadding = PaddingValues(horizontal = 16.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalAlignment = Alignment.CenterVertically,
        content = content,
    )
}

/** ChipBarDelegate body (used inline before it pins). */
@Composable
fun ChipBar(height: Dp = 64.dp, content: @Composable () -> Unit) {
    Box(Modifier.fillMaxWidth().height(height).background(LocalBrand.current.background), contentAlignment = Alignment.Center) { content() }
}

/** shell_kit ChoicePill */
@Composable
fun ChoicePill(label: String, selected: Boolean, icon: ImageVector? = null, count: Int? = null, onClick: () -> Unit) {
    val b = LocalBrand.current
    val shape = RoundedCornerShape(21.dp)
    val fg = if (selected) Color.White else b.text
    Tile(
        Modifier.height(42.dp), shape = shape,
        background = if (selected) trbl(b.selectedGradient) else null, color = b.card,
        border = BorderStroke(1.dp, if (selected) BrandC.gold.copy(alpha = 0.55f) else b.hairline),
        scale = 0.94f, onClick = onClick,
    ) {
        Row(Modifier.fillMaxHeight().padding(horizontal = 15.dp), verticalAlignment = Alignment.CenterVertically) {
            if (icon != null) {
                Icon(icon, null, tint = if (selected) BrandC.goldLight else b.primary, modifier = Modifier.size(16.dp))
                Spacer(Modifier.width(6.dp))
            }
            Text(label, color = fg, fontSize = 13.sp, fontWeight = if (selected) FontWeight.ExtraBold else FontWeight.SemiBold, lineHeight = 1.3.em, maxLines = 1)
            if (count != null) {
                Spacer(Modifier.width(7.dp))
                Box(
                    Modifier.height(21.dp).clip(RoundedCornerShape(11.dp))
                        .background(if (selected) Color.White.copy(alpha = 0.18f) else b.primary.copy(alpha = 0.1f)).padding(horizontal = 7.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(faDigits(count), fontSize = 11.sp, fontWeight = FontWeight.ExtraBold, color = if (selected) Color.White else b.primary, lineHeight = 1.2.em)
                }
            }
        }
    }
}

// ═════════════════════════ Building blocks ═════════════════════════

/** shell_kit BlockHeader */
@Composable
fun BlockHeader(title: String, caption: String? = null, action: String? = null, onAction: (() -> Unit)? = null) {
    val b = LocalBrand.current
    Row(Modifier.fillMaxWidth().absolutePadding(left = 20.dp, right = 20.dp, bottom = 12.dp), verticalAlignment = Alignment.Bottom) {
        Column(Modifier.weight(1f)) {
            if (caption != null) Text(caption, color = b.accent, fontSize = 12.sp, fontWeight = FontWeight.Bold, lineHeight = 1.4.em)
            Text(title, color = b.text, fontSize = 21.sp, fontWeight = FontWeight.Black, lineHeight = 1.45.em)
        }
        if (action != null) {
            Row(
                Modifier.pointerInput(onAction) { detectTapGestures { onAction?.invoke() } }
                    .absolutePadding(bottom = 4.dp, right = 8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(action, color = b.primary, fontSize = 13.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.width(2.dp))
                Icon(Icons.Rounded.ChevronLeft, null, tint = b.primary, modifier = Modifier.size(20.dp))
            }
        }
    }
}

/** shell_kit Palettes */
object Palettes {
    val teal = listOf(Color(0xff159280), Color(0xff0a5c50), Color(0xff053a33))
    val ink = listOf(Color(0xff21403a), Color(0xff11261f), Color(0xff081512))
    val gold = listOf(Color(0xffd8b56a), Color(0xffa98439), Color(0xff6f5420))
    val plum = listOf(Color(0xff5b4a7a), Color(0xff3a2f57), Color(0xff221b36))
    val sea = listOf(Color(0xff2a7da0), Color(0xff175a78), Color(0xff0c3a50))
    val rose = listOf(Color(0xffb0605a), Color(0xff7d3d3a), Color(0xff4c2221))
    val all = listOf(teal, gold, sea, plum, rose, ink)
}

/** shell_kit GradientCard */
@Composable
fun GradientCard(
    colors: List<Color>,
    modifier: Modifier,
    radius: Dp = 26.dp,
    ornament: Dp = 150.dp,
    onClick: (() -> Unit)? = null,
    content: @Composable BoxScope.() -> Unit,
) {
    val dark = LocalBrand.current.dark
    Tile(
        modifier, shape = RoundedCornerShape(radius), background = trbl(colors),
        shadows = listOf(ShadowSpec(colors.last().copy(alpha = if (dark) 0.45f else 0.30f), 20.dp, 10.dp)),
        onClick = onClick ?: {},
    ) {
        IslamicPattern(Modifier.matchParentSize(), opacity = 0.06f, tile = 34.dp)
        if (ornament > 0.dp) {
            Box(Modifier.matchParentSize().drawBehind {
                rosetteAt(left = -ornament * 0.35f, top = -ornament * 0.3f, size = ornament, color = BrandC.goldLight.copy(alpha = 0.2f))
            })
        }
        Box(Modifier.fillMaxSize(), content = content)
    }
}

/** favorite_button FavoriteButton (IconButton + animated heart + snackbar). */
@Composable
fun FavoriteButton(key: String, size: Dp = 27.dp, inactive: Color = Color.Gray, modifier: Modifier = Modifier) {
    val fav = AppState.isFav(key)
    Box(
        modifier.size(48.dp).clip(CircleShape).clickable {
            val now = AppState.toggleFav(key)
            Snack.show(if (now) "به علاقه‌مندی‌ها اضافه شد" else "از علاقه‌مندی‌ها حذف شد", 1000)
        },
        contentAlignment = Alignment.Center,
    ) {
        AnimatedContent(
            targetState = fav,
            transitionSpec = { (scaleIn(tween(320), initialScale = 0.4f) + fadeIn(tween(320))) togetherWith (scaleOut(tween(200), targetScale = 0.4f) + fadeOut(tween(200))) },
            label = "fav",
        ) { f ->
            Icon(
                if (f) Icons.Rounded.Favorite else Icons.Rounded.FavoriteBorder, null,
                tint = if (f) Color(0xffff5252) else inactive, modifier = Modifier.size(size),
            )
        }
    }
}

/** shell_kit ContentTile */
@Composable
fun ContentTile(title: String, icon: ImageVector, favKey: String, meta: String?, badge: String? = null, onClick: () -> Unit) {
    val b = LocalBrand.current
    val dark = b.dark
    Tile(
        Modifier.fillMaxWidth().height(158.dp), shape = RoundedCornerShape(24.dp), color = b.card,
        border = BorderStroke(1.dp, b.hairline), shadows = cardShadow(dark, 0.8f), scale = 0.96f, onClick = onClick,
    ) {
        Box(Modifier.matchParentSize().drawBehind {
            rosetteAt(left = (-34).dp, bottom = (-34).dp, size = 110.dp, color = b.accent.copy(alpha = if (dark) 0.10f else 0.13f))
        })
        Column(Modifier.fillMaxSize().absolutePadding(left = 4.dp, top = 6.dp, right = 14.dp, bottom = 14.dp)) {
            Row(verticalAlignment = Alignment.Top) {
                Box(Modifier.padding(top = 8.dp)) {
                    Box(
                        Modifier.size(38.dp).clip(RoundedCornerShape(13.dp)).background(b.primary.copy(alpha = if (dark) 0.14f else 0.09f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (badge != null) Text(badge, color = b.primary, fontWeight = FontWeight.Black, fontSize = 14.sp)
                        else Icon(icon, null, tint = b.primary, modifier = Modifier.size(20.dp))
                    }
                }
                Spacer(Modifier.weight(1f))
                Box(Modifier.size(44.dp), contentAlignment = Alignment.Center) { FavoriteButton(favKey, 21.dp, b.textMuted) }
            }
            Spacer(Modifier.weight(1f))
            Text(title, maxLines = 3, overflow = TextOverflow.Ellipsis, fontSize = 14.5.sp, fontWeight = FontWeight.ExtraBold, color = b.text, lineHeight = 1.55.em)
            if (meta != null) {
                Spacer(Modifier.height(2.dp))
                Text(meta, maxLines = 1, overflow = TextOverflow.Ellipsis, fontSize = 11.5.sp, fontWeight = FontWeight.SemiBold, color = b.accent, lineHeight = 1.4.em)
            }
        }
    }
}

/** 2-column grid rows for LazyColumn (SliverGrid with fixed mainAxisExtent). */
fun <T> LazyListScope.gridRows(items: List<T>, key: (T) -> Any, spacing: Dp = 12.dp, content: @Composable (T) -> Unit) {
    val rows = items.chunked(2)
    rows.forEachIndexed { i, row ->
        item(key = "row:" + key(row[0])) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp).padding(bottom = if (i < rows.lastIndex) spacing else 0.dp)) {
                Box(Modifier.weight(1f)) { content(row[0]) }
                Spacer(Modifier.width(spacing))
                Box(Modifier.weight(1f)) { if (row.size > 1) content(row[1]) }
            }
        }
    }
}

/** shell_kit ProgressRing */
@Composable
fun ProgressRing(value: Float, size: Dp, stroke: Dp, color: Color, track: Color, content: @Composable BoxScope.() -> Unit = {}) {
    Box(
        Modifier.size(size).drawBehind {
            val sw = stroke.toPx()
            val tl = Offset(sw / 2, sw / 2)
            val s = Size(this.size.width - sw, this.size.height - sw)
            drawArc(track, 0f, 360f, false, tl, s, style = Stroke(sw, cap = StrokeCap.Round))
            if (value > 0f) drawArc(color, -90f, 360f * value.coerceIn(0f, 1f), false, tl, s, style = Stroke(sw, cap = StrokeCap.Round))
        },
        contentAlignment = Alignment.Center,
        content = content,
    )
}

/** ui_kit SurfaceCard */
@Composable
fun SurfaceCard(
    modifier: Modifier = Modifier,
    radius: Dp = 22.dp,
    padding: PaddingValues = PaddingValues(16.dp),
    highlighted: Boolean = false,
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    val b = LocalBrand.current
    Tile(
        modifier, shape = RoundedCornerShape(radius),
        background = trbl(if (b.dark) listOf(BrandC.darkCardHigh, BrandC.darkCard) else listOf(Color.White, Color(0xfffdfcf9))),
        border = BorderStroke(if (highlighted) 1.4.dp else 1.dp, if (highlighted) b.accent.copy(alpha = 0.75f) else b.hairline),
        shadows = cardShadow(b.dark), scale = 0.975f, onClick = onClick,
    ) { Column(Modifier.padding(padding), content = content) }
}

/** ui_kit IconMedallion */
@Composable
fun IconMedallion(icon: ImageVector, size: Dp = 50.dp) {
    val dark = LocalBrand.current.dark
    val shape = RoundedCornerShape(size * 0.32f)
    Box(
        Modifier.size(size).boxShadow(shape, BrandC.teal.copy(alpha = if (dark) 0.22f else 0.20f), 12.dp, 5.dp).clip(shape)
            .background(trbl(if (dark) listOf(Color(0xff16705f), Color(0xff0a3f36)) else listOf(BrandC.tealBright, BrandC.tealDeep)))
            .padding(3.dp),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            Modifier.fillMaxSize().border(1.dp, BrandC.goldLight.copy(alpha = 0.38f), RoundedCornerShape(size * 0.32f - 3.dp)),
            contentAlignment = Alignment.Center,
        ) { Icon(icon, null, tint = Color.White, modifier = Modifier.size(size * 0.46f)) }
    }
}

/** ui_kit SectionLabel */
@Composable
fun SectionLabel(title: String, subtitle: String? = null, modifier: Modifier = Modifier) {
    val b = LocalBrand.current
    Column(modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            OctagramMark(13.dp, b.accent)
            Spacer(Modifier.width(9.dp))
            Text(title, color = b.text, fontSize = 18.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 1.4.em)
            Spacer(Modifier.width(12.dp))
            Box(Modifier.weight(1f).height(1.dp).background(Brush.horizontalGradient(listOf(b.accent.copy(alpha = 0f), b.accent.copy(alpha = 0.45f)))))
        }
        if (subtitle != null) {
            Text(
                subtitle, color = b.textSecondary, fontSize = 12.5.sp, lineHeight = 1.6.em,
                modifier = Modifier.absolutePadding(right = 22.dp, top = 2.dp),
            )
        }
    }
}

/** ui_kit PillSelector (two or more segments with sliding thumb). */
@Composable
fun PillSelector(segments: List<Triple<String, String, ImageVector?>>, value: String, height: Dp = 48.dp, onChange: (String) -> Unit) {
    val b = LocalBrand.current
    val index = segments.indexOfFirst { it.first == value }.coerceAtLeast(0)
    val pos by animateFloatAsState(index.toFloat(), tween(280, easing = FastOutSlowInEasing), label = "seg")
    Box(
        Modifier.fillMaxWidth().height(height).clip(RoundedCornerShape(height / 2))
            .background(if (b.dark) Color.White.copy(alpha = 0.05f) else BrandC.teal.copy(alpha = 0.06f))
            .border(1.dp, b.hairline, RoundedCornerShape(height / 2)).padding(4.dp)
    ) {
        BoxWithConstraints(Modifier.fillMaxSize()) {
            val w = maxWidth / segments.size
            Box(
                Modifier.width(w).fillMaxHeight().offset(x = w * pos)
                    .boxShadow(RoundedCornerShape(height / 2), BrandC.teal.copy(alpha = 0.25f), 10.dp, 4.dp)
                    .clip(RoundedCornerShape(height / 2))
                    .background(trbl(if (b.dark) listOf(Color(0xff16705f), Color(0xff0c4a40)) else listOf(BrandC.tealBright, BrandC.teal)))
            )
            Row(Modifier.fillMaxSize()) {
                segments.forEach { s ->
                    val sel = s.first == value
                    Row(
                        Modifier.weight(1f).fillMaxHeight().pointerInput(s.first) { detectTapGestures { onChange(s.first) } },
                        horizontalArrangement = Arrangement.Center, verticalAlignment = Alignment.CenterVertically,
                    ) {
                        if (s.third != null) {
                            Icon(s.third!!, null, tint = if (sel) Color.White else b.textSecondary, modifier = Modifier.size(17.dp))
                            Spacer(Modifier.width(6.dp))
                        }
                        Text(
                            s.second, color = if (sel) Color.White else b.textSecondary, fontSize = 13.sp,
                            fontWeight = if (sel) FontWeight.ExtraBold else FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis,
                        )
                    }
                }
            }
        }
    }
}

/** empty_state EmptyState */
@Composable
fun EmptyState(icon: ImageVector, title: String, message: String? = null, isError: Boolean = false) {
    val b = LocalBrand.current
    val tone = if (isError) (if (b.dark) Color(0xffff7676) else Color(0xffba1a1a)) else (if (b.dark) AppColors.tealLight else AppColors.teal)
    Column(Modifier.fillMaxWidth().padding(horizontal = 32.dp, vertical = 40.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(112.dp), contentAlignment = Alignment.Center) {
            OctagramMark(112.dp, tone.copy(alpha = 0.07f))
            OctagramMark(112.dp, tone.copy(alpha = 0.22f), filled = false)
            Icon(icon, null, tint = tone.copy(alpha = 0.75f), modifier = Modifier.size(40.dp))
        }
        Spacer(Modifier.height(20.dp))
        Text(title, color = b.text, fontSize = 16.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center, lineHeight = 1.7.em)
        if (!message.isNullOrBlank()) {
            Spacer(Modifier.height(6.dp))
            Text(message, color = b.textSecondary, fontSize = 13.sp, textAlign = TextAlign.Center, lineHeight = 1.8.em)
        }
    }
}

/** empty_state SoftLoader */
@Composable
fun SoftLoader(modifier: Modifier = Modifier) {
    val c = if (LocalBrand.current.dark) AppColors.tealLight else AppColors.teal
    Box(modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
        CircularProgressIndicator(
            color = c, trackColor = c.copy(alpha = 0.10f), strokeWidth = 3.dp, strokeCap = StrokeCap.Round,
            modifier = Modifier.size(34.dp),
        )
    }
}

fun entryIcon(e: Entry): ImageVector = when (e.kind) {
    Kind.DUA -> Icons.Rounded.AutoStories
    Kind.AMAL -> if (e.category == "maaref") Icons.Rounded.Lightbulb else Icons.Rounded.CalendarMonth
    Kind.ZIYARAT -> Icons.Rounded.Mosque
    Kind.QURAN -> Icons.Rounded.MenuBook
}

/** category_screen _iconFor */
fun categoryIcon(name: String, id: String): ImageVector = when (name) {
    "auto_stories" -> Icons.Rounded.AutoStories
    "today" -> Icons.Rounded.Today
    "event" -> Icons.Rounded.Event
    "volunteer_activism" -> Icons.Rounded.VolunteerActivism
    "person" -> Icons.Rounded.Person
    "view_week" -> Icons.Rounded.ViewWeek
    "calendar_month" -> Icons.Rounded.CalendarMonth
    "mosque" -> Icons.Rounded.Mosque
    "groups" -> Icons.Rounded.Groups
    "more" -> Icons.Rounded.MoreHoriz
    else -> subIcon(id)
}

/** category_screen _amalIcon */
@Suppress("DEPRECATION")
fun subIcon(sub: String): ImageVector = when (sub) {
    "تعقیبات نماز", "نمازها", "نمازهای مستحب" -> Icons.Rounded.Mosque
    "اذکار و محافظت", "حرز و حفاظت", "عوذه و حفاظت", "حفظ" -> Icons.Rounded.Shield
    "سجده شکر", "حاجات", "اعمال حاجات", "حاجت و درمان" -> Icons.Rounded.VolunteerActivism
    "اعمال روزانه" -> Icons.Rounded.Today
    "اعمال هفتگی", "جمعه و ایام هفته", "هفتگی" -> Icons.Rounded.ViewWeek
    "اعمال ماهانه", "رجب", "شعبان", "رمضان", "شوال", "ذی‌القعده", "ذی‌الحجه", "محرم", "صفر", "ربیع‌الاول", "ربیع‌الثانی" -> Icons.Rounded.NightsStay
    "اعمال مناسبتی", "مناسبتی" -> Icons.Rounded.Event
    "ماه‌های قمری و رومی" -> Icons.Rounded.DateRange
    "اذکار", "صلوات", "صلوات‌ها" -> Icons.Rounded.BlurCircular
    "مناجات" -> Icons.Rounded.FavoriteBorder
    "میت و احتضار" -> Icons.Outlined.Spa
    "استخاره" -> Icons.AutoMirrored.Rounded.HelpOutline
    "رزق" -> Icons.Outlined.Savings
    "قرآن" -> Icons.Rounded.MenuBook
    "ملحقات" -> Icons.Rounded.AutoAwesome
    else -> Icons.Rounded.AutoStories
}

// ═════════════════════════ Snackbar (Flutter floating SnackBar) ═════════════════════════

object Snack {
    var message by mutableStateOf<String?>(null)
    var serial by mutableIntStateOf(0)
    var duration = 2000L
    fun show(msg: String, ms: Long = 2000) { message = msg; duration = ms; serial++ }
}

@Composable
fun SnackHost(modifier: Modifier = Modifier) {
    val b = LocalBrand.current
    val msg = Snack.message
    val serial = Snack.serial
    LaunchedEffect(serial) {
        if (Snack.message != null) { kotlinx.coroutines.delay(Snack.duration); if (Snack.serial == serial) Snack.message = null }
    }
    androidx.compose.animation.AnimatedVisibility(
        msg != null, modifier = modifier,
        enter = fadeIn(tween(200)) + scaleIn(tween(200), initialScale = 0.96f), exit = fadeOut(tween(160)),
    ) {
        Box(
            Modifier.fillMaxWidth().navigationBarsPadding().padding(start = 16.dp, end = 16.dp, bottom = 16.dp)
                .clip(RoundedCornerShape(14.dp)).background(if (b.dark) Color(0xff1a302b) else Color(0xff12332e))
                .padding(horizontal = 16.dp, vertical = 14.dp),
        ) {
            Text(msg ?: "", color = if (b.dark) AppColors.darkTextPrimary else Color.White, fontSize = 14.sp)
        }
    }
}

/** Space reserved under scrolling content for the floating nav bar (bottomSpace). */
val BottomSpace: Dp
    @Composable get() = with(LocalDensity.current) { WindowInsets.navigationBars.getBottom(this).toDp() } + 66.dp + 34.dp
