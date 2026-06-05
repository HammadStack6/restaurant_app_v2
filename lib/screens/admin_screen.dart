import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food.dart';
import '../models/order.dart';
import '../services/api_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // ── Menu tab state ──────────────────────────────────────────
  List<Food> foods = [];
  bool foodsLoading = true;

  // ── Orders tab state ────────────────────────────────────────
  List<Order> orders = [];
  bool ordersLoading = true;
  OrderStats? stats;
  String selectedStatusFilter = 'All';
  final List<String> statusFilters = [
    'All', 'pending', 'preparing', 'completed', 'cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() { if (!_tabs.indexIsChanging) setState(() {}); });
    _fetchFoods();
    _fetchOrders();
    _fetchStats();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // ── Data fetchers ────────────────────────────────────────────

  Future<void> _fetchFoods() async {
    setState(() => foodsLoading = true);
    try {
      final data = await ApiService.getFoods();
      setState(() { foods = data; foodsLoading = false; });
    } catch (_) {
      setState(() => foodsLoading = false);
    }
  }

  Future<void> _fetchOrders() async {
    setState(() => ordersLoading = true);
    try {
      final data = await ApiService.getAllOrders(
        status: selectedStatusFilter == 'All' ? null : selectedStatusFilter,
      );
      setState(() { orders = data; ordersLoading = false; });
    } catch (_) {
      setState(() => ordersLoading = false);
    }
  }

  Future<void> _fetchStats() async {
    try {
      final s = await ApiService.getOrderStats();
      setState(() => stats = s);
    } catch (_) {}
  }

  // ── Add Food dialog ──────────────────────────────────────────

  void _showAddFoodDialog({Food? existing}) {
    final nameCtrl  = TextEditingController(text: existing?.name);
    final priceCtrl = TextEditingController(
        text: existing?.price.toString());
    final descCtrl  = TextEditingController(text: existing?.description);
    final catCtrl   = TextEditingController(text: existing?.category);
    final urlCtrl   = TextEditingController(text: existing?.image);
    File? pickedFile;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  existing == null ? "Add New Dish" : "Edit Dish",
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
                const SizedBox(height: 20),

                // Image picker section
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1024,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      setSheet(() => pickedFile = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: const Color(0xFF252538),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFFFF6B35).withOpacity(0.4),
                          width: 1.5),
                    ),
                    child: pickedFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(pickedFile!,
                                fit: BoxFit.cover,
                                width: double.infinity),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_photo_alternate_outlined,
                                  color: Color(0xFFFF6B35), size: 36),
                              const SizedBox(height: 8),
                              Text("Tap to pick from gallery",
                                  style: GoogleFonts.poppins(
                                      color: Colors.white54,
                                      fontSize: 13)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),

                // OR image URL
                _SheetField(ctrl: urlCtrl, label: "Or paste image URL",
                    icon: Icons.link),
                const SizedBox(height: 12),
                _SheetField(ctrl: nameCtrl, label: "Dish Name",
                    icon: Icons.restaurant),
                const SizedBox(height: 12),
                _SheetField(ctrl: priceCtrl, label: "Price (\$)",
                    icon: Icons.attach_money,
                    type: TextInputType.number),
                const SizedBox(height: 12),
                _SheetField(ctrl: descCtrl, label: "Description",
                    icon: Icons.notes),
                const SizedBox(height: 12),
                _SheetField(ctrl: catCtrl, label: "Category",
                    icon: Icons.category),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            setSheet(() => saving = true);
                            try {
                              final name  = nameCtrl.text.trim();
                              final price = double.tryParse(
                                      priceCtrl.text.trim()) ?? 0;
                              final desc  = descCtrl.text.trim();
                              final cat   = catCtrl.text.trim();
                              final url   = urlCtrl.text.trim();

                              if (existing == null) {
                                await ApiService.addFood(
                                  name: name,
                                  price: price,
                                  description: desc,
                                  category: cat,
                                  imageFile: pickedFile,
                                  imageUrl: url.isNotEmpty ? url : null,
                                );
                              } else {
                                await ApiService.updateFood(
                                  existing.id,
                                  name: name,
                                  price: price,
                                  description: desc,
                                  category: cat,
                                  imageFile: pickedFile,
                                  imageUrl: url.isNotEmpty ? url : null,
                                );
                              }

                              if (ctx.mounted) Navigator.pop(ctx);
                              _fetchFoods();
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            } finally {
                              setSheet(() => saving = false);
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            height: 20, width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(existing == null
                            ? "Add Dish"
                            : "Save Changes"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Delete food ──────────────────────────────────────────────

  Future<void> _deleteFood(Food food) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Text("Delete ${food.name}?",
            style: GoogleFonts.poppins(color: Colors.white)),
        content: Text("This cannot be undone.",
            style: GoogleFonts.poppins(color: Colors.white54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel",
                style: GoogleFonts.poppins(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Delete",
                style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ApiService.deleteFood(food.id);
      _fetchFoods();
    }
  }

  // ── Update order status ──────────────────────────────────────

  void _showStatusPicker(Order order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Update Order #${order.id}",
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
            const SizedBox(height: 16),
            ...['pending', 'preparing', 'completed', 'cancelled']
                .map((s) => _StatusTile(
                      status: s,
                      current: order.status == s,
                      onTap: () async {
                        Navigator.pop(context);
                        try {
                          await ApiService.updateOrderStatus(
                              order.id, s);
                          _fetchOrders();
                          _fetchStats();
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                    )),
          ],
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text("Admin Panel",
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ],
              ),
            ),

            // ── Stats Bar (always visible) ────────────────────────────
            if (stats != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    _StatChip(label: "Total",
                        value: "${stats!.totalOrders}",
                        color: Colors.white),
                    const SizedBox(width: 8),
                    _StatChip(label: "Pending",
                        value: "${stats!.pending}",
                        color: Colors.blueGrey),
                    const SizedBox(width: 8),
                    _StatChip(label: "Active",
                        value: "${stats!.preparing}",
                        color: Colors.orange),
                    const SizedBox(width: 8),
                    _StatChip(label: "Done",
                        value: "${stats!.completed}",
                        color: Colors.green),
                    const SizedBox(width: 8),
                    _StatChip(
                      label: "Revenue",
                      value: "\$${stats!.totalRevenue.toStringAsFixed(0)}",
                      color: const Color(0xFFFF6B35),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // ── Tabs ─────────────────────────────────────────────────
            TabBar(
              controller: _tabs,
              indicatorColor: const Color(0xFFFF6B35),
              indicatorWeight: 3,
              labelColor: const Color(0xFFFF6B35),
              unselectedLabelColor: Colors.white38,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600,
                  fontSize: 13),
              tabs: const [
                Tab(text: "Menu"),
                Tab(text: "Orders"),
                Tab(text: "Analytics"),
              ],
            ),

            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _MenuTab(
                    foods: foods,
                    isLoading: foodsLoading,
                    onAdd: () => _showAddFoodDialog(),
                    onEdit: (f) => _showAddFoodDialog(existing: f),
                    onDelete: _deleteFood,
                  ),
                  _OrdersTab(
                    orders: orders,
                    isLoading: ordersLoading,
                    selectedFilter: selectedStatusFilter,
                    filters: statusFilters,
                    onFilterChanged: (s) {
                      setState(() => selectedStatusFilter = s);
                      _fetchOrders();
                    },
                    onStatusTap: _showStatusPicker,
                    onRefresh: _fetchOrders,
                  ),
                  _AnalyticsTab(stats: stats),
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: _tabs.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showAddFoodDialog(),
              backgroundColor: const Color(0xFFFF6B35),
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text("Add Dish",
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ── Tab: Menu ─────────────────────────────────────────────────────────────────

class _MenuTab extends StatelessWidget {
  final List<Food> foods;
  final bool isLoading;
  final VoidCallback onAdd;
  final void Function(Food) onEdit;
  final void Function(Food) onDelete;

  const _MenuTab({
    required this.foods,
    required this.isLoading,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6B35)));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final f = foods[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  f.image,
                  width: 62, height: 62, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 62, height: 62,
                    color: const Color(0xFF252538),
                    child: const Icon(Icons.fastfood,
                        color: Colors.white24),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.name,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 13)),
                    Row(children: [
                      Text("\$${f.price.toStringAsFixed(2)}",
                          style: GoogleFonts.poppins(
                              color: const Color(0xFFFF6B35),
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                      const SizedBox(width: 8),
                      Text("· ${f.category}",
                          style: GoogleFonts.poppins(
                              color: Colors.white38, fontSize: 11)),
                    ]),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: Colors.white54, size: 20),
                onPressed: () => onEdit(f),
              ),
              GestureDetector(
                onTap: () => onDelete(f),
                child: Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 18),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Tab: Orders ───────────────────────────────────────────────────────────────

class _OrdersTab extends StatelessWidget {
  final List<Order> orders;
  final bool isLoading;
  final String selectedFilter;
  final List<String> filters;
  final void Function(String) onFilterChanged;
  final void Function(Order) onStatusTap;
  final Future<void> Function() onRefresh;

  const _OrdersTab({
    required this.orders,
    required this.isLoading,
    required this.selectedFilter,
    required this.filters,
    required this.onFilterChanged,
    required this.onStatusTap,
    required this.onRefresh,
  });

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':  return Colors.green;
      case 'preparing':  return Colors.orange;
      case 'cancelled':  return Colors.red;
      default:           return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter chips
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final f = filters[i];
              final selected = f == selectedFilter;
              return GestureDetector(
                onTap: () => onFilterChanged(f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(colors: [
                            Color(0xFFFF6B35),
                            Color(0xFFFFB347)
                          ])
                        : null,
                    color: selected ? null : const Color(0xFF1E1E30),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    f[0].toUpperCase() + f.substring(1),
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? Colors.white
                            : Colors.white54),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFFFF6B35)))
              : orders.isEmpty
                  ? Center(
                      child: Text("No orders",
                          style: GoogleFonts.poppins(
                              color: Colors.white38)))
                  : RefreshIndicator(
                      color: const Color(0xFFFF6B35),
                      onRefresh: onRefresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                            20, 8, 20, 20),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final o = orders[i];
                          final color = _statusColor(o.status);
                          return GestureDetector(
                            onTap: () => onStatusTap(o),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A2E),
                                borderRadius:
                                    BorderRadius.circular(16),
                                border: Border.all(
                                    color: color.withOpacity(0.25),
                                    width: 1),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "Order #${o.id}",
                                        style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontWeight:
                                                FontWeight.w700,
                                            fontSize: 13),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        o.userName ?? '',
                                        style: GoogleFonts.poppins(
                                            color: Colors.white54,
                                            fontSize: 11),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4),
                                        decoration: BoxDecoration(
                                          color: color
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  8),
                                        ),
                                        child: Text(
                                          o.status[0].toUpperCase() +
                                              o.status.substring(1),
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: color,
                                              fontWeight:
                                                  FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    o.items
                                        .map((i) =>
                                            "${i.quantity}× ${i.foodName}")
                                        .join(', '),
                                    style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        "\$${o.totalAmount.toStringAsFixed(2)}",
                                        style: GoogleFonts.poppins(
                                            color: const Color(
                                                0xFFFF6B35),
                                            fontWeight:
                                                FontWeight.w700,
                                            fontSize: 14),
                                      ),
                                      const Spacer(),
                                      Text(
                                        "Tap to update status",
                                        style: GoogleFonts.poppins(
                                            color: Colors.white24,
                                            fontSize: 10),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                          Icons.chevron_right,
                                          color: Colors.white24,
                                          size: 16),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

