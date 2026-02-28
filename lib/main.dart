
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/auth_provider.dart';
import 'state/product_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: const DarazApp(),
    ),
  );
}

class DarazApp extends StatelessWidget {
  const DarazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daraz Clone',
      debugShowCheckedModeBanner: false, // hides the red DEBUG banner
      theme: ThemeData(
        // Material 3: Google's latest design system
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35), // Daraz orange
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      // Consumer listens to AuthProvider.
      // If isLoggedIn changes, this rebuilds and navigates accordingly.
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // Show loading while checking stored token
          if (auth.isLoading && !auth.isLoggedIn) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Route based on auth state
          return auth.isLoggedIn ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
