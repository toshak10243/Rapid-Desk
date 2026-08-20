import 'package:flutter/material.dart';
import '../../widgets/hod_bottom_nav.dart';
import '../../../core/theme/app_theme.dart';

// Screens (Ye dummy placeholders abhi create karne honge)
import 'hod_tickets_screen.dart';
import 'hod_reviews_screen.dart';
import 'hod_workers_screen.dart';
import 'add_worker_screen.dart';
import 'hod_settings_screen.dart';

class HODMainScreen extends StatefulWidget {
  const HODMainScreen({super.key});

  @override
  State<HODMainScreen> createState() => _HODMainScreenState();
}

class _HODMainScreenState extends State<HODMainScreen> {
  //  Default index 0: Login karte hi "All Tickets" dikhega
  int _currentIndex = 0;

  // List of screens matching your React Sidebar menu
  final List<Widget> _pages = [
    const HODTicketsScreen(), // All Tickets
    const HODReviewsScreen(), // Performance Reviews
    const HODWorkersScreen(), // Our Workers
    const AddWorkerScreen(), // Add Worker
    const HODSettingsScreen(), // Settings
  ];

  @override
  Widget build(BuildContext context) {
    // Theme check for dynamic UI
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.lightBackground,

      // IndexedStack data refresh hone se bachata hai (No Race Conditions)
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      //  Humne banaya hua Custom Footer Widget
      bottomNavigationBar: HODBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
