import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'pages/dashboard/map_page.dart';
import 'pages/auth/step.dart';
import 'pages/auth/login_page.dart';
import 'layouts/dashboard_layout.dart';
import 'constants/navigator_key.dart';
import 'services/api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  

  
  // Initialize API service
  ApiService.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Check',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.dark,
      home: const SplashPage(),
      routes: {
        '/steps': (context) => const StepPage(),
        '/login': (context) => const LoginPage(),
        '/map': (context) => const MapPage(),
        '/dashboard': (context) => const DashboardLayout(),
      },
    );
  }
}
