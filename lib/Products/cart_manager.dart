import 'package:flutter/material.dart';
import 'Product_model.dart';

class CartManager {
  static final ValueNotifier<List<Product>> items = ValueNotifier<List<Product>>([]);

  static void addToCart(Product product) {
    if (!isInCart(product)) {
      items.value = [...items.value, product];
    }
  }

  static void removeFromCart(Product product) {
    items.value = items.value.where((p) => p.id != product.id).toList();
  }

  static bool isInCart(Product product) {
    return items.value.any((p) => p.id == product.id);
  }

  static int get count => items.value.length;
}
