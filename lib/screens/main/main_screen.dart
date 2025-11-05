import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/provider/main/index_nav_provider.dart';
import 'package:restogo/screens/favorite/favorite_screen.dart';
import 'package:restogo/screens/home/home_screen.dart';
import 'package:restogo/screens/setting/setting_screen.dart';
import 'package:circular_bottom_navigation/circular_bottom_navigation.dart';
import 'package:circular_bottom_navigation/tab_item.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late CircularBottomNavigationController _navigationController;

  double bottomNavBarHeight = 60;

  final List<TabItem> tabItems = List.of([
    TabItem(
      Icons.home,
      "Home",
      Colors.blue,
      labelStyle: const TextStyle(fontWeight: FontWeight.normal),
    ),
    TabItem(
      Icons.favorite,
      "Favorite",
      Colors.red,
      labelStyle: const TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.bold,
      ),
    ),
    TabItem(
      Icons.settings,
      "Setting",
      Colors.grey,
      circleStrokeColor: Colors.black,
    ),
  ]);

  @override
  void initState() {
    super.initState();
    _navigationController = CircularBottomNavigationController(
      context.read<IndexNavProvider>().indexBottomNavBar,
    );
  }

  @override
  void dispose() {
    _navigationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = context.watch<IndexNavProvider>().indexBottomNavBar;

    return Scaffold(
      body: switch (currentIndex) {
        0 => const HomeScreen(),
        1 => const FavoriteScreen(),
        2 => const SettingScreen(),
        _ => const HomeScreen(),
      },
      bottomNavigationBar: CircularBottomNavigation(
        tabItems,
        controller: _navigationController..value = currentIndex,
        selectedPos: currentIndex,
        barHeight: bottomNavBarHeight,
        barBackgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E2E)
            : const Color(0xFFF5F5F5),
        backgroundBoxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black45, blurRadius: 10.0),
        ],
        animationDuration: const Duration(milliseconds: 300),
        selectedCallback: (int? index) {
          if (index != null) {
            context.read<IndexNavProvider>().setIndextBottomNavBar = index;
          }
        },
      ),
    );
  }
}
