import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:provider/provider.dart';

class FeaturedExperts extends StatelessWidget {
  const FeaturedExperts({super.key});

  @override
  Widget build(BuildContext context) {
    final expertList = context.watch<ServiceController>().services;

    return SizedBox(
      height: 200,
      child: ListView.builder(
        itemCount: expertList.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final expert = expertList[index];
          return SizedBox(
            width: 400,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                expert.sellerName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 20,
                                    color: AppColors.green,
                                  ),
                                  Text(
                                    expert.rating.toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final conversation = context
                              .read<ChatController>()
                              .startOrGetConversation(
                                sellerName: expert.sellerName,
                                serviceTitle: expert.title,
                                category: expert.serviceCategory,
                                servicePrice: expert.price,
                              );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatDetailPage(
                                conversationId: conversation.id,
                                viewerRole: ChatRole.buyer,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_outline, size: 17),
                        label: const Text('Message'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent[400],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(expert.serviceCategory),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    expert.description,
                    style: const TextStyle(fontSize: 17),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
