import 'package:localfixers/features/reviews/domain/entities/review.dart';

class ReviewRemoteDatasource {
  final List<Review> _reviews = const [
    Review(
      id: 'R1',
      reviewerName: 'Julian Vance',
      serviceTitle: 'Elite Home Sanctuary Package',
      rating: 5.0,
      comment:
          '"The attention to detail was beyond anything I\'ve experienced before. Every surface gleams, and the house feels fresh without the harsh chemical smell"',
      timeAgo: '2 days ago',
    ),
    Review(
      id: 'R2',
      reviewerName: 'Tim Robbins',
      serviceTitle: 'Artisan Garden Design',
      rating: 5.0,
      comment:
          '"Transformed our courtyard into a serene sanctuary in a single afternoon. Punctual, courteous, and meticulous."',
      timeAgo: '5 days ago',
    ),
    Review(
      id: 'R3',
      reviewerName: 'Lady D',
      serviceTitle: 'Smart Home Integration',
      rating: 5.0,
      comment:
          '"Seamless HomeKit setup across every room. Explained all automations clearly before leaving."',
      timeAgo: '1 week ago',
    ),
  ];

  List<Review> fetchReviews() => List.unmodifiable(_reviews);
}
