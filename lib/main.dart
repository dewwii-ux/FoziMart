
import 'package:flutter/material.dart';

import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';

import 'pages/user/home_page.dart';
import 'pages/user/detail_product_page.dart';
import 'pages/user/profile_page.dart';

import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiService.loadToken();

  runApp(const FoziMartApp());
}

class FoziMartApp extends StatelessWidget {
  const FoziMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoziMart',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF26865B),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F3),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF26865B),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),

      initialRoute: ApiService.token != null
          ? '/home'
          : '/login',

      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/detail': (context) => const DetailProductPage(),
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}
