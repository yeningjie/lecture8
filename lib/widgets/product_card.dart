import 'package:flutter/material.dart';

import '../product.dart';

/// 商品卡：只负责显示与上报，不持有任何购物车状态。
/// 状态提升版由父级传入 quantity，Provider 版由父级 watch 后传入。
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.favorite,
    required this.onAdd,
    required this.onRemoveRequest,
    required this.onToggleFavorite,
  });

  final Product product;
  final int quantity;
  final bool favorite;
  final VoidCallback onAdd;
  final VoidCallback onRemoveRequest;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // 单击加购、双击收藏、长按删除：三种手势同挂一张卡片。
        onTap: onAdd,
        onDoubleTap: onToggleFavorite,
        onLongPress: onRemoveRequest,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(product.icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            product.name,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (favorite) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.favorite,
                            key: ValueKey('fav_${product.id}'),
                            size: 18,
                            color: theme.colorScheme.error,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.subtitle} · 单击 +1 / 双击收藏 / 长按删除',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '¥${product.price.toStringAsFixed(0)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Badge(
                    label: Text('$quantity'),
                    isLabelVisible: quantity > 0,
                    child: IconButton.filledTonal(
                      key: ValueKey('add_${product.id}'),
                      tooltip: '加入购物车',
                      onPressed: onAdd,
                      icon: const Icon(Icons.add_shopping_cart),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('x$quantity', style: theme.textTheme.labelMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
