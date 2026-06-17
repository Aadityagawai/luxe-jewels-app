import 'product.dart';

class Order {
  final int id;
  final String? orderNumber;
  final int userId;
  final double totalAmount;
  final double discountAmount;
  final double shippingAmount;
  final double grandTotal;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String shippingAddress;
  final String phone;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    this.orderNumber,
    required this.userId,
    required this.totalAmount,
    this.discountAmount = 0,
    this.shippingAmount = 0,
    this.grandTotal = 0,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.shippingAddress,
    required this.phone,
    this.notes,
    this.createdAt,
    this.shippedAt,
    this.deliveredAt,
    this.cancelledAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? 0,
      orderNumber: json['order_number'],
      userId: json['user_id'] ?? 0,
      totalAmount: _parseDouble(json['total_amount']),
      discountAmount: _parseDouble(json['discount_amount']),
      shippingAmount: _parseDouble(json['shipping_amount']),
      grandTotal: _parseDouble(json['grand_total']),
      status: json['status'] ?? 'pending',
      paymentStatus: json['payment_status'] ?? 'unpaid',
      paymentMethod: json['payment_method'],
      shippingAddress: json['shipping_address'] ?? '',
      phone: json['phone'] ?? '',
      notes: json['notes'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      shippedAt: json['shipped_at'] != null ? DateTime.tryParse(json['shipped_at']) : null,
      deliveredAt: json['delivered_at'] != null ? DateTime.tryParse(json['delivered_at']) : null,
      cancelledAt: json['cancelled_at'] != null ? DateTime.tryParse(json['cancelled_at']) : null,
      items: json['items'] != null 
          ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList() 
          : null,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  String get statusDisplay {
    switch (status) {
      case 'pending': return 'Pending';
      case 'confirmed': return 'Confirmed';
      case 'processing': return 'Processing';
      case 'shipped': return 'Shipped';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }

  bool get canCancel => status == 'pending' || status == 'processing';
}

class OrderItem {
  final int id;
  final int orderId;
  final int productId;
  final String? productName;
  final String? productImage;
  final int quantity;
  final double price;
  final double subtotal;
  final Product? product;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    this.productName,
    this.productImage,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.product,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      productId: json['product_id'] ?? 0,
      productName: json['product_name'],
      productImage: json['product_image'],
      quantity: json['quantity'] ?? 1,
      price: Order._parseDouble(json['price']),
      subtotal: Order._parseDouble(json['subtotal']),
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
    );
  }

  String get imageUrl {
    final img = productImage ?? product?.image;
    if (img == null || img.isEmpty) return '';
    if (img.startsWith('http')) return img;
    return 'https://jewellery.turnkeyinfotech.live/storage/$img';
  }

  String get displayName => productName ?? product?.name ?? 'Product';
}
