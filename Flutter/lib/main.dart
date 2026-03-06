import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:driver_delivery_app/core/theme/app_theme.dart';
import 'package:driver_delivery_app/routes/app_router.dart';
import 'package:driver_delivery_app/data/datasources/local/auth_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/driver_local_data_source.dart';
import 'package:driver_delivery_app/data/datasources/local/order_local_data_source.dart';
import 'package:driver_delivery_app/data/models/local/auth_session_hive_model.dart';
import 'package:driver_delivery_app/data/models/local/driver_hive_model.dart';
import 'package:driver_delivery_app/data/models/local/order_hive_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(AuthSessionHiveModelAdapter());
  Hive.registerAdapter(DriverHiveModelAdapter());
  Hive.registerAdapter(OrderHiveModelAdapter());
  await Hive.openBox<AuthSessionHiveModel>(AuthLocalDataSourceImpl.boxName);
  await Hive.openBox<DriverHiveModel>(DriverLocalDataSourceImpl.boxName);
  final orderBox =
      await Hive.openBox<OrderHiveModel>(OrderLocalDataSourceImpl.boxName);

  // One-time cleanup for legacy unscoped order cache entries.
  final legacyOrderKeys = orderBox.keys
      .whereType<String>()
      .where((key) => !key.contains('::'))
      .toList(growable: false);
  if (legacyOrderKeys.isNotEmpty) {
    await orderBox.deleteAll(legacyOrderKeys);
  }

  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(
    // ProviderScope is the root of all Riverpod providers
    const ProviderScope(
      child: DriverDeliveryApp(),
    ),
  );
}

/// Root app widget
class DriverDeliveryApp extends ConsumerWidget {
  const DriverDeliveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Router is created with ref so it can read providers (auth redirect)
    final router = createAppRouter(ref);

    return MaterialApp.router(
      title: 'SwiftDeliver Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,

      // Global error widget (for widget build failures)
      builder: (context, child) {
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
