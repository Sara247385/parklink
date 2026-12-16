import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'app/translations/app_translations.dart';
import 'data/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  final storage = await Get.putAsync(() => StorageService().init(), permanent: true);
  runApp(ParkLinkApp(storage: storage));
}

class ParkLinkApp extends StatelessWidget {
  const ParkLinkApp({super.key, required this.storage});
  final StorageService storage;

  String get _initialRoute {
    if (!storage.isLoggedIn) return AppRoutes.welcome;
    return storage.lockEnabled ? AppRoutes.lock : storage.homeRoute;
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ParkLink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark, // the app is designed dark-first
      translations: AppTranslations(),
      locale: AppTranslations.localeFor(storage.languageCode),
      fallbackLocale: AppTranslations.fallback,
      // Material/Widgets delegates give us correct RTL direction for Urdu.
      supportedLocales: AppTranslations.supported,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialBinding: InitialBinding(),
      initialRoute: _initialRoute,
      getPages: AppPages.pages,
    );
  }
}
