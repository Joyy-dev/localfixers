import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/bookings/presentation/pages/buyer_booking_history_page.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_list_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/buyer_home_page.dart';
import 'package:localfixers/features/profile/presentation/pages/profile_page.dart';
import 'package:localfixers/features/reviews/presentation/pages/reviews_page.dart';
import 'package:provider/provider.dart';

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});

  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    BuyerHomePage(),
    BuyerBookingHistoryPage(),
    ChatListPage(role: ChatRole.buyer),
    ReviewsPage(),
    ProfilePage(isSeller: false),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        context.watch<ChatController>().totalUnreadFor(ChatRole.buyer);

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        elevation: 1,
        backgroundColor: Colors.white,
        iconSize: 25,
        selectedItemColor: AppColors.navy,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        currentIndex: _selectedIndex,
        onTap: (value) {
          if (value < _screens.length) {
            setState(() => _selectedIndex = value);
          }
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.chat_bubble),
            ),
            label: 'Chat',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Reviews',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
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
