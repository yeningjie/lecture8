import 'package:flutter/foundation.dart';

import 'product.dart';

/// 全局购物车模型：ChangeNotifier + notifyListeners 是 Provider 三件套的核心。
/// 数量、收藏、合计都只在这里维护一份，登录页与购物车页共用同一个实例。
class CartModel extends ChangeNotifier {
  final Map<String, int> _quantity = {};
  final Set<String> _favorites = {};

  int quantityOf(String id) => _quantity[id] ?? 0;

  bool isFavorite(String id) => _favorites.contains(id);

  int get totalCount => _quantity.values.fold(0, (sum, value) => sum + value);

  double get totalPrice => _quantity.entries.fold(
    0,
    (sum, entry) => sum + entry.value * _priceOf(entry.key),
  );

  double _priceOf(String id) =>
      kProducts.firstWhere((product) => product.id == id).price;

  void add(String id) {
    _quantity[id] = quantityOf(id) + 1;
    notifyListeners(); // 数据变了必须广播，watch 的人才会重建
  }

  void removeAll(String id) {
    if (_quantity.remove(id) != null) {
      notifyListeners();
    }
  }

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) {
      _favorites.remove(id);
    }
    notifyListeners();
  }

  void clear() {
    _quantity.clear();
    notifyListeners();
  }
}
