import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/reviews/data/repositories/review_repository_impl.dart';

class CustomerReviewsList extends StatelessWidget {
  const CustomerReviewsList({super.key});

  @override
  Widget build(BuildContext context) {
    final reviews = ReviewRepositoryImpl().getReviews();

    return SizedBox(
      height: 240,
      child: ListView.builder(
        itemCount: reviews.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final review = reviews[index];
          final initials = review.reviewerName
              .split(' ')
              .where((p) => p.isNotEmpty)
              .map((e) => e[0])
              .join()
              .toUpperCase();

          return SizedBox(
            width: 380,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[100],
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 20,
                          color: AppColors.deepNavy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(review.reviewerName),
                    subtitle: Row(
                      children: List.generate(
                        5,
                        (_) => const Icon(
                          Icons.star,
                          color: AppColors.green,
                          size: 20,
                        ),
                      ),
                    ),
                    trailing: Text(review.timeAgo),
                  ),
                  Text(
                    review.comment,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
