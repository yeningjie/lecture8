import 'package:flutter/material.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final double price;
  final IconData icon;
}

const List<Product> kProducts = [
  Product(
    id: 'p1',
    name: '《Flutter 实战》',
    subtitle: '第 8 课案例用书',
    price: 89,
    icon: Icons.menu_book,
  ),
  Product(
    id: 'p2',
    name: '机械键盘',
    subtitle: '青轴 · 87 键',
    price: 399,
    icon: Icons.keyboard,
  ),
  Product(
    id: 'p3',
    name: '降噪耳机',
    subtitle: '头戴式 · 蓝牙 5.3',
    price: 699,
    icon: Icons.headphones,
  ),
  Product(
    id: 'p4',
    name: '保温杯',
    subtitle: '500ml · 316 不锈钢',
    price: 59,
    icon: Icons.local_cafe,
  ),
];
