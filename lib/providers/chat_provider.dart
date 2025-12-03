import 'package:flutter/material.dart';

class ChatProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _messages = [];
  // Cada mensaje: {'text': String, 'isBuyer': bool, 'timestamp': DateTime}

  List<Map<String, dynamic>> get messages => List.unmodifiable(_messages);

  void sendMessage(String text, {bool isBuyer = true}) {
    if (text.trim().isEmpty) return;
    _messages.add({
      'text': text.trim(),
      'isBuyer': isBuyer,
      'timestamp': DateTime.now(),
    });
    notifyListeners();
  }

  void addAutoReply(String text) {
    _messages.add({
      'text': text,
      'isBuyer': false,
      'timestamp': DateTime.now(),
    });
    notifyListeners();
  }

  void clear() {
    _messages.clear();
    notifyListeners();
  }
}
