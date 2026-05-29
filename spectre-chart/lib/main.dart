import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/language_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/market_provider.dart';
import 'providers/connectivity_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/language_select_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/main_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString('app_language') ?? 'en';
  
  runApp(MyApp(initialLanguage: savedLang));
}

class MyApp extends StatelessWidget {
  final String initialLanguage;
  const MyApp({super.key, required this.initialLanguage});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider(initialLanguage)),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MarketProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, langProvider, _) {
          return MaterialApp(
            title: 'Spectre Chart',
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark().copyWith(
              scaffoldBackgroundColor: const Color(0xFF1A1A2E),
              primaryColor: const Color(0xFF0A66C2),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
            ),
            locale: langProvider.locale,
            supportedLocales: const [Locale('en'), Locale('fa')],
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/language': (context) => const LanguageSelectScreen(),
              '/auth': (context) => const AuthScreen(),
              '/home': (context) => const MainHomeScreen(),
            },
          );
        },
      ),
    );
  }
}