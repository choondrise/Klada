import 'package:flutter/material.dart';

class SnackbarService {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSnackbar(String message) {
    final snackBar = SnackBar(content: Text(message));
    scaffoldMessengerKey.currentState?.showSnackBar(snackBar);
  }
}