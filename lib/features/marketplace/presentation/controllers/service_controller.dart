import 'package:flutter/material.dart';
import 'package:localfixers/features/marketplace/data/repositories/service_repository_impl.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/domain/repositories/service_repository.dart';

class ServiceController with ChangeNotifier {
  final ServiceRepository _repository;
  String _searchQuery = '';

  ServiceController({ServiceRepository? repository})
      : _repository = repository ?? ServiceRepositoryImpl();

  List<Service> get services => _repository.getServices();

  String get searchQuery => _searchQuery;

  List<Service> get filteredServices => _repository.searchServices(_searchQuery);

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Service> search(String query) => _repository.searchServices(query);
}
