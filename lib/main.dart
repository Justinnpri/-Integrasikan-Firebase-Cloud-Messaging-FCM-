import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart'; // otomatis dibuat oleh flutterfire configure
import 'local_notification_service.dart';

import 'login_page.dart';
import 'register_page.dart';
import 'home_page.dart';

/// Handler untuk pesan FCM ketika app di background / terminated
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Inisialisasi Firebase di background isolate
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Tampilkan notifikasi lokal dari payload FCM
  await LocalNotificationService.showRemoteNotification(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Inisialisasi plugin notifikasi lokal
  await LocalNotificationService.initialize();

  // 3. Daftarkan handler background untuk FCM
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 4. Minta izin notifikasi (wajib Android 13+ / iOS)
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // (Opsional) Print token FCM ke log
  final token = await messaging.getToken();
  debugPrint('FCM Token: $token');

  // 5. Handler pesan FCM ketika app sedang dibuka (foreground)
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    LocalNotificationService.showRemoteNotification(message);
  });

  // 6. Handler ketika user tap notifikasi dan membuka app dari background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    // Di sini kalau perlu bisa diarahkan ke halaman tertentu
    debugPrint('Notifikasi diklik: ${message.data}');
  });

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luarsekolah Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF00A86B),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A86B),
          secondary: Color(0xFF4CAF50),
        ),
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => HomePage(
              onToggleTheme: toggleTheme,
              isDarkMode: isDarkMode,
            ),
      },
    );
  }
}
