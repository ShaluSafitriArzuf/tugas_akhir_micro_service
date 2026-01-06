import 'package:flutter/material.dart';
import 'package:tugas_akhir_micro/view/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ⬅️ HILANGKAN DEBUG
      title: 'Tugas Akhir Microservice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown, // biar konsisten coklat
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
