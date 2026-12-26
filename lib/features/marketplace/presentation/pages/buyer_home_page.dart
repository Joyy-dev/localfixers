import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/auth/presentation/pages/auth_page.dart';
import 'package:localfixers/features/bookings/presentation/pages/booking_page.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/marketplace/presentation/pages/service_details_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/service_search_page.dart';
import 'package:localfixers/features/marketplace/presentation/widgets/featured_experts.dart';
import 'package:localfixers/features/marketplace/presentation/widgets/service_categories.dart';
import 'package:provider/provider.dart';

class BuyerHomePage extends StatelessWidget {
  const BuyerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServiceController>().services;
    final recommendations = services.take(2).toList();
    final isAuthed = context.watch<AuthController>().isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuthPage()),
            );
          },
          icon: const CircleAvatar(child: Icon(Icons.person)),
        ),
        title: const Text('Local Fixers'),
        actions: [
          if (isAuthed)
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthPage()),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.navy,
                ),
                icon: const Icon(Icons.person_add_alt_1, size: 20),
                label: const Text(
                  'Sign Up',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    text: 'Your world,',
                    style: TextStyle(
                      fontSize: 35,
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: '\neffortlessly\nmanaged',
                        style: TextStyle(color: AppColors.green),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _MarketplaceSearchBar(
                  onSearch: (query) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceSearchPage(initialQuery: query),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Curated Categories',
                      style: TextStyle(
                        fontSize: 20,
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ServiceSearchPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                ServiceCategories(
                  onCategorySelected: (category) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceSearchPage(initialQuery: category),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Featured Experts',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const FeaturedExperts(),
                const SizedBox(height: 20),
                const Text(
                  'Recommended For You',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recommendations.length,
                  itemBuilder: (context, index) {
                    final service = recommendations[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(15),
                                topRight: Radius.circular(15),
                              ),
                              image: DecorationImage(
                                fit: BoxFit.cover,
                                image: AssetImage(service.featuredImage),
                              ),
                            ),
                          ),
                          const SizedBox(height: 29),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      service.serviceCategory.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.green,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                            45, 0, 23, 74),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        CurrencyFormatter.formatWhole(
                                            service.price),
                                        style: const TextStyle(
                                          color: AppColors.navy,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  service.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  service.description,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const BookingPage(),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.navy,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Book Session'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ServiceDetailsPage(index),
                                          ),
                                        );
                                      },
                                      child: const Row(
                                        children: [
                                          Text('Details'),
                                          Icon(Icons.arrow_forward),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MarketplaceSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearch;

  const _MarketplaceSearchBar({required this.onSearch});

  @override
  State<_MarketplaceSearchBar> createState() => _MarketplaceSearchBarState();
}

class _MarketplaceSearchBarState extends State<_MarketplaceSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      controller: _controller,
      leading: const Icon(Icons.search),
      hintText: 'What services do you need?',
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      trailing: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.navy,
            foregroundColor: AppColors.appBarBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => widget.onSearch(_controller.text),
          child: const Text('Find Service'),
        ),
      ],
    );
  }
}
