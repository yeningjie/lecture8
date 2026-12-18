import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_model.dart';
import 'pages/cart_page.dart';
import 'pages/lifted_cart_page.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const FormCartApp());
}

class FormCartApp extends StatelessWidget {
  const FormCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartModel(),
      child: MaterialApp(
        title: 'form_cart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const LoginPage(),
          '/cart': (_) => const CartPage(),
          '/lifted': (_) => const LiftedCartPage(),
        },
      ),
    );
  }
}
