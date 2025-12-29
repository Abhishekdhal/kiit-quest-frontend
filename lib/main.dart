import 'package:flutter/material.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/screens/splashscreen.dart';
import 'package:kiit_quest/screens/login_page.dart'; 
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/services/api_service.mock.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; 

Future<void> main() async { 
  WidgetsFlutterBinding.ensureInitialized();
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
        title: 'KiitQuest',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginPage(), 
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}