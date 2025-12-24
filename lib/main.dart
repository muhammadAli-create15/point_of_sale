import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:point_of_sale/providers/cart_provider.dart';
import 'package:point_of_sale/providers/inventory_provider.dart';
import 'package:point_of_sale/providers/product_provider.dart';
import 'package:point_of_sale/providers/sales_provider.dart';
import 'package:point_of_sale/providers/store_provider.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'services/local_db/hive_service.dart';
import 'providers/auth_provider.dart';
import 'providers/sync_provider.dart';
import 'services/api/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase
  await Firebase.initializeApp();

  // ✅ Initialize Hive
  await Hive.initFlutter();
  await HiveService.init();

  // ✅ Initialize ApiClient with your backend base URL
  ApiClient().init(
    baseUrl: 'http://192.168.210.52:8000',
    //baseUrl: 'http://10.149.6.83:8000',
  ); // Replace with actual URL

  // ✅ Open required boxes before using them
  await Future.wait([
    Hive.openBox('meta'),
    Hive.openBox('products'),
    Hive.openBox('receipts'),
    Hive.openBox('cart'), // ✅ Add this line
  ]);

  final cartProvider = CartProvider();
  cartProvider.restoreCart(); // ✅ preload saved cart

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        return cartProvider;
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => SyncProvider()),
            ChangeNotifierProvider(create: (_) => SaleProvider()),
            ChangeNotifierProvider(create: (_) => ProductProvider()),
            ChangeNotifierProvider(create: (_) => InventoryProvider()),
            ChangeNotifierProvider(create: (_) => StoreProvider()),
          ],
          child: child!,
        );
      },
      child: MaterialApp(
        title: 'POS System',
        theme: AppConfig.lightTheme,
        darkTheme: AppConfig.darkTheme,
        themeMode: ThemeMode.system,
        home: const App(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
