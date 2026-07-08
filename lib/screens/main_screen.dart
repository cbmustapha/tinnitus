import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'hearing_test_result_screen.dart';
import 'home_screen.dart';
import 'sounds_screen.dart';
import 'hearing_test_tone_screen.dart';
import 'followup_screen.dart';
import 'products_screen.dart';
import 'auth_screen.dart';

class MainScreen extends StatefulWidget {
  final bool isGuest;

  const MainScreen({Key? key, required this.isGuest}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const Color bgMain = Color(0xFF121826);
  static const Color bgDrawer = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  late final List<Widget> _screens;

  final List<String> _titles = const [
    'Accueil',
    'Soulagement des acouphènes',
    'Évaluation auditive',
    'Mon accompagnement',
    'Solutions auditives',
  ];

  @override
  void initState() {
    super.initState();

    _screens = [
      const HomeScreen(),
      const SoundsScreen(),
      const HearingTestToneScreen(),
      const FollowUpScreen(),
      const ProductsScreen(),
    ];
  }

  void _selectScreen(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen(isLogin: true)),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: Text(
          _titles[_selectedIndex] +
              (widget.isGuest ? ' (Invité)' : ''),
          style: const TextStyle(color: textMain),
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
      drawer: Drawer(
        backgroundColor: bgDrawer,
        child: Column(
          children: [
            const DrawerHeader(
              child: Center(
                child: Text(
                  'Tinnitus',
                  style: TextStyle(
                    color: textMain,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            _drawerItem(Icons.home, 'Accueil', 0),
            _drawerItem(Icons.headphones, 'Soulagement des acouphènes', 1),
            _drawerItem(Icons.hearing, 'Évaluation auditive', 2),
            _drawerItem(Icons.insights, 'Mon accompagnement', 3),
            _drawerItem(Icons.medical_services, 'Solutions auditives', 4),

            const Spacer(),
            const Divider(color: Colors.white24),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Se déconnecter',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: _logout,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_selectedIndex],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String text, int index) {
    final bool selected = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        color: selected ? accent : textMain,
      ),
      title: Text(
        text,
        style: TextStyle(
          color: selected ? accent : textMain,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: selected,
      selectedTileColor: Colors.white10,
      onTap: () => _selectScreen(index),
    );
  }
}
