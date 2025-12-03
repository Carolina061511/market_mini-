// lib/models/message.dart
class Message {
  final String text;
  final bool isBuyer; // true si es mensaje del comprador

  Message({required this.text, required this.isBuyer});
}
