class OrderItem {
  final int foodId;
  final String foodName;
  final int quantity;
  final double unitPrice;
  final String image;

  OrderItem({
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.unitPrice,
    required this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      foodId: json['food_id'],
      foodName: json['food_name'],
      quantity: json['quantity'],
      unitPrice: double.parse(json['unit_price'].toString()),
      image: json['image'] ?? '',
    );
  }
}

class Order {
  final int id;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItem> items;
  // Admin view extras
  final String? userName;
  final String? userEmail;

  Order({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items,
    this.userName,
    this.userEmail,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    List<OrderItem> items = [];
    if (rawItems != null) {
      if (rawItems is List) {
        items = rawItems.map((i) => OrderItem.fromJson(i)).toList();
      }
    }
    return Order(
      id: json['id'],
      totalAmount: double.parse(json['total_amount'].toString()),
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      items: items,
      userName: json['user_name'],
      userEmail: json['user_email'],
    );
  }
}

class OrderStats {
  final int totalOrders;
  final double totalRevenue;
  final int pending;
  final int preparing;
  final int completed;
  final int cancelled;

  OrderStats({
    required this.totalOrders,
    required this.totalRevenue,
    required this.pending,
    required this.preparing,
    required this.completed,
    required this.cancelled,
  });

  factory OrderStats.fromJson(Map<String, dynamic> json) {
    return OrderStats(
      totalOrders: int.parse(json['total_orders'].toString()),
      totalRevenue: double.parse((json['total_revenue'] ?? '0').toString()),
      pending: int.parse(json['pending'].toString()),
      preparing: int.parse(json['preparing'].toString()),
      completed: int.parse(json['completed'].toString()),
      cancelled: int.parse(json['cancelled'].toString()),
    );
  }
}
