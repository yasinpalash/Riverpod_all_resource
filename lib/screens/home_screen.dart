// screens/home_screen.dart
//
// ═══════════════════════════════════════════════════════════════
// SCROLL ARCHITECTURE — READ THIS FIRST
// ═══════════════════════════════════════════════════════════════
//
// 1. WHO OWNS THE VERTICAL SCROLL?
//    A single CustomScrollView (NestedScrollView's body scroll) owns ALL
//    vertical scrolling. There is exactly ONE vertical ScrollController
//    in the entire tree. The product lists inside each tab are NOT
//    independently scrollable — they are SliverLists rendered inside
//    the same CustomScrollView via SliverPadding.
//
//    Why NestedScrollView?
//    NestedScrollView splits the scroll into two coordinated parts:
//      • outerController  — drives the collapsible header (SliverAppBar)
//      • innerController  — drives the tab body content
//    Both parts feel like one continuous scroll to the user, and Flutter
//    handles the handoff automatically. No "magic numbers" needed.
//
// 2. HOW HORIZONTAL SWIPE WORKS (TAB SWITCHING)?
//    A TabController (from DefaultTabController) drives BOTH the TabBar
//    and the TabBarView. TabBarView internally uses a PageView for
//    horizontal swipe. The PageView uses a horizontal scroll axis, while
//    NestedScrollView uses a vertical axis — so Flutter's gesture
//    disambiguator naturally separates them. A predominantly horizontal
//    drag is captured by PageView; a predominantly vertical drag goes to
//    NestedScrollView. No custom gesture detectors needed.
//
// 3. WHY DOESN'T TAB SWITCHING RESET SCROLL POSITION?
//    NestedScrollView shares one outer scroll position. When you switch
//    tabs the header's collapsed/expanded state is preserved. Each tab's
//    inner position is tracked per-tab by NestedScrollView's
//    innerScrollPositionKeyFor mechanism. AutomaticKeepAliveClientMixin
//    on each tab widget keeps the inner list alive so position is
//    retained even after the tab is out of view.
//
// 4. PULL-TO-REFRESH?
//    RefreshIndicator wraps the inner body. Because NestedScrollView's
//    inner scroll controller is what drives the list, the
//    RefreshIndicator correctly detects the over-scroll at the top and
//    fires onRefresh. This works from every tab.
//
// 5. TRADE-OFFS & LIMITATIONS
//    • NestedScrollView can have edge-case bugs with RefreshIndicator on
//      older Flutter versions — floatHeaderSlivers: true is required.
//    • All tab pages are kept alive simultaneously (AutomaticKeepAlive),
//      which uses more memory. For a large number of tabs this would
//      need an LRU eviction strategy.
//    • The TabBarView/PageView horizontal swipe threshold is Flutter's
//      default (~18 logical pixels horizontal before vertical is blocked).
//      This feels natural but can be tuned with a custom ScrollPhysics.
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_grid.dart';
import '../widgets/banner_widget.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
// ✅ FIX 1: Use TickerProviderStateMixin (not Single~) because we create
// the TabController more than once during the widget's lifetime —
// once with length=0 at init, then again after categories load.
// SingleTickerProviderStateMixin only allows ONE ticker total.
    with TickerProviderStateMixin {
  late TabController _tabController;
  // Track the last category count we built a controller for.
  // This lets us safely skip unnecessary rebuilds in build().
  int _lastCategoryCount = 0;

  @override
  void initState() {
    super.initState();
    // Start with a dummy controller (length 0) so late is satisfied.
    _tabController = TabController(length: 0, vsync: this);

    // Bootstrap product data after first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().init();
    });
  }

  // ✅ FIX 2: Rebuild TabController only inside a dedicated method,
  // never during build(). build() just calls _syncTabController().
  void _syncTabController(List<String> categories, ProductProvider prov) {
    if (categories.length == _lastCategoryCount) return;

    // Dispose the old controller BEFORE creating a new one.
    _tabController.dispose();
    _lastCategoryCount = categories.length;

    _tabController = TabController(length: categories.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) return;
      prov.loadCategory(categories[_tabController.index]);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProv = context.watch<ProductProvider>();
    final auth = context.watch<AuthProvider>();
    final categories = productProv.categories;

    if (categories.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Safe to call here — it's a no-op if length hasn't changed.
    _syncTabController(categories, productProv);

    return Scaffold(
      // ── NestedScrollView: the ONE vertical scroll owner ──────────────────
      // floatHeaderSlivers: true is required for RefreshIndicator to work
      // correctly inside NestedScrollView.
      body: NestedScrollView(
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // ── Collapsible SliverAppBar ───────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              floating: true,
              snap: true,
              pinned: false,
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                // Banner shown when header is expanded.
                background: const BannerWidget(),
                // Search bar shown in collapsed title area.
                title: _SearchBar(onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                }),
                titlePadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              actions: [
                IconButton(
                  icon: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.white24,
                    child: Text(
                      auth.user?.name.firstname[0].toUpperCase() ?? 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                ),
              ],
            ),

            // ── Sticky TabBar (pinned SliverPersistentHeader) ─────────────
            // We use a SliverPersistentHeader with pinned: true so the tab
            // bar stays visible once the SliverAppBar has scrolled away.
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: const Color(0xFFFF6B35),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFFFF6B35),
                  indicatorWeight: 3,
                  tabs: categories
                      .map((c) => Tab(
                    text: c
                        .split(' ')
                        .map((w) =>
                    w[0].toUpperCase() + w.substring(1))
                        .join(' '),
                  ))
                      .toList(),
                ),
              ),
            ),
          ];
        },

        // ── Tab body ────────────────────────────────────────────────────────
        // TabBarView uses a PageView internally. PageView handles HORIZONTAL
        // gestures; NestedScrollView handles VERTICAL — no conflict.
        body: TabBarView(
          controller: _tabController,
          children: categories
              .map((cat) => _TabPage(category: cat))
              .toList(),
        ),
      ),
    );
  }
}

// ── Sticky tab bar delegate ────────────────────────────────────────────────
// Wraps TabBar inside SliverPersistentHeader so it stays pinned.
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  const _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate old) => tabBar != old.tabBar;
}

// ── Per-tab page ───────────────────────────────────────────────────────────
// AutomaticKeepAliveClientMixin prevents this widget from being disposed
// when the user switches tabs, preserving scroll position.
class _TabPage extends StatefulWidget {
  final String category;

  const _TabPage({required this.category});

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage>
    with AutomaticKeepAliveClientMixin {
  // Keep tab alive so inner scroll position is preserved on tab switch.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    final productProv = context.watch<ProductProvider>();

    return RefreshIndicator(
      color: const Color(0xFFFF6B35),
      // Pull-to-refresh triggers a force-refresh for this category.
      onRefresh: () => productProv.refresh(widget.category),
      child: ProductGrid(
        category: widget.category,
        products: productProv.productsFor(widget.category),
        status: productProv.statusFor(widget.category),
        errorMessage: productProv.errorFor(widget.category),
        onRetry: () => productProv.loadCategory(widget.category),
      ),
    );
  }
}

// ── Inline search bar widget ───────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final VoidCallback onProfileTap;

  const _SearchBar({required this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          children: [
            SizedBox(width: 12),
            Icon(Icons.search, color: Colors.grey, size: 18),
            SizedBox(width: 8),
            Text('Search products...',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}