// ── Tab: Analytics ────────────────────────────────────────────────────────────

class _AnalyticsTab extends StatelessWidget {
  final OrderStats? stats;
  const _AnalyticsTab({this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats == null) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6B35)));
    }
    final s = stats!;
    final total = s.totalOrders == 0 ? 1 : s.totalOrders;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text("Overview",
              style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(height: 16),

          // Revenue card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFFFB347)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Revenue",
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 13)),
                Text("\$${s.totalRevenue.toStringAsFixed(2)}",
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                Text("from ${s.totalOrders} orders",
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Status breakdown
          Row(children: [
            Expanded(
              child: _AnalyticsCard(
                  label: "Pending",
                  value: "${s.pending}",
                  pct: s.pending / total,
                  color: Colors.blueGrey),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnalyticsCard(
                  label: "Preparing",
                  value: "${s.preparing}",
                  pct: s.preparing / total,
                  color: Colors.orange),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: _AnalyticsCard(
                  label: "Completed",
                  value: "${s.completed}",
                  pct: s.completed / total,
                  color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnalyticsCard(
                  label: "Cancelled",
                  value: "${s.cancelled}",
                  pct: s.cancelled / total,
                  color: Colors.red),
            ),
          ]),
        ],
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String label, value;
  final double pct;
  final Color color;
  const _AnalyticsCard(
      {required this.label,
      required this.value,
      required this.pct,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: GoogleFonts.poppins(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.w800)),
          Text(label,
              style: GoogleFonts.poppins(
                  color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small helpers ─────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.poppins(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
            Text(label,
                style: GoogleFonts.poppins(
                    color: Colors.white38, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType type;
  const _SheetField({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.type = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String status;
  final bool current;
  final VoidCallback onTap;
  const _StatusTile(
      {required this.status,
      required this.current,
      required this.onTap});

  Color _color() {
    switch (status) {
      case 'completed':  return Colors.green;
      case 'preparing':  return Colors.orange;
      case 'cancelled':  return Colors.red;
      default:           return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          current ? Icons.radio_button_checked : Icons.radio_button_off,
          color: color, size: 18,
        ),
      ),
      title: Text(
        status[0].toUpperCase() + status.substring(1),
        style: GoogleFonts.poppins(
            color: current ? color : Colors.white70,
            fontWeight:
                current ? FontWeight.w700 : FontWeight.normal),
      ),
    );
  }
}
