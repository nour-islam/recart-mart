import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/screens/splash_screen.dart';
import 'services/cart_service.dart';
import 'services/favorites_service.dart';
import 'services/listings_service.dart';
import 'services/orders_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesService.load();
  await ListingsService.load();
  await CartService.load();
  await OrdersService.load();
  runApp(const RecartMart());
}

class RecartMart extends StatelessWidget {
  const RecartMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
