import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/product_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/product.dart';

void main() {
  runApp(const EcommerceApp());
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Commerce App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.indigo,
        primaryColor: const Color(0xFF4F46E5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          primary: const Color(0xFF4F46E5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        fontFamily: 'Roboto',
      ),
      builder: (context, child) {
        return WebFrameWrapper(child: child ?? const SizedBox());
      },
      initialRoute: '/',
      onGenerateInitialRoutes: (initialRoute) => [
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const _StartupScreen(),
        ),
      ],
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const LoginScreen());
          case '/home':
            final email = settings.arguments as String? ?? 'Guest User';
            return MaterialPageRoute<void>(settings: settings, builder: (_) => HomeScreen(userEmail: email));
          case '/payment':
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const PaymentScreen());
          case '/admin':
            final email = settings.arguments as String? ?? 'admin@example.com';
            return MaterialPageRoute<void>(settings: settings, builder: (_) => AdminDashboardScreen(adminEmail: email));
          case '/product':
            final args = settings.arguments as ProductRouteArguments;
            return MaterialPageRoute<void>(settings: settings, builder: (_) => ProductDetailScreen(product: args.product, onAddToCart: args.onAddToCart));
          default:
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const LoginScreen());
        }
      },
    );
  }
}

class ProductRouteArguments {
  const ProductRouteArguments(this.product, this.onAddToCart);
  final Product product;
  final Function(Product product, int quantity)? onAddToCart;
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: SharedPreferences.getInstance().then((prefs) => prefs.getString('active_session')),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final email = snapshot.data;
      return email == null || email.isEmpty ? const LoginScreen() : HomeScreen(userEmail: email);
    },
  );
}

class WebFrameWrapper extends StatelessWidget {
  final Widget child;

  const WebFrameWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If running on web or wide screen (laptop/desktop browser), frame it as a mobile app
        if (kIsWeb && constraints.maxWidth > 700) {
          return Scaffold(
            backgroundColor: const Color(0xFF0F172A), // Sleek dark desktop backdrop
            body: Center(
              child: Container(
                width: 420,
                height: constraints.maxHeight * 0.94,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.grey.shade800, width: 8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: child,
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
