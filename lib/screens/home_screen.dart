import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/screens/problems_screen.dart';
import 'package:code_canvas/screens/solutions_list_screen.dart';
import 'package:code_canvas/screens/reviews_screen.dart';
import 'package:code_canvas/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ProblemsScreen(),
    const SolutionsListScreen(),
    const ReviewsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          indicatorColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.2),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.code_outlined, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              selectedIcon: Icon(Icons.code, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
              label: 'Problems',
            ),
            NavigationDestination(
              icon: Icon(Icons.lightbulb_outline, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              selectedIcon: Icon(Icons.lightbulb, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
              label: 'Solutions',
            ),
            NavigationDestination(
              icon: Icon(Icons.rate_review_outlined, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              selectedIcon: Icon(Icons.rate_review, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
              label: 'Reviews',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              selectedIcon: Icon(Icons.person, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
