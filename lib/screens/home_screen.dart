import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/food.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../data/cart_data.dart';
import 'cart_screen.dart';
import 'detail_screen.dart';
import 'orders_screen.dart';
import 'admin_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Food> foods = [];
  List<String> categories = ['All'];
  String selectedCategory = 'All';
  String search = '';
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _fetchFoods();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await ApiService.getCategories();
      setState(() => categories = ['All', ...cats]);
    } catch (_) {}
  }

  Future<void> _fetchFoods() async {
    setState(() { isLoading = true; error = null; });
    try {
      final data = await ApiService.getFoods(
        category: selectedCategory == 'All' ? null : selectedCategory,
        search: search.isEmpty ? null : search,
      );
      setState(() { foods = data; isLoading = false; });
    } on ApiException catch (e) {
      setState(() { error = e.message; isLoading = false; });
    } catch (_) {
      setState(() {
        error = 'Could not connect to server.';
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String val) {
    search = val;
    // Small debounce: wait for user to stop typing
    Future.delayed(const Duration(milliseconds: 400), () {
      if (search == val) _fetchFoods();
    });
  }

  Future<void> _logout() async {
    await AuthStorage.clear();
    cartList.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Foodies 🍽️",
                            style: GoogleFonts.playfairDisplay(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        Text("Hi, ${widget.user.name.split(' ').first}!",
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.white38)),
                      ],
                    ),
                  ),
                  _NavIcon(
                    icon: Icons.shopping_bag_outlined,
                    badgeCount: cartItemCount,
                    onTap: () async {
                      await Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const CartScreen()));
                      setState(() {}); // refresh cart badge
                    },
                  ),
                  const SizedBox(width: 10),
                  _NavIcon(
                    icon: Icons.receipt_long_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const OrdersScreen())),
                  ),
                  if (widget.user.isAdmin) ...[
                    const SizedBox(width: 10),
                    _NavIcon(
                      icon: Icons.admin_panel_settings_outlined,
                      onTap: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const AdminScreen()));
                        _fetchFoods();
                      },
                    ),
                  ],
                  const SizedBox(width: 10),
                  _NavIcon(
                    icon: Icons.logout,
                    onTap: _logout,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Search Bar ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 14),
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: "Search dishes...",
                  prefixIcon: Icon(Icons.search, size: 20),
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Category Chips ───────────────────────────────────────
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final cat = categories[i];
                  final selected = cat == selectedCategory;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedCategory = cat);
                      _fetchFoods();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(colors: [
                                Color(0xFFFF6B35),
                                Color(0xFFFFB347)
                              ])
                            : null,
                        color: selected
                            ? null
                            : const Color(0xFF1E1E30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(cat,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : Colors.white54)),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ── Food Grid ────────────────────────────────────────────
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFFFF6B35)))
                  : error != null
                      ? _ErrorState(
                          message: error!, onRetry: _fetchFoods)
                      : foods.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.no_food,
                                      color: Colors.white24,
                                      size: 60),
                                  const SizedBox(height: 12),
                                  Text("No dishes found",
                                      style: GoogleFonts.poppins(
                                          color: Colors.white38)),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              color: const Color(0xFFFF6B35),
                              onRefresh: _fetchFoods,
                              child: GridView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.75,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: foods.length,
                                itemBuilder: (_, i) => _FoodCard(
                                  food: foods[i],
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailScreen(
                                            food: foods[i]),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Food Card ─────────────────────────────────────────────────────────────────

class _FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback onTap;
  const _FoodCard({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20)),
                    child: Image.network(
                      food.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF252538),
                        child: const Icon(Icons.image_not_supported,
                            color: Colors.white24, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(food.category,
                          style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(food.name,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("\$${food.price.toStringAsFixed(2)}",
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFFF6B35))),
                        Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [
                              Color(0xFFFF6B35),
                              Color(0xFFFFB347)
                            ]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error State ───────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, color: Colors.white24, size: 60),
          const SizedBox(height: 12),
          Text(message,
              style: GoogleFonts.poppins(
                  color: Colors.white38, fontSize: 13),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onRetry,
            child: Text("Try Again",
                style: GoogleFonts.poppins(color: const Color(0xFFFF6B35))),
          ),
        ],
      ),
    );
  }
}

// ── Nav Icon ──────────────────────────────────────────────────────────────────

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  const _NavIcon(
      {required this.icon, required this.onTap, this.badgeCount = 0});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          if (badgeCount > 0)
            Positioned(
              right: 0, top: 0,
              child: Container(
                width: 18, height: 18,
                decoration: const BoxDecoration(
                    color: Color(0xFFFF6B35), shape: BoxShape.circle),
                child: Center(
                  child: Text("$badgeCount",
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
