import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'add_meal_screen.dart';
import 'meal_history_screen.dart';
import 'nutrition_goals_screen.dart';
import 'nutrition_tips_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() {
    return _MainNavigationScreenState();
  }
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {

  // Stores the currently selected screen.
  int _selectedIndex = 0;

  // Changes the selected screen.
  void changeScreen(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // List of application screens.
  late final List<Widget> _screens = [
    const DashboardScreen(),

    NutritionGoalsScreen(
      onBackToHome: () => changeScreen(0),
    ),

    AddMealScreen(
      onBackToHome: () => changeScreen(0),
    ),

    const MealHistoryScreen(),

    const NutritionTipsScreen(),

    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Displays the selected screen.
      body: _screens[_selectedIndex],

      // Bottom navigation bar.
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: changeScreen,
        type: BottomNavigationBarType.fixed,

        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,

        iconSize: 28,

        selectedIconTheme: const IconThemeData(
          size: 30,
        ),

        unselectedIconTheme: const IconThemeData(
          size: 27,
        ),

        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),

        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            activeIcon: Icon(Icons.flag),
            label: 'Goals',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle, size: 34),
            label: 'Add Meal',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            activeIcon: Icon(Icons.lightbulb),
            label: 'Tips',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
