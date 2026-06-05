import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/cart_data.dart';
import '../services/api_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _placing = false;

  void _removeItem(int index) {
    setState(() {
      if (cartList[index].quantity > 1) {
        cartList[index].quantity--;
      } else {
        cartList.removeAt(index);
      }
    });
  }

  void _addItem(int index) {
    setState(() => cartList[index].quantity++);
  }

  Future<void> _confirmOrder() async {
    if (cartList.isEmpty) return;

    setState(() => _placing = true);

    try {
      final items = cartList
          .map((f) => {'food_id': f.id, 'quantity': f.quantity})
          .toList();

      await ApiService.placeOrder(items);

      setState(() => cartList.clear());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🎉 Order placed successfully!")),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not place order. Try again.")),
      );
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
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
                  Text("My Cart",
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const Spacer(),
                  Text(
                    "${cartItemCount} item${cartItemCount == 1 ? '' : 's'}",
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.white38),
                  ),
                ],
              ),
            ),

            // ── Cart Items ───────────────────────────────────────────
            Expanded(
              child: cartList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              color: Colors.white24, size: 70),
                          const SizedBox(height: 16),
                          Text("Your cart is empty",
                              style: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 15)),
                          Text("Add something delicious!",
                              style: GoogleFonts.poppins(
                                  color: Colors.white24, fontSize: 12)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: cartList.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final item = cartList[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  item.image,
                                  width: 64, height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 64, height: 64,
                                    color: const Color(0xFF252538),
                                    child: const Icon(Icons.fastfood,
                                        color: Colors.white24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name,
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                            fontSize: 14)),
                                    Text(
                                      "\$${(item.price * item.quantity).toStringAsFixed(2)}",
                                      style: GoogleFonts.poppins(
                                          color: const Color(0xFFFF6B35),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              // Quantity controls
                              Row(
                                children: [
                                  _QtyButton(
                                    icon: Icons.remove,
                                    onTap: () => _removeItem(i),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    child: Text("${item.quantity}",
                                        style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15)),
                                  ),
                                  _QtyButton(
                                    icon: Icons.add,
                                    onTap: () => _addItem(i),
                                    accent: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            // ── Order Summary ────────────────────────────────────────
            if (cartList.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _SummaryRow(label: "Subtotal",
                        value: "\$${cartTotal.toStringAsFixed(2)}"),
                    const SizedBox(height: 6),
                    _SummaryRow(label: "Delivery",
                        value: "Free", accent: true),
                    const Divider(color: Colors.white12, height: 24),
                    _SummaryRow(label: "Total",
                        value: "\$${cartTotal.toStringAsFixed(2)}",
                        bold: true),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _placing ? null : _confirmOrder,
                        child: _placing
                            ? const SizedBox(
                                height: 20, width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2))
                            : const Text("Place Order"),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;
  const _QtyButton(
      {required this.icon, required this.onTap, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          color: accent
              ? const Color(0xFFFF6B35).withOpacity(0.2)
              : const Color(0xFF252538),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon,
            size: 16,
            color: accent ? const Color(0xFFFF6B35) : Colors.white54),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold, accent;
  const _SummaryRow(
      {required this.label,
      required this.value,
      this.bold = false,
      this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                color: bold ? Colors.white : Colors.white54,
                fontSize: bold ? 15 : 13,
                fontWeight:
                    bold ? FontWeight.w700 : FontWeight.normal)),
        Text(value,
            style: GoogleFonts.poppins(
                color: accent || bold
                    ? const Color(0xFFFF6B35)
                    : Colors.white,
                fontSize: bold ? 17 : 13,
                fontWeight:
                    bold ? FontWeight.w800 : FontWeight.normal)),
      ],
    );
  }
}
