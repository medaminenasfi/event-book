import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'utils/constants.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Stripe with publishable key
  Stripe.publishableKey = StripeConstants.publishableKey;
  await Stripe.instance.applySettings();

  // Initialize Firebase Messaging (basic)
  await FirebaseMessaging.instance.requestPermission();

  runApp(EventifyApp());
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

    // Optionally handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('FCM message received: ${message.notification?.title}');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventify',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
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
