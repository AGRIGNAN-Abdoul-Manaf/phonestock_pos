import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  double discount;
  double? customPrice;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.discount = 0,
    this.customPrice,
  });

  double get unitPrice => customPrice ?? product.sellingPrice;
  
  double get subtotal => unitPrice * quantity;
  
  double get discountAmount => (subtotal * discount) / 100;
  
  double get taxAmount {
    final afterDiscount = subtotal - discountAmount;
    return afterDiscount * (product.taxRate / 100);
  }
  
  double get total => subtotal - discountAmount + taxAmount;

  CartItem copyWith({
    Product? product,
    int? quantity,
    double? discount,
    double? customPrice,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      discount: discount ?? this.discount,
      customPrice: customPrice ?? this.customPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': product.id,
      'quantity': quantity,
      'discount': discount,
      'unit_price': unitPrice,
    };
  }
}