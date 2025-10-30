import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'services/api_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'utils/constants.dart';
// Firebase messaging removed from automatic init here to keep the example simple
// and avoid requiring firebase_core setup. Add it back if you configured Firebase.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Global error UI for debugging crashes instead of a white screen
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
              SizedBox(height: 12),
              Text('Something went wrong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(details.exceptionAsString(), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  };

  // Initialize Stripe safely. On web Stripe SDK may not be configured; skip on web.
  if (!kIsWeb) {
    try {
      Stripe.publishableKey = StripeConstants.publishableKey;
      await Stripe.instance.applySettings();
    } catch (e, st) {
      // Don't crash the whole app if Stripe fails to initialize
      print('Stripe init failed: $e\n$st');
    }
  }

  runZonedGuarded(() {
    runApp(EventifyApp());
  }, (error, stack) {
    print('Uncaught error: $error\n$stack');
  });
}

class EventifyApp extends StatefulWidget {
  @override
  State<EventifyApp> createState() => _EventifyAppState();
}

class _EventifyAppState extends State<EventifyApp> {
  Locale _locale = Locale('en');

  void _toggleLocale() async {
    setState(() => _locale = _locale.languageCode == 'en' ? Locale('fr') : Locale('en'));
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('locale', _locale.languageCode);
  }

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final code = prefs.getString('locale') ?? 'en';
      setState(() => _locale = Locale(code));
    });

    // Attempt to sync any locally saved tickets when the app starts and user is logged in
    SharedPreferences.getInstance().then((prefs) async {
      final token = prefs.getString('token');
      if (token != null) {
        await ApiService.instance.syncLocalTickets();
      }
    });

    // If you re-enable FirebaseMessaging, you can listen for messages here.
    // Example:
    // FirebaseMessaging.onMessage.listen((message) { ... });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 1,
          centerTitle: true,
        ),
        cardTheme: CardTheme(
          margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          ),
        ),
      ),
      locale: _locale,
      supportedLocales: [Locale('en'), Locale('fr')],
      localizationsDelegates: [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      initialRoute: '/',
      routes: {
        '/': (ctx) => HomeScreen(onToggleLocale: _toggleLocale),
        '/login': (ctx) => LoginScreen(),
        '/profile': (ctx) => ProfileScreen(),
      },
    );
  }
}
