import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/chat_bubble.dart';
import 'package:klada/components/image_display_screen.dart';
import 'package:klada/services/chat_service.dart';

class ChatPage extends StatefulWidget {
  
  final String pageName;
  
  const ChatPage ({
    super.key,
    required this.pageName
  });

  @override
  State<ChatPage > createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {

  final ChatService _chatService = ChatService();

  Widget _buildMessageItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    Widget message;

    if (data['isPicture'] == true) {
      message = ImageDisplayScreen(imageUrl: document['message']);
    } else {
      message = ChatBubble(message: data['message'], bubbleColor: Colors.redAccent);
    }

    return Container(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(data['senderEmail']),
            const SizedBox(height: 5),
            message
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

        return ListView(
          children: snapshot.data!.docs.map((document) => _buildMessageItem(document)).toList(),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _buildMessageList(),
          )
        ],
      ),
    );
  }
}