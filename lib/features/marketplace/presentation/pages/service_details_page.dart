import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/auth/presentation/pages/auth_page.dart';
import 'package:localfixers/features/bookings/presentation/pages/booking_page.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/reviews/presentation/widgets/customer_reviews_list.dart';
import 'package:provider/provider.dart';

class ServiceDetailsPage extends StatelessWidget {
  final int index;

  const ServiceDetailsPage(this.index, {super.key});

  @override
  Widget build(BuildContext context) {
    final serviceListing = context.watch<ServiceController>().services;
    final service = serviceListing[index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fixora'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      bottomNavigationBar: _ServiceDetailBottomBar(service: service),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ServiceHeroHeader(service: service),
              const SizedBox(height: 80),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'About the Service',
                      style: TextStyle(
                        fontSize: 20,
                        color: AppColors.deepNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      service.description,
                      style: const TextStyle(fontSize: 19),
                    ),
                    const SizedBox(height: 20),
                    const _ServiceGuaranteeBadges(),
                    const SizedBox(height: 15),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Service Highlights',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.darkNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Included',
                          style: TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const _HighlightTile(
                      icon: Icons.car_repair,
                      title: 'Executive Transit Management',
                    ),
                    const _HighlightTile(
                      icon: Icons.event_available,
                      title: 'Priority Venue Access',
                    ),
                    const _HighlightTile(
                      icon: Icons.security,
                      title: 'Discrete Presence Detail',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Customers Review',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.deepNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'See all',
                            style: TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const CustomerReviewsList(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceHeroHeader extends StatelessWidget {
  final Service service;

  const _ServiceHeroHeader({required this.service});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: double.infinity,
          height: 400,
          decoration: BoxDecoration(
            color: AppColors.green,
            image: DecorationImage(
              fit: BoxFit.cover,
              opacity: 0.7,
              image: AssetImage(service.featuredImage),
            ),
          ),
        ),
        Positioned(
          left: 1,
          right: 1,
          bottom: -100,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.only(bottom: 30),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(110, 45, 45, 54),
                    blurRadius: 3,
                    blurStyle: BlurStyle.outer,
                    offset: Offset(0, 5),
                    spreadRadius: 1,
                  ),
                ],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mint,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('Premium Service'.toUpperCase()),
                            ),
                            Text(
                              service.title,
                              style: const TextStyle(
                                fontSize: 25,
                                color: AppColors.deepNavy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        children: [
                          Text(
                            CurrencyFormatter.formatWhole(service.price),
                            style: const TextStyle(
                              fontSize: 20,
                              color: AppColors.deepNavy,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Per hour'),
                        ],
                      ),
                    ],
                  ),
                  ListTile(
                    leading: const CircleAvatar(),
                    title: Text(
                      service.sellerName,
                      style: const TextStyle(
                        fontSize: 25,
                        color: AppColors.deepNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text(
                      'Elite Service Partner',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceGuaranteeBadges extends StatelessWidget {
  const _ServiceGuaranteeBadges();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_moon, color: AppColors.darkNavy),
                Text(
                  'Insured Shell',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Full comprehensive coverage for all onsite interactions'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.watch_later, color: AppColors.darkNavy),
                Text(
                  'Rapid Sync',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('60-minute response time for all dynamic scheduling'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HighlightTile extends StatelessWidget {
  final IconData icon;
  final String title;

  const _HighlightTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color.fromARGB(134, 105, 240, 175),
          child: Icon(icon, color: AppColors.green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ServiceDetailBottomBar extends StatelessWidget {
  final Service service;

  const _ServiceDetailBottomBar({required this.service});

  @override
  Widget build(BuildContext context) {
    final sellerFirstName = service.sellerName.split(' ').first;

    return BottomAppBar(
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.darkNavy, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: () {
                  final conversation =
                      context.read<ChatController>().startOrGetConversation(
                            sellerName: service.sellerName,
                            serviceTitle: service.title,
                            category: service.serviceCategory,
                            servicePrice: service.price,
                          );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatDetailPage(
                        conversationId: conversation.id,
                        viewerRole: ChatRole.buyer,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 0,
                ),
                child: Text(
                  'Contact $sellerFirstName',
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppColors.darkNavy,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.darkNavy, width: 1),
              ),
              child: ElevatedButton(
                onPressed: () {
                  final isAuthed = context.read<AuthController>().isAuthenticated;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => isAuthed
                          ? BookingPage(service: service)
                          : const AuthPage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkNavy,
                  elevation: 0,
                ),
                child: const Text(
                  'Book Service',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
