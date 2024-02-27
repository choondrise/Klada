import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/user_bubble.dart';
import 'package:klada/components/whitelist_user_bubble.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final TextEditingController _usernameController = TextEditingController();
  int _currentPage = 0;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _showDatePicker(String username) async {
    final selectedDate = await showDatePicker(
      context: context, 
      initialDate: DateTime.now(), 
      firstDate: DateTime(2020), 
      lastDate: DateTime(2101)
    );

    if (selectedDate != null) {
      final querySnapshot = await _firestore.collection('users').where('username', isEqualTo: username).get();

      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first;
        final userRef = _firestore.collection('users').doc(userDoc.id);

        await userRef.update({'expiryDate': selectedDate});
      }
    }
  }

  Future<void> _deleteUser(String username) async {
    final usersCollection = _firestore.collection('users');
    final querySnapshot = await usersCollection.where('username', isEqualTo: username).get();

    if (querySnapshot.docs.isNotEmpty) {
      final userDoc = querySnapshot.docs.first;
      final userRef = usersCollection.doc(userDoc.id);

      await userRef.delete();
      await _firebaseAuth.authStateChanges().firstWhere((user) => user?.uid == userDoc.id);
      await _firebaseAuth.currentUser?.delete();
    }
  }

  Future<void> _deleteUserFromWhitelist(String username) async {
    final whitelistCollection = _firestore.collection('whitelist');
    final whitelistQuerySnapshot = await whitelistCollection.where('username', isEqualTo: username).get();

    if (whitelistQuerySnapshot.docs.isNotEmpty) {
      final whitelistDoc = whitelistQuerySnapshot.docs.first;
      final whitelistRef = whitelistCollection.doc(whitelistDoc.id);
      await whitelistRef.delete();
    }

  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context, String username) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // The user must tap a button to close the dialog
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text('Konfirm da se izbacuje $username?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Nemoj brajo, nemoj'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: const Text('Reshi brata'),
              onPressed: () {
                // Delete the user here
                _deleteUser(username);
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showUsernameEntryDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dodaj korisnika'),
          content: TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Korisnicko ime'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Kancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Dodaj'),
              onPressed: () {
                _addUser(_usernameController.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    
    return Container(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            UserBubble(username: data['username'], expiryDate: data['expiryDate']),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      _showDatePicker(data['username']);
                    },
                    child: const Icon(Icons.calendar_month, size: 20),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      _showDeleteConfirmationDialog(context, data['username']);
                    },
                    child: const Icon(Icons.delete, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return StreamBuilder(
      stream: _firestore.collection('users').orderBy('username').snapshots(), 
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
            children: snapshot.data!.docs.map((document) => _buildUserItem(document)).toList(),
          ),
        );
      }
    );
  }

  Widget _buildWhitelistUserItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
    
    return Container(
      alignment: Alignment.center,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          WhitelistUserBubble(username: data['username']),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                _deleteUserFromWhitelist(data['username']);
              },
              child: const Icon(Icons.delete, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhitelistUserList() {
    return StreamBuilder(
      stream: _firestore.collection('whitelist').orderBy('username').snapshots(), 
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
            children: snapshot.data!.docs.map((document) => _buildWhitelistUserItem(document)).toList(),
          ),
        );
      }
    );
  }

  void _addUser(String username) {
    _firestore.collection('whitelist').add({
      'username': username
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> lists = [_buildUserList(), _buildWhitelistUserList()];
    List<String> listNames = ['Aktivni', 'Whitelist'];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            // Lists in PageView
            PageView.builder(
              controller: _pageController,
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemCount: 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return lists[0];
                } else {
                  return Column(
                    children: [
                      Expanded(
                        child: lists[1],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () {
                            _showUsernameEntryDialog(context);
                          },
                          child: const Icon(Icons.add, size: 20),
                        ),
                      ),
                      const SizedBox(height: 40,)
                    ],
                  );
                }
              },
            ),
            
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(
                  lists.length, (index) {
                    bool isSelected = _currentPage == index;
      
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: InkWell(
                        onTap: () {
                          _pageController.animateToPage(index, duration: const Duration(milliseconds: 400), curve: Curves.decelerate);
                        },
                        child: Text(
                          listNames[index],
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            decoration: isSelected ? TextDecoration.underline : TextDecoration.none,
                          ),
                        ),
                      )
                    );
                  }
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}