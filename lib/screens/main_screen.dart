import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'create_post_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const Scaffold(body: Center(child: Text("Search"))),
    const CreatePostScreen(), // Re-integrated the upload screen
    const Scaffold(body: Center(child: Text("Reels"))),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0
                  ? Icons.home_filled
                  : Icons.home_outlined),
              label: ""),
          const BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          const BottomNavigationBarItem(
              icon: Icon(Icons.add_box_outlined), label: ""),
          BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 3
                  ? Icons.video_library
                  : Icons.video_library_outlined),
              label: ""),
          BottomNavigationBarItem(
              icon: Icon(
                  _selectedIndex == 4 ? Icons.person : Icons.person_outline),
              label: ""),
        ],
      ),
    );
  }
}
