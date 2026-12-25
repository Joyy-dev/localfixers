import 'package:flutter/material.dart';
import 'package:localfixers/screens/home_screens.dart';
import 'package:localfixers/screens/seller/seller_bookings_screen.dart';

class SellerBottomBar extends StatefulWidget {
  const SellerBottomBar({super.key});

  @override
  State<SellerBottomBar> createState() => _SellerBottomBarState();
}

class _SellerBottomBarState extends State<SellerBottomBar> {
  int _selectedIndex = 1;

  final List<Widget> _screens = const [
    HomeScreens(),
    SellerBookingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        elevation: 1,
        backgroundColor: Colors.white,
        iconSize: 25,
        selectedItemColor: const Color(0xFF00174A),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        currentIndex: _selectedIndex,
        onTap: (value) {
          if (value < _screens.length) {
            setState(() {
              _selectedIndex = value;
            });
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
    );
  }
}
