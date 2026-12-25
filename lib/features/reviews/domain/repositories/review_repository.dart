import 'package:localfixers/features/reviews/domain/entities/review.dart';

abstract class ReviewRepository {
  List<Review> getReviews();
}
