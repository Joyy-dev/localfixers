import 'package:localfixers/features/marketplace/domain/entities/service.dart';

abstract class ServiceRepository {
  List<Service> getServices();

  List<Service> searchServices(String query);
}
