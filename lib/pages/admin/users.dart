import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/user_bubble.dart';
import 'package:klada/components/whitelist_user_bubble.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final TextEditingController _usernameController = TextEditingController();
  late TabController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    _controller = TabController(length: 2, vsync: this);
    _controller.addListener(() {
      setState(() {
        _selectedIndex = _controller.index;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showDatePicker(String username) async {
    final selectedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2101));

    if (selectedDate != null) {
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first;
        final userRef = _firestore.collection('users').doc(userDoc.id);

        await userRef.update({'expiryDate': selectedDate});
      }
    }
  }

  Future<void> _showSubscriptionChangeDialog(
      BuildContext context, String username, String initialSubscription) async {
    String selectedSubscription = initialSubscription;

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Promijeni pretplatu za $username',
            style: const TextStyle(color: Colors.white),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  RadioListTile<String>(
                    activeColor: Colors.white,
                    title: const Text(
                      'Basic',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: 'basic',
                    groupValue: selectedSubscription,
                    onChanged: (String? value) {
                      setState(() {
                        selectedSubscription = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    activeColor: Colors.white,
                    title: const Text(
                      'Premium',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: 'premium',
                    groupValue: selectedSubscription,
                    onChanged: (String? value) {
                      setState(() {
                        selectedSubscription = value!;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                // Perform action when the dialog is dismissed
                Navigator.of(context).pop();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
              onPressed: () {
                // Perform action when the user confirms the selection
                _updateSubscription(username, selectedSubscription);
                Navigator.of(context).pop();
              },
              child: const Text('OK', style: TextStyle(color: CustomColors.primaryColor),),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteUser(String username) async {
    final usersCollection = _firestore.collection('users');
    final querySnapshot =
        await usersCollection.where('username', isEqualTo: username).get();

    if (querySnapshot.docs.isNotEmpty) {
      final userDoc = querySnapshot.docs.first;
      final userRef = usersCollection.doc(userDoc.id);

      await userRef.delete();
      await _firebaseAuth
          .authStateChanges()
          .firstWhere((user) => user?.uid == userDoc.id);
      await _firebaseAuth.currentUser?.delete();
    }
  }

  Future<void> _deleteUserFromWhitelist(String username) async {
    final whitelistCollection = _firestore.collection('whitelist');
    final whitelistQuerySnapshot =
        await whitelistCollection.where('username', isEqualTo: username).get();

    if (whitelistQuerySnapshot.docs.isNotEmpty) {
      final whitelistDoc = whitelistQuerySnapshot.docs.first;
      final whitelistRef = whitelistCollection.doc(whitelistDoc.id);
      await whitelistRef.delete();
    }
  }

  Future<void> _showDeleteConfirmationDialog(
      BuildContext context, String username) async {
    return showDialog<void>(
      context: context,
      barrierDismissible:
          false, // The user must tap a button to close the dialog
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Confirm Deletion',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Konfirm da se izbacuje $username?',
            style: const TextStyle(color: Colors.white),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Nemoj',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: const Text(
                'Reshi brata',
                style: TextStyle(color: CustomColors.primaryColor),
              ),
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
          title: const Text(
            'Dodaj korisnika',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: _usernameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Korisnicko ime',
              labelStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Kancel',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Dodaj',
                style: TextStyle(color: CustomColors.primaryColor),
              ),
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
            UserBubble(
                username: data['username'], expiryDate: data['expiryDate']),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all(CustomColors.primaryColor),
                    ),
                    onPressed: () {
                      _showDatePicker(data['username']);
                    },
                    child: const Icon(
                      Icons.calendar_month,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all(CustomColors.primaryColor),
                    ),
                    onPressed: () {
                      _showSubscriptionChangeDialog(
                          context, data['username'], data['subscription']);
                    },
                    child: const Icon(
                      Icons.payment,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all(CustomColors.primaryColor),
                    ),
                    onPressed: () {
                      _showDeleteConfirmationDialog(context, data['username']);
                    },
                    child: const Icon(
                      Icons.delete,
                      size: 20,
                      color: Colors.white,
                    ),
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
              children: snapshot.data!.docs
                  .map((document) => _buildUserItem(document))
                  .toList(),
            ),
          );
        });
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
              style: ButtonStyle(
                backgroundColor:
                    MaterialStateProperty.all(CustomColors.primaryColor),
              ),
              onPressed: () {
                _deleteUserFromWhitelist(data['username']);
              },
              child: const Icon(
                Icons.delete,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhitelistUserList() {
    return StreamBuilder(
        stream:
            _firestore.collection('whitelist').orderBy('username').snapshots(),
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
                  .map((document) => _buildWhitelistUserItem(document))
                  .toList(),
            ),
          );
        });
  }

  void _addUser(String username) {
    _firestore.collection('whitelist').add({'username': username});
  }

  void _updateSubscription(String username, String subscription) async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('username', isEqualTo: username)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final userDoc = querySnapshot.docs.first;
      final userRef = _firestore.collection('users').doc(userDoc.id);

      await userRef.update({'subscription': subscription.toLowerCase()});
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> lists = [_buildUserList(), _buildWhitelistUserList()];
    List<String> listNames = ['Aktivni', 'Whitelist'];

    return DefaultTabController(
      length: lists.length,
      child: Scaffold(
        backgroundColor: CustomColors.secondaryColor,
        appBar: TabBar(
          controller: _controller,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: CustomColors.primaryColor,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: List.generate(
            lists.length,
            (index) {
              return Tab(
                text: listNames[index],
              );
            },
          ),
        ),
        body: TabBarView(
          controller: _controller,
          children: List.generate(
            lists.length,
            (index) {
              return lists[index];
            },
          ),
        ),
        floatingActionButton: _selectedIndex == 1
            ? FloatingActionButton(
                foregroundColor: Colors.white,
                backgroundColor: CustomColors.primaryColor,
                onPressed: () {
                  _showUsernameEntryDialog(context);
                },
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }
}
