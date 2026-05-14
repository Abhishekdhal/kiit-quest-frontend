import 'package:flutter/material.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/screens/splashscreen.dart';
import 'package:kiit_quest/screens/login_page.dart';
import 'package:kiit_quest/screens/community_page.dart'; // Added for routing
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/services/api_service.mock.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart'; // Added for kIsWeb
// --- NECESSARY FIREBASE IMPORTS ---
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// --- NECESSARY GLOBAL KEY FOR NAVIGATION ---
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// --- NECESSARY BACKGROUND HANDLER ---
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
// Initialize Firebase with error handling
  try {
    if (!kIsWeb) {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    } else {
      debugPrint("Skipping Firebase initialization on Web (FirebaseOptions missing).");
    }
  } catch (e) {
    debugPrint("Firebase Initialization Error: $e");
    // Consider using a fallback or simply logging the error so the app doesn't crash completely
  }
  
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const bool useMockApi = false;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => useMockApi
              ? MockApiService.create()
              : ApiService(client: http.Client()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              SubjectProvider(apiService: context.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              UserProvider(apiService: context.read<ApiService>()),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey, // Required for notification clicks
        title: 'KiitQuest',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginPage(),
          '/community': (context) => const CommunityPage(), // Ensure this exists
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:kiit_quest/providers/subject_provider.dart';
// import 'package:kiit_quest/providers/user_provider.dart';
// import 'package:kiit_quest/screens/splashscreen.dart';
// import 'package:kiit_quest/screens/login_page.dart';
// import 'package:kiit_quest/services/api_service.dart';
// import 'package:kiit_quest/services/api_service.mock.dart';
// import 'package:provider/provider.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await dotenv.load(fileName: ".env");
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   static const bool useMockApi = false;

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         Provider<ApiService>(
//           create: (_) => useMockApi
//               ? MockApiService.create()
//               : ApiService(client: http.Client()),
//         ),
//         ChangeNotifierProvider(
//           create: (context) =>
//               SubjectProvider(apiService: context.read<ApiService>()),
//         ),
//         ChangeNotifierProvider(
//           create: (context) =>
//               UserProvider(apiService: context.read<ApiService>()),
//         ),
//       ],
//       child: MaterialApp(
//         title: 'KiitQuest',
//         theme: ThemeData(
//           colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         ),
//         initialRoute: '/',
//         routes: {
//           '/': (context) => const SplashScreen(),
//           '/login': (context) => const LoginPage(),
//         },
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
