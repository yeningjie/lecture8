import 'package:flutter/material.dart';

import '../product.dart';
import '../widgets/product_card.dart';

/// 状态提升版购物车：数量与收藏都在本页 State 里，
/// 商品卡与底部汇总条通过“构造入参 + 回调上报”共享同一份状态。
class LiftedCartPage extends StatefulWidget {
  const LiftedCartPage({super.key});

  @override
  State<LiftedCartPage> createState() => _LiftedCartPageState();
}

class _LiftedCartPageState extends State<LiftedCartPage> {
  final Map<String, int> _quantity = {};
  final Set<String> _favorites = {};

  int _quantityOf(String id) => _quantity[id] ?? 0;

  int get _totalCount =>
      _quantity.values.fold(0, (sum, value) => sum + value);

  double get _totalPrice => _quantity.entries.fold(
    0,
    (sum, entry) => sum + entry.value * _priceOf(entry.key),
  );

  double _priceOf(String id) =>
      kProducts.firstWhere((product) => product.id == id).price;

  void _add(Product product) {
    setState(() => _quantity[product.id] = _quantityOf(product.id) + 1);
  }

  void _toggleFavorite(Product product) {
    setState(() {
      if (!_favorites.add(product.id)) {
        _favorites.remove(product.id);
      }
    });
  }

  Future<void> _confirmRemove(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除该商品？'),
        content: Text('长按删除会清空「${product.name}」的全部数量。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _quantity.remove(product.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studentId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物车 · 状态提升版'),
        actions: [
          Center(
            child: Badge(
              label: Text('$_totalCount'),
              isLabelVisible: _totalCount > 0,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (studentId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '登录学号：$studentId（命名路由 arguments 传入）',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '状态提升：数量与收藏都在页面 State，商品卡只收数量、只发回调。',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final product in kProducts)
                  ProductCard(
                    product: product,
                    quantity: _quantityOf(product.id),
                    favorite: _favorites.contains(product.id),
                    onAdd: () => _add(product),
                    onRemoveRequest: () => _confirmRemove(product),
                    onToggleFavorite: () => _toggleFavorite(product),
                  ),
              ],
            ),
          ),
          _SummaryBar(count: _totalCount, price: _totalPrice, lifted: true),
        ],
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.count,
    required this.price,
    required this.lifted,
  });

  final int count;
  final double price;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lifted ? '底部汇总条（父级 State 传值）' : '底部汇总条',
                    style: theme.textTheme.labelSmall,
                  ),
                  Text(
                    '共 $count 件 · 合计 ¥${price.toStringAsFixed(0)}',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: count == 0
                  ? null
                  : () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('已结算 $count 件商品')),
                    ),
              child: const Text('结算'),
            ),
          ],
        ),
      ),
    );
  }
}
