import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/chat_bubble.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/services/auth/forum_service.dart';

class AdminForumPage extends StatefulWidget {
  const AdminForumPage({super.key});

  @override
  State<AdminForumPage> createState() => _AdminForumPageState();
}

class _AdminForumPageState extends State<AdminForumPage> {
  final TextEditingController _messageController = TextEditingController();
  final ForumService _forumService = ForumService();

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await _forumService.sendMessage(_messageController.text);
      _messageController.clear();
    }
  }

  // build message item
  Widget _buildMessageItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    
    return Container(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(data['senderEmail']),
            const SizedBox(height: 5),
            ChatBubble(message: data['message'], bubbleColor: Colors.blueGrey)
          ],
        ),
      ),
    );
  }

  // build message input
  Widget _buildMessageInput() {
    return Row(
      children: [
        Expanded(
          child: CustomTextField(controller: _messageController, hintText: 'Valjaj lazne dojave', obscureText: false),
        ),
        IconButton(onPressed: sendMessage, icon: const Icon(Icons.send, size: 40,))
      ],
    );
  }

  // build message list
  Widget _buildMessageList() {
    return StreamBuilder(
      stream: _forumService.getMessages(), 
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
          ),
          _buildMessageInput()
        ],
      ),
    );
  }
}