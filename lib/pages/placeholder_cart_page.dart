import 'package:flutter/material.dart';

/// 步骤一的临时页：验证登录校验通过后能带着学号完成命名路由跳转。
/// 步骤二会替换为“状态提升版”购物车，步骤三再接入 Provider。
class PlaceholderCartPage extends StatelessWidget {
  const PlaceholderCartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final studentId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(title: const Text('购物车')),
      body: Center(child: Text('登录成功：$studentId')),
    );
  }
}
