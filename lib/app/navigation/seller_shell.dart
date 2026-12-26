import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/bookings/presentation/pages/seller_bookings_page.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_list_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/seller_dashboard_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/seller_services_page.dart';
import 'package:localfixers/features/profile/presentation/pages/profile_page.dart';
import 'package:provider/provider.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index >= 0 && index < 5) {
      setState(() => _selectedIndex = index);
    }
  }

  late final List<Widget> _screens = [
    SellerDashboardPage(
      onOpenServices: () => _selectTab(1),
      onOpenBookings: () => _selectTab(2),
      onOpenChat: () => _selectTab(3),
    ),
    const SellerServicesPage(),
    const SellerBookingsPage(),
    const ChatListPage(role: ChatRole.seller),
    const ProfilePage(isSeller: true),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        context.watch<ChatController>().totalUnreadFor(ChatRole.seller);

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        elevation: 1,
        backgroundColor: Colors.white,
        iconSize: 25,
        selectedItemColor: AppColors.navy,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        currentIndex: _selectedIndex,
        onTap: _selectTab,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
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
