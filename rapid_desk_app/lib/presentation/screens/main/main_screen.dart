import 'package:flutter/material.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../home/home_screen.dart';
import '../tickets/my_tickets_screen.dart';
import '../settings/settings_screen.dart';
import '../reviews/reviews_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  //  Screens list
  final List<Widget> _screens = const [
    HomeScreen(),
    MyTicketsScreen(),
    ReviewsScreen(),
    SettingsScreen(),
  ];

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      //  Screen switch without reload
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      //  Custom Bottom Nav
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
