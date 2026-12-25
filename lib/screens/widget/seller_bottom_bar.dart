import 'package:flutter/material.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/screens/chat/chat_list_screen.dart';
import 'package:localfixers/screens/home_screens.dart';
import 'package:localfixers/screens/seller/seller_bookings_screen.dart';
import 'package:provider/provider.dart';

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
    ChatListScreen(role: ChatRole.seller),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<ChatProvider>().totalUnreadFor(ChatRole.seller);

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
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            label: 'Services',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.chat_bubble_outline),
            ),
            label: 'Chat',
          ),
          const BottomNavigationBarItem(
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
