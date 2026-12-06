/// Holds one in-memory message and identifies whether the student sent it.
class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({
    required this.text,
    required this.isUser,
  });
}
