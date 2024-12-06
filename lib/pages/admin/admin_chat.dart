import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:klada/components/background.dart';
import 'package:klada/components/chat_bubble.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/components/image_display_screen.dart';
import 'package:klada/services/chat_service.dart';

class AdminChatPage extends StatefulWidget {
  final String pageName;
  final bool isRoom;

  const AdminChatPage(
      {super.key, required this.pageName, required this.isRoom});

  @override
  State<AdminChatPage> createState() => _AdminChatPageState();
}

class _AdminChatPageState extends State<AdminChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await _chatService.sendMessage(
          _messageController.text, widget.pageName, false);
      _messageController.clear();
    }
  }

  Future<void> pickImage() async {
    ImagePicker picker = ImagePicker();

    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final selectedImage = File(pickedFile.path);
      final imageUrl = await _chatService.uploadImage(selectedImage);
      await _chatService.sendMessage(imageUrl, widget.pageName, true);
    }
  }

  // build message item
  Widget _buildMessageItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    Widget message;

    if (data['isPicture'] == true) {
      message = ImageDisplayScreen(imageUrl: document['message']);
    } else {
      message = ChatBubble(
          message: data['message'], bubbleColor: CustomColors.primaryColorDark);
    }

    return Container(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              data['senderEmail'],
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            GestureDetector(
              onLongPress: () {
                _showDeleteConfirmationDialog(context, document);
              },
              child: message,
            )
          ],
        ),
      ),
    );
  }

  // build message input
  Widget _buildMessageInput() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10), topRight: Radius.circular(10)),
      child: Container(
        color: CustomColors.primaryColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: pickImage,
                icon: const Icon(
                  Icons.add_a_photo_outlined,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: CustomTextField(
                    controller: _messageController,
                    hintText: 'Valjaj lazne dojave',
                    obscureText: false,
                    maxLines: null,),
              ),
              const SizedBox(
                width: 10,
              ),
              IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(
                    Icons.send,
                    size: 20,
                    color: Colors.white,
                  ))
            ],
          ),
        ),
      ),
    );
  }

  // build message list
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

  void _deleteMessage(DocumentSnapshot document) async {
    DocumentReference reference = document.reference;
    await reference.delete();
  }

  Future<void> _showDeleteConfirmationDialog(
      BuildContext context, DocumentSnapshot document) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // User must tap button to close dialog
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Brisi poruku', style: TextStyle(color: Colors.white),),
          content: const Text('Os sigurno', style: TextStyle(color: Colors.white),),
          actions: <Widget>[
            TextButton(
              child: const Text('Necu', style: TextStyle(color: Colors.white),),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: const Text('Ocu', style: TextStyle(color: Colors.white),),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
                // Perform the actual deletion
                _deleteMessage(document);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      appBar: widget.isRoom
          ? AppBar(
              title: const Text(
                'Kladalytics / Admin',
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
              ),
              _buildMessageInput(),
              // const SizedBox(height: 25,)
            ],
          ),
        ],
      ),
    );
  }
}
