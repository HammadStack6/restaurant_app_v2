import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/food.dart';
import '../data/cart_data.dart';

class DetailScreen extends StatelessWidget {
  final Food food;
  const DetailScreen({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Hero Image ──────────────────────────────────────────────
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            child: Image.network(
              food.image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF252538),
                child: const Icon(Icons.image_not_supported,
                    color: Colors.white24, size: 60),
              ),
            ),
          ),

          // ── Back Button ────────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 18),
              ),
            ),
          ),

          // ── Bottom Info Sheet ──────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            top: MediaQuery.of(context).size.height * 0.38,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0F0F1A),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(food.name,
                            style: GoogleFonts.playfairDisplay(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            Color(0xFFFF6B35),
                            Color(0xFFFFB347)
                          ]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "\$${food.price.toStringAsFixed(2)}",
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(food.category,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFFFFB347),
                            fontWeight: FontWeight.w500)),
                  ),

                  const SizedBox(height: 20),

                  Text("Description",
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white60)),
                  const SizedBox(height: 6),
                  Text(food.description,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.6)),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        addToCart(food);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${food.name} added to cart!"),
                            action: SnackBarAction(
                              label: 'View Cart',
                              textColor: const Color(0xFFFF6B35),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_outlined,
                          size: 20),
                      label: const Text("Add to Cart"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
