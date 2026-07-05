import 'package:flutter/material.dart';
import 'login_screen.dart';

void main() {
  runApp(const StoreCalcApp());
}

class StoreCalcApp extends StatelessWidget {
  const StoreCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حساب الستائر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
