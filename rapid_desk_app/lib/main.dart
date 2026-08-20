import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_links/app_links.dart';
import 'data/services/api_service.dart';

//notification imort
import 'package:firebase_core/firebase_core.dart';
import 'core/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Relative imports
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash/splash_screen.dart';

// 1. Global Key for SnackBar (Fixed spelling)
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await NotificationService.initialize();

  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    initDeepLinks();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground Notification Received");

      String title = message.notification?.title ?? "Notification";

      String body = message.notification?.body ?? "";

      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text("$title\n$body"),
          duration: const Duration(seconds: 4),
        ),
      );
    });
  }

  void initDeepLinks() async {
    print("LOG: Initializing Deep Link Listeners...");

    try {
      // 1. Cold Start Logic
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        print("LOG: Cold Start Link Found: $initialLink");
        _handleLink(initialLink);
      }
    } catch (e) {
      print("LOG ERROR: Cold Start Link Error: $e");
    }

    // 2. Background/Foreground Stream (Using 'uriLinkStream' as per your version)
    _linkSubscription = _appLinks.uriLinkStream.listen((Uri uri) {
      print("LOG: Deep Link Received in Stream: $uri");
      _handleLink(uri);
    }, onError: (err) {
      print("LOG ERROR: Stream Subscription Error: $err");
    });
  }

  void _handleLink(Uri uri) async {
    print("LOG: Full URI received: $uri");
    String? token;

    // 1. Sabse pehle Query Parameter check karo (?token=...)
    if (uri.queryParameters.containsKey('token')) {
      token = uri.queryParameters['token'];
    }

    // 2. Agar token abhi bhi null hai, toh Path Segments check karo (/scan/LOC-XXX)
    if (token == null || token.isEmpty) {
      List<String> segments = uri.pathSegments;
      print("LOG: Path Segments: $segments");

      if (segments.isNotEmpty) {
        // Humein pata hai hamara token hamesha 'LOC-' se start hota hai
        // Isliye hum segments mein dhoondhenge ki 'LOC-' kahan hai
        try {
          token = segments.firstWhere((s) => s.contains('LOC-'));
        } catch (e) {
          // Agar nahi mila toh last segment uthao
          token = segments.last;
        }
      }
    }

    if (token != null && token.isNotEmpty) {
      print("LOG: Final Token to Verify: $token");

      // API Call se data fetch karo
      final response = await ApiService.verifyQRToken(token);

      if (ApiService.scannedLocationName != null) {
        print("LOG: Location Success: ${ApiService.scannedLocationName}");

        // Screen refresh karne ke liye
        if (mounted) setState(() {});

        // Check karne ke liye SnackBar
        scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
              content: Text("Verified: ${ApiService.scannedLocationName}")),
        );
      } else {
        print("LOG ERROR: ApiService returned null for location name");
      }
    } else {
      print("LOG ERROR: No Token found in link segments");
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Fixed: 'scaffoldMessengerKey' is the correct parameter name
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Rapid Desk',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: SplashScreen(isLoggedIn: widget.isLoggedIn),
    );
  }
}
