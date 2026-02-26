import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

// --- MODELS ---
class Product {
  final int id;
  final String title;
  final double price;
  final String image;
  final String category;

  Product({required this.id, required this.title, required this.price, required this.image, required this.category});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      price: (json['price'] as num).toDouble(),
      image: json['image'],
      category: json['category'],
    );
  }
}

// --- PROVIDERS & SERVICES ---

final dioProvider = Provider((ref) => Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com')));

// Authentication State
final authProvider = StateProvider<bool>((ref) => false);

// Fetch Products Provider
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/products');
  return (response.data as List).map((e) => Product.fromJson(e)).toList();
});

// Fetch User Profile Provider
final profileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/users/1'); // Fetching first user as mock
  return response.data;
});

// --- MAIN APP ---
void main() {
  runApp(const ProviderScope(child: DarazApp()));
}

class DarazApp extends StatelessWidget {
  const DarazApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange, useMaterial3: true),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authProvider);
    return isLoggedIn ? const DarazHomeScreen() : const LoginScreen();
  }
}

// --- SCREENS ---

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
          onPressed: () => ref.read(authProvider.notifier).state = true,
          child: const Text("Login to Daraz Clone"),
        ),
      ),
    );
  }
}

class DarazHomeScreen extends ConsumerStatefulWidget {
  const DarazHomeScreen({super.key});
  @override
  ConsumerState<DarazHomeScreen> createState() => _DarazHomeScreenState();
}

class _DarazHomeScreenState extends ConsumerState<DarazHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> categories = ["electronics", "jewelery", "men's clothing"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(productsProvider.future),
        // Ensures pull-to-refresh works even when the inner scrollable is active
        notificationPredicate: (notification) => notification.depth == 1,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              // 1. Collapsible Header (Profile + Banner)
              SliverAppBar(
                expandedHeight: 200.0,
                pinned: true,
                stretch: true,
                backgroundColor: Colors.orange,
                flexibleSpace: FlexibleSpaceBar(
                  title: innerBoxIsScrolled ? const Text("Daraz Shop") : null,
                  background: profileAsync.when(
                    data: (user) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.orange, Colors.deepOrange]),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircleAvatar(radius: 30, foregroundColor: Colors.orange, child: Icon(Icons.person)),
                          const SizedBox(height: 10),
                          Text("${user['name']['firstname']} ${user['name']['lastname']}",
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(user['email'], style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
                    error: (_, __) => const Center(child: Text("Error loading profile")),
                  ),
                ),
                actions: [
                  IconButton(onPressed: () => ref.read(authProvider.notifier).state = false, icon: const Icon(Icons.logout))
                ],
              ),

              // 2. Sticky Tab Bar
              // SliverOverlapAbsorber is critical to tell the inner list about the sticky header
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    child: Container(
                      color: Colors.white,
                      child: TabBar(
                        controller: _tabController,
                        indicatorColor: Colors.orange,
                        labelColor: Colors.orange,
                        unselectedLabelColor: Colors.grey,
                        tabs: categories.map((c) => Tab(text: c.toUpperCase())).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          // 3. Horizontal Navigation (Swipable View)
          body: TabBarView(
            controller: _tabController,
            children: categories.map((cat) => ProductTabView(category: cat)).toList(),
          ),
        ),
      ),
    );
  }
}

class ProductTabView extends ConsumerWidget {
  final String category;
  const ProductTabView({required this.category, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return SafeArea(
      top: false,
      bottom: false,
      child: Builder(
        builder: (context) {
          return CustomScrollView(
            // PageStorageKey prevents the scroll position from resetting when switching tabs
            key: PageStorageKey<String>(category),
            slivers: [
              // Injector ensures the list doesn't hide behind the sticky tab bar
              SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),

              productsAsync.when(
                data: (products) {
                  final filteredList = products.where((p) => p.category == category).toList();
                  return SliverPadding(
                    padding: const EdgeInsets.all(10),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.75,
                      ),
                      delegate: SliverChildBuilderDelegate(
                            (context, index) => ProductCard(product: filteredList[index]),
                        childCount: filteredList.length,
                      ),
                    ),
                  );
                },
                loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
                error: (e, __) => SliverFillRemaining(child: Center(child: Text("Error: $e"))),
              ),
            ],
          );
        },
      ),
    );
  }
}

// --- UI COMPONENTS ---

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({required this.product, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Center(child: Image.network(product.image, height: 80))),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("\$${product.price}", style: const TextStyle(color: Colors.orange, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _StickyTabBarDelegate({required this.child});

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => false;
}