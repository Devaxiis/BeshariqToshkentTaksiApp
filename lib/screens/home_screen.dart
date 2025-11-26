import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/user_controller.dart';
import 'profile_screen.dart';
import 'passenger_count_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _userController = UserController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    await _userController.loadUser();
    setState(() {
      _isLoading = false;
    });
  }

  void _selectRoute(String route) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PassengerCountScreen(route: route),
      ),
    );
  }

  Future<void> _openTelegramGroup() async {
    final Uri url = Uri.parse('https://t.me/BeshariqToshkentTaksibor');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Telegram guruhni ochib bo\'lmadi'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/playstore-icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Bosh sahifa'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              ).then((_) => _loadUser());
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.car_rental_rounded,
                size: 100,
                color: Colors.black87,
              ),
              const SizedBox(height: 32),
              Text(
                'Xush kelibsiz!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              if (_userController.currentUser != null)
                Text(
                  '${_userController.currentUser!.firstName} ${_userController.currentUser!.lastName}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.black54,
                      ),
                ),
              const SizedBox(height: 40),
              Text(
                'Yo\'nalishni tanlang',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                child: InkWell(
                  onTap: () => _selectRoute('Toshkent → Beshariq'),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Toshkent → Beshariq',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                child: InkWell(
                  onTap: () => _selectRoute('Beshariq → Toshkent'),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Beshariq → Toshkent',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Haydovchilar guruhi linki
              InkWell(
                onTap: _openTelegramGroup,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.groups,
                        size: 18,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Haydovchilar guruhi',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
