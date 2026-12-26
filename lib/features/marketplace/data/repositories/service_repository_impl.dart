import 'package:localfixers/features/marketplace/data/datasources/service_remote_datasource.dart';
import 'package:localfixers/features/marketplace/data/models/service_model.dart';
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

  @override
  void addService(Service service) {
    final model = service is ServiceModel
        ? service
        : ServiceModel(
            id: service.id,
            title: service.title,
            sellerName: service.sellerName,
            serviceCategory: service.serviceCategory,
            description: service.description,
            featuredImage: service.featuredImage,
            rating: service.rating,
            price: service.price,
          );
    _remoteDatasource.addService(model);
  }

  @override
  void removeService(String serviceId) {
    _remoteDatasource.removeService(serviceId);
  }
}
