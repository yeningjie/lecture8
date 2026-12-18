import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'pages/placeholder_cart_page.dart';

void main() {
  runApp(const FormCartApp());
}

class FormCartApp extends StatelessWidget {
  const FormCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'form_cart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const LoginPage(),
        '/cart': (_) => const PlaceholderCartPage(),
      },
    );
  }
}
