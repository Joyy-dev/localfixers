import 'package:localfixers/features/marketplace/domain/entities/service.dart';

class ServiceModel extends Service {
  const ServiceModel({
    required super.id,
    required super.title,
    required super.sellerName,
    required super.serviceCategory,
    required super.description,
    required super.featuredImage,
    required super.rating,
    required super.price,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> map, String id) {
    return ServiceModel(
      id: map['id'] as String? ?? id,
      title: map['title'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? '',
      serviceCategory: map['serviceCategory'] as String? ?? '',
      description: map['description'] as String? ?? '',
      featuredImage: map['featuredImage'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'sellerName': sellerName,
      'serviceCategory': serviceCategory,
      'description': description,
      'featuredImage': featuredImage,
      'rating': rating,
      'price': price,
    };
  }
}
