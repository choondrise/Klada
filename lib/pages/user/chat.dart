import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:klada/components/background.dart';
import 'package:klada/components/chat_bubble.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/image_display_screen.dart';
import 'package:klada/services/chat_service.dart';

class ChatPage extends StatefulWidget {
  final String pageName;
  final bool isRoom;

  const ChatPage({super.key, required this.pageName, required this.isRoom});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatService _chatService = ChatService();

  Widget _buildMessageItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    Widget message;
    Timestamp time = data['timestamp'];
    DateTime dateTime = time.toDate();
    String formattedDateTime = DateFormat('dd/MM/yyyy HH:mm').format(dateTime);

    if (data['isPicture'] == true) {
      message = ImageDisplayScreen(imageUrl: document['message']);
    } else {
      message = ChatBubble(
          message: data['message'], bubbleColor: CustomColors.primaryColorDark);
    }

    return Container(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              data['senderEmail'],
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15),
            ),
            const SizedBox(height: 5),
            message,
            const SizedBox(height: 2),
            Text(formattedDateTime,
                style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    return StreamBuilder(
        stream: _chatService.getMessages(widget.pageName),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error${snapshot.error}');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text("Ucitavanje...");
          }

          return ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: ListView(
              children: snapshot.data!.docs
                  .map((document) => _buildMessageItem(document))
                  .toList(),
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      appBar: widget.isRoom
          ? AppBar(
              title: const Text(
                'Kladalytics / Sobe',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              backgroundColor: CustomColors.primaryColorDark,
              foregroundColor: Colors.white,
              centerTitle: true,
            )
          : null,
      body: Stack(
        children: [
          const BackgroundImage(),
          Column(
            children: [
              Expanded(
                child: _buildMessageList(),
              )
            ],
          ),
        ],
      ),
    );
  }
}
