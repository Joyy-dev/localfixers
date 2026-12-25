import 'package:localfixers/features/reviews/data/datasources/review_remote_datasource.dart';
import 'package:localfixers/features/reviews/domain/entities/review.dart';
import 'package:localfixers/features/reviews/domain/repositories/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDatasource _remoteDatasource;

  ReviewRepositoryImpl({ReviewRemoteDatasource? remoteDatasource})
      : _remoteDatasource = remoteDatasource ?? ReviewRemoteDatasource();

  @override
  List<Review> getReviews() => _remoteDatasource.fetchReviews();
}
