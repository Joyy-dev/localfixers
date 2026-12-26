import 'package:flutter/material.dart';
import 'package:localfixers/features/marketplace/data/repositories/service_repository_impl.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/domain/repositories/service_repository.dart';

class ServiceController with ChangeNotifier {
  final ServiceRepository _repository;
  String _searchQuery = '';
  int _nextIdCounter = 100;

  ServiceController({ServiceRepository? repository})
      : _repository = repository ?? ServiceRepositoryImpl();

  List<Service> get services => _repository.getServices();

  String get searchQuery => _searchQuery;

  List<Service> get filteredServices => _repository.searchServices(_searchQuery);

  List<Service> servicesForSeller(String sellerName) {
    final normalized = sellerName.trim().toLowerCase();
    return services
        .where((s) => s.sellerName.trim().toLowerCase() == normalized)
        .toList();
  }

  static String imageForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'plumbing':
        return 'assets/images/plumber.png';
      case 'electrician':
        return 'assets/images/electrician.png';
      case 'gardening':
        return 'assets/images/water.png';
      case 'cleaning':
      default:
        return 'assets/images/clean.png';
    }
  }

  Service addService({
    required String title,
    required String sellerName,
    required String category,
    required String description,
    required double price,
    String? featuredImage,
  }) {
    _nextIdCounter++;
    final created = Service(
      id: 'S$_nextIdCounter',
      title: title.trim(),
      sellerName: sellerName.trim(),
      serviceCategory: category.trim(),
      description: description.trim(),
      featuredImage: featuredImage ?? imageForCategory(category),
      rating: 5.0,
      price: price,
    );
    _repository.addService(created);
    notifyListeners();
    return created;
  }

  void removeService(String serviceId) {
    _repository.removeService(serviceId);
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Service> search(String query) => _repository.searchServices(query);
}
