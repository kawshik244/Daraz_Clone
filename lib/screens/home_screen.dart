
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_provider.dart';
import '../state/product_provider.dart';
import '../widgets/product_card.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── State ──────────────────────────────────────────────────────────────
  ProductTab _selectedTab = ProductTab.all;

  // The ONE scroll controller for the ONE CustomScrollView.
  final ScrollController _scrollController = ScrollController();

  // For detecting horizontal swipe velocity/position
  double _horizontalDragStartX = 0;

  // Tab configuration
  static const List<_TabConfig> _tabs = [
    _TabConfig(tab: ProductTab.all, label: 'All', icon: Icons.grid_view),
    _TabConfig(
        tab: ProductTab.electronics,
        label: 'Electronics',
        icon: Icons.devices),
    _TabConfig(
        tab: ProductTab.clothing, label: 'Clothing', icon: Icons.checkroom),
  ];

  @override
  void initState() {
    super.initState();
    // Load initial tab data after the widget tree is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentTab();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose(); // free memory
    super.dispose();
  }

  void _loadCurrentTab({bool forceRefresh = false}) {
    context
        .read<ProductProvider>()
        .loadTab(_selectedTab, forceRefresh: forceRefresh);
  }

  // ── Tab Switching ──────────────────────────────────────────────────────
  void _switchTab(ProductTab tab) {
    if (tab == _selectedTab) return;
    setState(() => _selectedTab = tab);
    // Load this tab's products if not yet fetched
    context.read<ProductProvider>().loadTab(tab);
  }

  void _nextTab() {
    final currentIndex = _tabs.indexWhere((t) => t.tab == _selectedTab);
    if (currentIndex < _tabs.length - 1) {
      _switchTab(_tabs[currentIndex + 1].tab);
    }
  }

  void _prevTab() {
    final currentIndex = _tabs.indexWhere((t) => t.tab == _selectedTab);
    if (currentIndex > 0) {
      _switchTab(_tabs[currentIndex - 1].tab);
    }
  }

  // ── Pull-to-Refresh ────────────────────────────────────────────────────
  Future<void> _onRefresh() async {
    await context
        .read<ProductProvider>()
        .loadTab(_selectedTab, forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      // ── AppBar (minimal — real header is in SliverAppBar below) ────────
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B35),
        titleSpacing: 0,
        title: const Text(
          'daraz',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () {},
          ),
          // Profile avatar button → navigates to ProfileScreen
          Consumer<AuthProvider>(
            builder: (context, auth, _) => GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(user: auth.user),
                ),
              ),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Text(
                  auth.user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: GestureDetector(
        onHorizontalDragStart: (details) {
          _horizontalDragStartX = details.globalPosition.dx;
        },
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          // primaryVelocity: positive = dragged right (→ go to prev tab)
          //                  negative = dragged left  (→ go to next tab)
          if (velocity < -300) {
            _nextTab(); // swipe left → advance tab
          } else if (velocity > 300) {
            _prevTab(); // swipe right → go back
          }
        },

        // RefreshIndicator must wrap the scrollable directly.
        // Because we have only ONE scrollable, this works perfectly.
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          color: const Color(0xFFFF6B35),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── 1. Collapsible Header ────────────────────────────
              _buildCollapsibleHeader(),

              // ── 2. Sticky Tab Bar ────────────────────────────────
              SliverPersistentHeader(
                pinned: true, // stays visible after collapsing
                delegate: _TabBarDelegate(
                  tabs: _tabs,
                  selectedTab: _selectedTab,
                  onTabSelected: _switchTab,
                ),
              ),

              // ── 3. Product Grid for current tab ─────────────────
              _buildProductSliver(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Collapsible Header Sliver ─────────────────────────────────────────
  Widget _buildCollapsibleHeader() {
    return SliverAppBar(
      automaticallyImplyLeading: false,
      expandedHeight: 180,
      pinned: false,
      floating: true,
      snap: true, // snaps fully open/closed (no half-states)
      backgroundColor: const Color(0xFFFF6B35),
      flexibleSpace: FlexibleSpaceBar(
        
        background: Column(
          children: [
            // Banner
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B35FF), Color(0xFFFF6B35)],
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '🛍️ MEGA SALE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Up to 70% OFF — Today Only!',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Search bar in the header
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    SizedBox(width: 12),
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Search products...',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Product Grid Sliver ───────────────────────────────────────────────
  Widget _buildProductSliver() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final tabState = productProvider.stateFor(_selectedTab);

        // Loading state → shimmer skeleton
        if (tabState.isLoading && tabState.products.isEmpty) {
          return SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, index) => _ShimmerCard(),
              childCount: 6,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
          );
        }

        // Error state
        if (tabState.error != null && tabState.products.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Failed to load products',
                      style: Theme.of(context).textTheme.titleMedium),
                  TextButton(
                    onPressed: _loadCurrentTab,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        // Empty state
        if (tabState.products.isEmpty) {
          return const SliverFillRemaining(
            child: Center(child: Text('No products found')),
          );
        }

        
        return SliverPadding(
          padding: const EdgeInsets.all(10),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => ProductCard(product: tabState.products[index]),
              childCount: tabState.products.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,       // 2 columns
              childAspectRatio: 0.72,  // height > width for product cards
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab Configuration (data class)
// ─────────────────────────────────────────────────────────────────────────────
class _TabConfig {
  final ProductTab tab;
  final String label;
  final IconData icon;
  const _TabConfig({required this.tab, required this.label, required this.icon});
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final List<_TabConfig> tabs;
  final ProductTab selectedTab;
  final ValueChanged<ProductTab> onTabSelected;

  const _TabBarDelegate({
    required this.tabs,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  double get minExtent => 52; // collapsed height
  @override
  double get maxExtent => 52; // expanded height (same → no collapsing)

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ]
            : [], // shadow appears only when content scrolls underneath
      ),
      child: Row(
        children: tabs
            .map((config) => Expanded(
                  child: GestureDetector(
                    onTap: () => onTabSelected(config.tab),
                    child: Container(
                      color: Colors.transparent,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                config.icon,
                                size: 16,
                                color: selectedTab == config.tab
                                    ? const Color(0xFFFF6B35)
                                    : Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                config.label,
                                style: TextStyle(
                                  fontWeight: selectedTab == config.tab
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: selectedTab == config.tab
                                      ? const Color(0xFFFF6B35)
                                      : Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Active indicator bar
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 3,
                            width: selectedTab == config.tab ? 40 : 0,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B35),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) {
    return oldDelegate.selectedTab != selectedTab;
  }
}


class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  // AnimationController drives the shimmer animation
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this, // vsync: ties animation to screen refresh rate (60fps)
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [
                  (_animation.value - 0.3).clamp(0.0, 1.0),
                  _animation.value.clamp(0.0, 1.0),
                  (_animation.value + 0.3).clamp(0.0, 1.0),
                ],
                colors: const [
                  Color(0xFFEEEEEE),
                  Color(0xFFE0E0E0),
                  Color(0xFFEEEEEE),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
