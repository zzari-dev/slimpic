import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:firebase_core/firebase_core.dart';
import 'core/di.dart';
import 'core/constants.dart';
import 'providers/app_provider_v2.dart';
import 'screens/home_screen.dart';
import 'services/analytics_service.dart';
import '../core/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
  } catch (e) {
    print('Firebase initialization failed: $e');
    firebaseInitialized = false;
  }
  
  AnalyticsService.setFirebaseEnabled(firebaseInitialized);
  await setupDependencies();
  runApp(const SlimPicApp());
}

class SlimPicApp extends StatelessWidget {
  const SlimPicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviderV2(
      child: MaterialApp(
        title: AppConstants.appTitle,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ko', ''),
          Locale('en', ''),
        ],
        navigatorObservers: AnalyticsService.observer != null ? [AnalyticsService.observer!] : [],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(AppConstants.primaryColorValue),
            brightness: Brightness.light,
          ),
          fontFamily: AppConstants.fontFamily,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: Colors.grey.shade100, width: 1),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}