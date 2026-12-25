class Review {
  final String id;
  final String reviewerName;
  final String serviceTitle;
  final double rating;
  final String comment;
  final String timeAgo;

  const Review({
    required this.id,
    required this.reviewerName,
    required this.serviceTitle,
    required this.rating,
    required this.comment,
    required this.timeAgo,
  });
}
