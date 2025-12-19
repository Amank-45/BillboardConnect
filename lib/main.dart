import 'package:billboards/app/splash_screen.dart';
import 'package:billboards/ui/views/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:billboards/ui/views/login/login_screen.dart';
import 'package:billboards/ui/views/signup/signup_screen.dart';
import 'package:billboards/app/app.dart';

import 'feature/screens/my_listings/my_listings_screen.dart';
import 'feature/screens/my_orders/my_orders_screen.dart';
import 'feature/service/notification_service.dart' show NotificationService; // Assuming this file contains other app-wide widgets.

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final notificationService = NotificationService();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization failed: $e');
  }
  await notificationService.initNotifications();
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: Colors.green,
          secondary: Colors.orange,
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/welcome': (context) => WelcomeScreen(), // SignUp Screen
        '/signup': (context) => SignupScreen(), // SignUp Screen
        '/login': (context) => LoginScreen(), // Login Screen
        '/home': (context) => HomeScreen(),
        '/my_listings': (context) => const MyListingsScreen(),
        '/my_orders': (context) => const MyOrdersScreen(),
      },
    );
  }
}
