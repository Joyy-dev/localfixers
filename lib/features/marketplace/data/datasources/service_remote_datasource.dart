import 'package:localfixers/features/marketplace/data/models/service_model.dart';

class ServiceRemoteDatasource {
  static const List<ServiceModel> _seedServices = [
    ServiceModel(
      id: 'S1',
      title: 'Elite Home Sanctuary Package',
      serviceCategory: 'Cleaning',
      description:
          'Comprehensive deep cleaning by our certified luxury housekeeping team',
      featuredImage: 'assets/images/clean.png',
      rating: 4.9,
      price: 199,
      sellerName: 'Julian Vance',
    ),
    ServiceModel(
      id: 'S2',
      title: 'Artisan Garden Design',
      serviceCategory: 'Gardening',
      description:
          'Bespoke landscape architecture and seasonal maintenance for estates',
      featuredImage: 'assets/images/water.png',
      rating: 4.8,
      price: 85,
      sellerName: 'Tim Robbins',
    ),
    ServiceModel(
      id: 'S3',
      title: 'Smart Home Integration',
      serviceCategory: 'Electrician',
      description:
          'Certified automation experts for lighting and security systems',
      featuredImage: 'assets/images/electrician.png',
      rating: 5.0,
      price: 98,
      sellerName: 'Lady D',
    ),
    ServiceModel(
      id: 'S4',
      title: 'Master Plumbing Solutions',
      serviceCategory: 'Plumbing',
      description:
          'Urgent repairs and luxury fixture installations with precision care',
      featuredImage: 'assets/images/plumber.png',
      rating: 4.7,
      price: 430,
      sellerName: 'Jack Mayor',
    ),
  ];

  final List<ServiceModel> _services = List.of(_seedServices);

  List<ServiceModel> fetchServices() => List.unmodifiable(_services);

  void addService(ServiceModel service) {
    _services.insert(0, service);
  }

  void removeService(String serviceId) {
    _services.removeWhere((s) => s.id == serviceId);
  }
}
