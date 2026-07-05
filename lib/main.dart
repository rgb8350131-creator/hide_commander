import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 🌟 新增
import 'pages/home_page.dart';
import 'providers/dunjia_provider.dart'; // 🌟 新增

void main() {
  runApp(
    ChangeNotifierProvider( // 🌟 新增：提供 Provider
      create: (context) => DunjiaProvider()..init(), //  初始化並載入數據
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '神雷遁甲',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}