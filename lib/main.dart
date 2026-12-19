import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/screens/splash_screen.dart';
import 'services/addresses_service.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/favorites_service.dart';
import 'services/firebase_service.dart';
import 'services/listings_service.dart';
import 'services/orders_service.dart';
import 'services/recently_viewed_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase/Firestore is the primary backend, but the app must still
  // open in local demo mode before flutterfire configure has been run.
  // Every load is isolated: corrupt local data or an offline backend
  // must never stop the app from opening.
  Future<void> safe(Future<void> Function() load) async {
    try {
      await load();
    } catch (error) {
      debugPrint('Startup load failed, continuing: $error');
    }
  }

  await safe(FirebaseService.initialize);
  await safe(AuthService.load);
  await safe(ListingsService.load);
  await safe(FavoritesService.load);
  await safe(CartService.load);
  await safe(OrdersService.load);
  await safe(AddressesService.load);
  await safe(RecentlyViewedService.load);
  await safe(SettingsService.load);
  await safe(ListingsService.loadRemote);
  await safe(OrdersService.loadRemote);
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
