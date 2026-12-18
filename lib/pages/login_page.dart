import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../cart_model.dart';

/// 登录页：Form + GlobalKey + TextFormField.validator 三件套。
/// 三条校验规则各占一项：必填、长度、格式（正则）。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _pwdController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _idController.dispose();
    _pwdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // validate() 会逐个调用当前 Form 内所有 FormField 的 validator。
    if (!_formKey.currentState!.validate()) {
      return; // 校验未通过，禁止提交
    }
    final studentId = _idController.text.trim();
    await Navigator.pushNamed(context, '/cart', arguments: studentId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已返回登录页：$studentId 的购物车状态仍然保留')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('登录 · form_cart'),
        actions: [
          // 与购物车页共用同一个 CartModel：跨页角标实时同步。
          Consumer<CartModel>(
            builder: (context, model, _) => Tooltip(
              message: '购物车角标（Provider 跨页共享）',
              child: Center(
                child: Badge(
                  label: Text('${model.totalCount}'),
                  isLabelVisible: model.totalCount > 0,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.shopping_cart_outlined),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('账号登录', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        '校验未通过时不会跳转；错误提示显示在输入框下方。',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _idController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '学号',
                          hintText: '10 位数字',
                          prefixIcon: Icon(Icons.badge_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          // 规则一：必填
                          if (v.isEmpty) return '学号不能为空';
                          // 规则二：长度
                          if (v.length != 10) return '学号应为 10 位';
                          // 规则三：格式（正则）
                          if (!RegExp(r'^\d{10}$').hasMatch(v)) {
                            return '学号只能包含数字';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pwdController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: '密码',
                          hintText: '不少于 6 位',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscure ? '显示密码' : '隐藏密码',
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          final v = value ?? '';
                          if (v.isEmpty) return '密码不能为空';
                          if (v.length < 6) return '密码不少于 6 位';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        key: const Key('login_button'),
                        onPressed: _submit,
                        icon: const Icon(Icons.login),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('登录并进入购物车'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '演示账号：学号 2025106034（10 位数字），密码 123456。\n'
                          '三条校验规则：必填 / 长度 / 格式（正则）。',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
