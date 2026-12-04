package ir.mafatih.mafatih_yamani

import android.app.Application
import android.graphics.Color as AColor
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.MenuBook
import androidx.compose.material.icons.automirrored.rounded.ManageSearch
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

class MafatihApp : Application() {
    override fun onCreate() {
        super.onCreate()
        Prefs.init(this)
        AppState.load()
        Library.load(this) // preload & parse all JSON off the main thread, like Library.load() in main.dart
    }
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(AColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.auto(AColor.TRANSPARENT, AColor.TRANSPARENT),
        )
        super.onCreate(savedInstanceState)
        setContent { MafatihTheme { Root() } }
    }
}

// ───────────────────────── Navigation ─────────────────────────

sealed class Route(val depth: Int) {
    data object Shell : Route(0)
    data class Cat(val id: String) : Route(1)
    data class Read(val key: String) : Route(2)
    data object Settings : Route(1)
    data object About : Route(1)
}

object Nav {
    val stack = mutableStateListOf<Route>()
    var tab by mutableIntStateOf(0)

    fun push(r: Route) { stack.add(r) }
    fun pop() { if (stack.isNotEmpty()) stack.removeAt(stack.lastIndex) }
    fun open(e: Entry) { AppState.addRecent(e.key); push(Route.Read(e.key)) }
    fun goTab(i: Int) { stack.clear(); tab = i }
    fun openCategory(c: Category) = when (c.id) {
        "quran" -> goTab(1)
        "favorite" -> goTab(3)
        else -> push(Route.Cat(c.id))
    }
}

@Composable
fun Root() {
    val b = LocalBrand.current
    val lib by Library.state.collectAsState()
    val err by Library.error.collectAsState()
    val holder = rememberSaveableStateHolder()
    val top = Nav.stack.lastOrNull() ?: Route.Shell

    BackHandler(enabled = Nav.stack.isNotEmpty() || Nav.tab != 0) {
        if (Nav.stack.isNotEmpty()) Nav.pop() else Nav.tab = 0
    }

    Box(Modifier.fillMaxSize().background(b.background)) {
        AnimatedContent(
            targetState = top,
            transitionSpec = {
                if (targetState.depth >= initialState.depth) {
                    (slideInHorizontally(tween(320)) { -it / 3 } + fadeIn(tween(260))) togetherWith fadeOut(tween(200))
                } else {
                    fadeIn(tween(220)) togetherWith (slideOutHorizontally(tween(300)) { -it / 3 } + fadeOut(tween(240)))
                }
            },
            label = "nav",
        ) { r ->
            Box(Modifier.fillMaxSize().background(b.background)) {
                holder.SaveableStateProvider(r.toString()) {
                    when (r) {
                        Route.Shell -> Shell(lib, err)
                        is Route.Cat -> if (lib == null) SoftLoader() else lib!!.category(r.id)?.let { CategoryScreen(it, lib!!) }
                        is Route.Read -> lib?.find(r.key)?.let { ReaderScreen(it) }
                        Route.Settings -> SettingsScreen()
                        Route.About -> AboutScreen()
                    }
                }
            }
        }
    }
}

class NavItem(val icon: ImageVector, val active: ImageVector, val label: String)

private val navItems = listOf(
    NavItem(Icons.Outlined.Home, Icons.Rounded.Home, "خانه"),
    NavItem(Icons.AutoMirrored.Outlined.MenuBook, Icons.AutoMirrored.Rounded.MenuBook, "قرآن"),
    NavItem(Icons.Rounded.Search, Icons.AutoMirrored.Rounded.ManageSearch, "جستجو"),
    NavItem(Icons.Outlined.FavoriteBorder, Icons.Rounded.Favorite, "علاقه‌مندی‌ها"),
    NavItem(Icons.Rounded.Fingerprint, Icons.Rounded.Fingerprint, "ذکرشمار"),
)

@Composable
fun Shell(lib: LibraryData?, err: String?) {
    val holder = rememberSaveableStateHolder()
    val tab = Nav.tab
    Box(Modifier.fillMaxSize()) {
        AnimatedContent(targetState = tab, transitionSpec = { fadeIn(tween(240)) togetherWith fadeOut(tween(160)) }, label = "tab") { t ->
            holder.SaveableStateProvider("tab$t") {
                when (t) {
                    1 -> QuranScreen(lib)
                    2 -> SearchScreen(lib)
                    3 -> FavoritesScreen(lib)
                    4 -> DhikrScreen()
                    else -> HomeScreen(lib, err)
                }
            }
        }
        FloatingNavBar(Modifier.align(Alignment.BottomCenter))
    }
}

@Composable
fun FloatingNavBar(modifier: Modifier) {
    val b = LocalBrand.current
    val shape = RoundedCornerShape(28.dp)
    Row(
        modifier
            .navigationBarsPadding()
            .padding(horizontal = 14.dp, vertical = 10.dp)
            .fillMaxWidth()
            .shadow(18.dp, shape, ambientColor = Color.Black.copy(alpha = 0.25f), spotColor = Color.Black.copy(alpha = 0.25f))
            .clip(shape)
            .background(if (b.dark) Color(0xf2152723) else Color(0xf7ffffff))
            .border(1.dp, b.hairline, shape)
            .padding(horizontal = 6.dp, vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        navItems.forEachIndexed { i, item ->
            val sel = Nav.tab == i
            val bg by animateColorAsState(if (sel) b.primary.copy(alpha = if (b.dark) 0.18f else 0.11f) else Color.Transparent, label = "navbg")
            Column(
                Modifier.weight(1f).clip(RoundedCornerShape(22.dp)).background(bg)
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { Nav.goTab(i) }
                    .padding(vertical = 7.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Icon(if (sel) item.active else item.icon, item.label, tint = if (sel) b.primary else b.textMuted, modifier = Modifier.size(23.dp))
                Spacer(Modifier.height(2.dp))
                Text(
                    item.label, fontSize = 10.5.sp, maxLines = 1,
                    fontWeight = if (sel) FontWeight.ExtraBold else FontWeight.Medium,
                    color = if (sel) b.primary else b.textMuted,
                )
            }
        }
    }
}
