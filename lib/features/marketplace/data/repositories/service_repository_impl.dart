import 'package:localfixers/features/marketplace/data/datasources/service_remote_datasource.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/domain/repositories/service_repository.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceRemoteDatasource _remoteDatasource;

  ServiceRepositoryImpl({ServiceRemoteDatasource? remoteDatasource})
      : _remoteDatasource = remoteDatasource ?? ServiceRemoteDatasource();

  @override
  List<Service> getServices() => _remoteDatasource.fetchServices();

  @override
  List<Service> searchServices(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return getServices();
    return getServices().where((s) {
      return s.title.toLowerCase().contains(normalized) ||
          s.sellerName.toLowerCase().contains(normalized) ||
          s.serviceCategory.toLowerCase().contains(normalized) ||
          s.description.toLowerCase().contains(normalized);
    }).toList();
  }
}
