import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/marketplace/presentation/widgets/add_service_sheet.dart';
import 'package:provider/provider.dart';

class SellerServicesPage extends StatefulWidget {
  const SellerServicesPage({super.key});

  @override
  State<SellerServicesPage> createState() => _SellerServicesPageState();
}

class _SellerServicesPageState extends State<SellerServicesPage> {
  static const List<String> _categories = [
    'All',
    'Cleaning',
    'Plumbing',
    'Electrician',
    'Gardening',
  ];

  String _selectedCategory = 'All';

  void _openAddService(String sellerName) {
    showAddServiceSheet(
      context: context,
      sellerName: sellerName,
      onPublished: (created) {
        setState(() => _selectedCategory = 'All');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Published "${created.title}" to your service menu and buyer marketplace.',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      },
    );
  }

  void _removeService(Service service) {
    context.read<ServiceController>().removeService(service.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${service.title}" from your menu.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthController>().currentUser;
    final sellerName =
        (authUser != null && authUser.firstName.isNotEmpty)
            ? authUser.firstName
            : 'Julian Vance';

    final myServices =
        context.watch<ServiceController>().servicesForSeller(sellerName);
    final filteredServices = _selectedCategory == 'All'
        ? myServices
        : myServices
            .where((s) =>
                s.serviceCategory.toLowerCase() ==
                _selectedCategory.toLowerCase())
            .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            child: Icon(Icons.storefront_outlined),
          ),
        ),
        title: const Text('Service Menu'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => _openAddService(sellerName),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.green.withValues(alpha: 0.12),
                foregroundColor: AppColors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Add Service',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddService(sellerName),
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Service'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
          children: [
            const Text(
              'YOUR OFFERINGS',
              style: TextStyle(
                color: AppColors.green,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Listed Services (${myServices.length})',
              style: const TextStyle(
                fontSize: 28,
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Create and manage your services. New listings appear immediately on the buyer marketplace.',
              style: TextStyle(fontSize: 14.5, color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final selected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppColors.navy,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.navy : AppColors.cardBorder,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (filteredServices.isEmpty)
              _EmptyServicesState(
                category: _selectedCategory,
                onAddService: () => _openAddService(sellerName),
              )
            else
              ...filteredServices.map(
                (service) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SellerServiceMenuCard(
                    service: service,
                    onRemove: () => _removeService(service),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SellerServiceMenuCard extends StatelessWidget {
  final Service service;
  final VoidCallback onRemove;

  const SellerServiceMenuCard({
    super.key,
    required this.service,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                service.featuredImage,
                width: 78,
                height: 78,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          service.serviceCategory,
                          style: const TextStyle(
                            color: AppColors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.starAmber,
                        size: 16,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        service.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: onRemove,
                        tooltip: 'Remove service',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    service.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    service.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.formatWhole(service.price),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyServicesState extends StatelessWidget {
  final String category;
  final VoidCallback onAddService;

  const _EmptyServicesState({
    required this.category,
    required this.onAddService,
  });

  @override
  Widget build(BuildContext context) {
    final message = category == 'All'
        ? 'You have no services listed yet. Create your first service to start receiving bookings.'
        : 'No services listed under $category yet.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.scaffoldBackground,
            child: Icon(
              Icons.storefront_outlined,
              color: AppColors.navy,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'No Services Found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAddService,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add New Service'),
          ),
        ],
      ),
    );
  }
}
