import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/order.dart';
import '../services/api_service.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<Order> orders = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() { isLoading = true; error = null; });
    try {
      final data = await ApiService.getMyOrders();
      setState(() { orders = data; isLoading = false; });
    } on ApiException catch (e) {
      setState(() { error = e.message; isLoading = false; });
    } catch (_) {
      setState(() {
        error = 'Could not load orders.';
        isLoading = false;
      });
    }
  }

  String _formatDate(DateTime d) {
    final months = ['','Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return "${d.day} ${months[d.month]}, ${d.year}  "
           "${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  Text("My Orders",
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFFFF6B35)))
                  : error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(error!,
                                  style: GoogleFonts.poppins(
                                      color: Colors.white38)),
                              TextButton(
                                onPressed: _fetchOrders,
                                child: Text("Retry",
                                    style: GoogleFonts.poppins(
                                        color: const Color(0xFFFF6B35))),
                              ),
                            ],
                          ),
                        )
                      : orders.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.receipt_long,
                                      color: Colors.white24, size: 70),
                                  const SizedBox(height: 16),
                                  Text("No orders yet",
                                      style: GoogleFonts.poppins(
                                          color: Colors.white38,
                                          fontSize: 15)),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              color: const Color(0xFFFF6B35),
                              onRefresh: _fetchOrders,
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20),
                                itemCount: orders.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final order = orders[i];
                                  return _OrderCard(
                                    order: order,
                                    formatDate: _formatDate,
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final String Function(DateTime) formatDate;
  const _OrderCard({required this.order, required this.formatDate});

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':  return Colors.green;
      case 'preparing':  return Colors.orange;
      case 'cancelled':  return Colors.red;
      default:           return Colors.blueGrey;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'completed':  return Icons.check_circle_outline;
      case 'preparing':  return Icons.kitchen_outlined;
      case 'cancelled':  return Icons.cancel_outlined;
      default:           return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order.status);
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
          // Order header
          Row(
            children: [
              Text("Order #${order.id}",
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_statusIcon(order.status),
                        color: color, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      order.status[0].toUpperCase() +
                          order.status.substring(1),
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: color,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(formatDate(order.createdAt),
              style: GoogleFonts.poppins(
                  fontSize: 11, color: Colors.white38)),
          const SizedBox(height: 12),

          // Items
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text("${item.quantity}×",
                        style: GoogleFonts.poppins(
                            color: const Color(0xFFFF6B35),
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(item.foodName,
                          style: GoogleFonts.poppins(
                              color: Colors.white70, fontSize: 12)),
                    ),
                    Text(
                      "\$${(item.unitPrice * item.quantity).toStringAsFixed(2)}",
                      style: GoogleFonts.poppins(
                          color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              )),

          const Divider(color: Colors.white12, height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total",
                  style: GoogleFonts.poppins(
                      color: Colors.white54, fontSize: 13)),
              Text(
                "\$${order.totalAmount.toStringAsFixed(2)}",
                style: GoogleFonts.poppins(
                    color: const Color(0xFFFF6B35),
                    fontWeight: FontWeight.w700,
                    fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
