import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/auth/presentation/pages/auth_page.dart';
import 'package:localfixers/features/bookings/presentation/pages/booking_page.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/marketplace/presentation/pages/service_details_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/service_search_page.dart';
import 'package:localfixers/features/marketplace/presentation/widgets/service_card.dart';
import 'package:provider/provider.dart';

class SellerServicesPage extends StatelessWidget {
  const SellerServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServiceController>().services;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fixora Local Fixers'),
        elevation: 3,
        actions: [
          CircleAvatar(
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                );
              },
              icon: const Icon(Icons.person),
            ),
          ),
        ],
      ),
      drawer: const Drawer(child: SizedBox.shrink()),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroBanner(
                  onSearch: (query) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceSearchPage(initialQuery: query),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 35),
                const Text(
                  'DEPARTMENTS',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Browse\nCategories',
                      style: TextStyle(
                        fontSize: 28,
                        height: 1.2,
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
                        style: TextStyle(fontSize: 18, color: AppColors.navy),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _DepartmentsGrid(),
                const SizedBox(height: 35),
                const Text(
                  'CURATED CHOICE',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Recommended Near You',
                  style: TextStyle(
                    fontSize: 33,
                    height: 1,
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _TopChoiceCard(
                  onBookNow: () {
                    final isAuthed =
                        context.read<AuthController>().isAuthenticated;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            isAuthed ? const BookingPage() : const AuthPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    return ServiceCard(
                      service: services[index],
                      onTap: () {
                        final isAuthed =
                            context.read<AuthController>().isAuthenticated;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => isAuthed
                                ? ServiceDetailsPage(index)
                                : const AuthPage(),
                          ),
                        );
                      },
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

class _HeroBanner extends StatefulWidget {
  final ValueChanged<String> onSearch;

  const _HeroBanner({required this.onSearch});

  @override
  State<_HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<_HeroBanner> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment.bottomCenter,
          colors: [AppColors.blueAccent, AppColors.navy],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              text: 'Excellence\nDelivered\n',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 40,
              ),
              children: [
                TextSpan(
                  text: 'To Your\nDoorstep',
                  style: TextStyle(
                    color: AppColors.mint,
                    fontWeight: FontWeight.bold,
                    fontSize: 40,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Connecting you with elite local professionals for your home\'s most essential needs.',
            style: TextStyle(color: Color(0xFFDBE1FF), fontSize: 18),
          ),
          const SizedBox(height: 30),
          SearchBar(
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
          ),
        ],
      ),
    );
  }
}

class _DepartmentsGrid extends StatelessWidget {
  const _DepartmentsGrid();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _DepartmentCard(
                icon: Icons.cleaning_services,
                iconColor: Color(0xFF004493),
                avatarColor: Color(0xFFDBE1FF),
                title: 'Cleaning',
                countLabel: '24\nProfessionals',
              ),
            ),
            SizedBox(width: 30),
            Expanded(
              child: _DepartmentCard(
                icon: Icons.plumbing,
                iconColor: Color(0xFF002112),
                avatarColor: Color.fromARGB(160, 123, 250, 186),
                title: 'Plumbing',
                countLabel: '18\nProfessionals',
              ),
            ),
          ],
        ),
        SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _DepartmentCard(
                icon: Icons.electrical_services,
                iconColor: Color(0xFF4E342E),
                avatarColor: Color(0xFFFFE0B2),
                title: 'Electrician',
                countLabel: '12\nProfessionals',
              ),
            ),
            SizedBox(width: 30),
            Expanded(
              child: _DepartmentCard(
                icon: Icons.grass,
                iconColor: Color(0xFF002112),
                avatarColor: Color.fromARGB(160, 123, 250, 186),
                title: 'Gardening',
                countLabel: '15\nProfessionals',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color avatarColor;
  final String title;
  final String countLabel;

  const _DepartmentCard({
    required this.icon,
    required this.iconColor,
    required this.avatarColor,
    required this.title,
    required this.countLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color.fromARGB(62, 171, 170, 177),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: avatarColor,
            radius: 25,
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            countLabel,
            style: const TextStyle(color: Color(0xFF5e5e63), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _TopChoiceCard extends StatelessWidget {
  final VoidCallback onBookNow;

  const _TopChoiceCard({required this.onBookNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF006c46),
        image: const DecorationImage(
          fit: BoxFit.cover,
          opacity: 0.4,
          image: AssetImage('assets/images/clean.png'),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.brightMint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'TOP CHOICE',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF003823),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Elite Home Sanctuary Package',
            style: TextStyle(
              fontSize: 30,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Comprehensive deep cleaning by our certified luxury housekeeping team',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.star, color: AppColors.brightMint),
                  Text(
                    '4.9',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 5),
                  Text(
                    '(124\nreviews)',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const Text(
                'From \$180',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onBookNow,
                child: const Text('Book Now'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
