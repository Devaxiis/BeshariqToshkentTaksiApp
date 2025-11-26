import 'package:flutter/material.dart';
import 'controllers/user_controller.dart';
import 'screens/user_info_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beshariq Toshkent',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          primary: const Color(0xFF6750A4),
          secondary: Colors.black87,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6750A4),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    // User ma'lumotlarini tekshirish
    final userController = UserController();
    final hasUser = await userController.checkUserExists();
    
    // Birozgina kutamiz (splash screen effekti uchun)
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      if (hasUser) {
        // User ma'lumotlarini yuklash
        await userController.loadUser();
        // User mavjud bo'lsa, home sahifaga o'tkazish
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        // User mavjud bo'lmasa, ma'lumot kiritish sahifasiga o'tkazish
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const UserInfoScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/playstore-icon.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 24),
            Text(
              'Beshariq Toshkent',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(
              color: Color(0xFF6750A4),
            ),
          ],
        ),
      ),
    );
  }
}
