import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../cart_model.dart';
import '../product.dart';
import '../widgets/product_card.dart';

/// Provider 版购物车：
/// - 商品卡用 Consumer/watch 订阅数量与收藏；
/// - 底部汇总条默认 watch，可切换成 read 做“不更新”的故意实验；
/// - AppBar 角标与登录页共用同一个 CartModel 实例，验证跨页共享。
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _useReadInSummary = false;
  int? _frozenCount;
  double? _frozenPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studentId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物车 · Provider'),
        actions: [
          const _CartBadge(),
          IconButton(
            tooltip: '清空购物车',
            onPressed: () {
              context.read<CartModel>().clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已清空购物车')),
              );
            },
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: '状态提升版对比',
            onPressed: () => Navigator.pushNamed(context, '/lifted'),
            icon: const Icon(Icons.compare_arrows),
          ),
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
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SwitchListTile(
              key: const Key('read_experiment'),
              value: _useReadInSummary,
              onChanged: (value) {
                setState(() {
                  _useReadInSummary = value;
                  if (value) {
                    // read 只在切换那一刻读一次：把当前值冻结下来做对照。
                    final model = context.read<CartModel>();
                    _frozenCount = model.totalCount;
                    _frozenPrice = model.totalPrice;
                  }
                });
              },
              title: const Text('故意实验：底部汇总条改用 read()'),
              subtitle: Text(
                _useReadInSummary
                    ? '当前用 read：加购后商品卡与角标会变，底部条停在切换那一刻。'
                    : '当前用 watch：任何数量变化，底部条立即重建。',
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'Provider：ChangeNotifierProvider 注入顶层，商品卡 watch，加购按钮 read。',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final product in kProducts) _ProductRow(product: product),
              ],
            ),
          ),
          _SummaryBar(
            useRead: _useReadInSummary,
            frozenCount: _frozenCount,
            frozenPrice: _frozenPrice,
          ),
        ],
      ),
    );
  }
}

/// 每一项单独订阅：只有数量变化的卡片重建，而不是整页重建。
class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CartModel>();
    return ProductCard(
      product: product,
      quantity: model.quantityOf(product.id),
      favorite: model.isFavorite(product.id),
      onAdd: () => context.read<CartModel>().add(product.id),
      onToggleFavorite: () =>
          context.read<CartModel>().toggleFavorite(product.id),
      onRemoveRequest: () => _confirmRemove(context, product),
    );
  }

  Future<void> _confirmRemove(BuildContext context, Product product) async {
    final model = context.read<CartModel>();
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
      model.removeAll(product.id);
    }
  }
}

class _CartBadge extends StatelessWidget {
  const _CartBadge();

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartModel>().totalCount;
    return Center(
      child: Badge(
        label: Text('$count'),
        isLabelVisible: count > 0,
        child: const Padding(
          padding: EdgeInsets.all(8),
          child: Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.useRead,
    this.frozenCount,
    this.frozenPrice,
  });

  final bool useRead;
  final int? frozenCount;
  final double? frozenPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // watch：订阅变化；read：只读一次，不订阅——这就是故意实验的差异点。
    final live = useRead ? null : context.watch<CartModel>();
    final count = useRead ? (frozenCount ?? 0) : live!.totalCount;
    final price = useRead ? (frozenPrice ?? 0) : live!.totalPrice;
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
                    useRead ? '底部汇总条（read：不订阅）' : '底部汇总条（watch：订阅）',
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
