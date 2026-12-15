class OrderLine {
  final String title;
  final double price;
  final int quantity;

  const OrderLine({
    required this.title,
    required this.price,
    required this.quantity,
  });
  double get total => price * quantity;
  Map<String, dynamic> toJson() => {
    'title': title,
    'price': price,
    'quantity': quantity,
  };
  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    quantity: json['quantity'] as int,
  );
}

class ShopOrder {
  final String id;
  final DateTime date;
  final String customer;
  final String phone;
  final String address;
  final List<OrderLine> lines;
  const ShopOrder({
    required this.id,
    required this.date,
    required this.customer,
    required this.phone,
    required this.address,
    required this.lines,
  });
  double get total => lines.fold(0, (sum, line) => sum + line.total);
  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'customer': customer,
    'phone': phone,
    'address': address,
    'lines': lines.map((line) => line.toJson()).toList(),
  };
  factory ShopOrder.fromJson(Map<String, dynamic> json) => ShopOrder(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    customer: json['customer'] as String,
    phone: json['phone'] as String,
    address: json['address'] as String,
    lines: (json['lines'] as List)
        .map((line) => OrderLine.fromJson(line as Map<String, dynamic>))
        .toList(),
  );
}
