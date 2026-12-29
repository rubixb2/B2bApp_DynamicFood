import 'package:flutter/material.dart';
import 'package:odoosaleapp/shared/CartState.dart';
import 'SplashPage.dart';
import 'helpers/LanguageManager.dart';
import 'helpers/SessionManager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'theme/theme.dart';


@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    debugPrint('Arka planda bildirim alındı.');
  } catch (_) {
    // Optional Firebase configuration must not break background startup.
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Firebase başlat
  await SessionManager().init(); // Initialize first
  await LanguageManager().loadLanguage();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  //runApp(const MyApp());
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartState(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BSS',
      debugShowCheckedModeBanner: false,
      theme: B2BTheme.lightTheme,
      home: const SplashPage(),
    );
  }
}