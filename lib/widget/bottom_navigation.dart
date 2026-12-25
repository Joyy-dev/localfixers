import 'package:flutter/material.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/navigation/handle_booking.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/provider/services.dart';
import 'package:localfixers/screens/chat/chat_detail_screen.dart';
import 'package:provider/provider.dart';

class BottomNavigation extends StatelessWidget {
  final Services? service;

  const BottomNavigation({super.key, this.service});

  @override
  Widget build(BuildContext context) {
    final sellerFirstName = service?.sellername.split(' ').first ?? 'Seller';

    return BottomAppBar(
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                border: BoxBorder.all(
                  color: Color(0xFF001A41),
                  width: 2
                ),
                borderRadius: BorderRadius.circular(10)
              ),
              child: ElevatedButton(
                onPressed: () {
                  final target = service;
                  if (target == null) return;
                  final conversation =
                      context.read<ChatProvider>().startOrGetConversation(
                            sellerName: target.sellername,
                            serviceTitle: target.title,
                            category: target.serviceCategory,
                            servicePrice: target.price,
                          );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatDetailScreen(
                        conversationId: conversation.id,
                        viewerRole: ChatRole.buyer,
                      ),
                    ),
                  );
                }, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, 
                  elevation: 0,           
                ),
                child: Text(
                  'Contact $sellerFirstName',
                  style: TextStyle(
                    fontSize: 20,
                    color: Color(0xFF001A41),
                    fontWeight: FontWeight.bold
                  ),textAlign: TextAlign.center,
                )
              ),
            ),
          ),
          SizedBox(width: 20,),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Color(0xFF001A41),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Color(0xFF001A41),
                  width: 1
                )
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => HandleBooking())
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF001A41),
                  elevation: 0
                ),
                child: Text(
                  'Book Service',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold
                  ), textAlign: TextAlign.center,
                )
              ),
            ),
          )
        ],
      ),
    );
  }
}