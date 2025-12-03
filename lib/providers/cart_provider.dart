import 'package:flutter/material.dart';
import '../models/product.dart';

/// Representa un producto en el carrito junto con su cantidad
class CartItem {
  final Product product;
  int qty;
  CartItem({required this.product, this.qty = 1});
}

/// Provider para manejar el carrito de compras
class CartProvider extends ChangeNotifier {
  // Usamos Map<int, CartItem> como almacenamiento interno.
  // La clave es product.id cuando exista, si no existe usamos product.hashCode.
  final Map<int, CartItem> _items = {};

  // Genera una clave entera estable para un producto
  int _keyForProduct(Product p) => p.id ?? p.hashCode;

  /// Retorna todos los items en el carrito
  List<CartItem> get items => _items.values.toList();

  /// Añade un producto al carrito (método principal)
  void add(Product p) {
    final key = _keyForProduct(p);
    if (_items.containsKey(key)) {
      _items[key]!.qty += 1;
    } else {
      _items[key] = CartItem(product: p, qty: 1);
    }
    notifyListeners();
  }

  /// Alias para compatibilidad con versiones anteriores
  void addToCart(Product p) => add(p);

  /// Elimina un producto por su id (si existe), o por hash si id es null
  void removeByProduct(Product p) {
    final key = _keyForProduct(p);
    _items.remove(key);
    notifyListeners();
  }

  /// Elimina por clave (espera product.id original)
  void remove(int productKey) {
    _items.remove(productKey);
    notifyListeners();
  }

  /// Actualiza la cantidad de un producto en el carrito
  void updateQtyByProduct(Product p, int qty) {
    final key = _keyForProduct(p);
    updateQty(key, qty);
  }

  /// Actualiza por clave (usado por UI donde se conoce el id/key)
  void updateQty(int productKey, int qty) {
    if (_items.containsKey(productKey)) {
      if (qty <= 0) {
        _items.remove(productKey);
      } else {
        _items[productKey]!.qty = qty;
      }
      notifyListeners();
    }
  }

  /// Retorna el total del carrito
  double get total {
    double t = 0.0;
    _items.forEach((_, item) {
      t += item.product.price * item.qty;
    });
    return t;
  }

  /// Limpia todo el carrito
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
