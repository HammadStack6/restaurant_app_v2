import '../models/food.dart';

// Global cart list — holds Food objects with quantity
List<Food> cartList = [];

// Add to cart: if item exists, increment quantity
void addToCart(Food food) {
  final existing = cartList.where((f) => f.id == food.id);
  if (existing.isNotEmpty) {
    existing.first.quantity++;
  } else {
    cartList.add(Food(
      id: food.id,
      name: food.name,
      price: food.price,
      description: food.description,
      category: food.category,
      image: food.image,
      quantity: 1,
    ));
  }
}

int get cartItemCount => cartList.fold(0, (sum, f) => sum + f.quantity);

double get cartTotal =>
    cartList.fold(0, (sum, f) => sum + f.price * f.quantity);
