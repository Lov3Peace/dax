import 'package:flutter/material.dart';
import 'package:flutter_application_1/util/socket_io/socket_io_client.dart';
import 'dart:async';

class Conversation {
  final String conversationId;
  final String username;
  final String lastMessage;
  final DateTime timestamp;
  final int unreadCount;

  Conversation({
    required this.conversationId,
    required this.username,
    required this.lastMessage,
    required this.timestamp,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      conversationId: json["conversation_id"].toString(),
      username: json["username"],
      lastMessage: json["last_message"],
      timestamp: DateTime.parse(json["timestamp"]).toLocal(),
      unreadCount: json["unread_count"],
    );
  }
}

class Message {
  final String messageId;
  final String conversationId;
  final String senderUsername;
  final String content;
  final DateTime timestamp;
  final DateTime? readAt;

  Message({
    required this.messageId,
    required this.conversationId,
    required this.senderUsername,
    required this.content,
    required this.timestamp,
    required this.readAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      messageId: json["message_id"].toString(),
      conversationId: json["conversation_id"].toString(),
      senderUsername: json["sender_username"],
      content: json["content"],
      timestamp: DateTime.parse(json["timestamp"]).toLocal(),
      readAt: json["read_at"] != null
          ? DateTime.parse(json["read_at"]).toLocal()
          : null,
    );
  }
}

class MessagesProvider extends ChangeNotifier {
  List<Conversation> conversations = [];
  List<Message> messages = [];
  String? activeConversationId;

  // Typing indicators
  final Map<String, Timer> _typingTimers = {};

  bool isTyping(String username) {
    return _typingTimers.containsKey(username);
  }

  void enableMessages() {
    final socket = SocketIoClient.socket;

    socket.off("conversations");
    socket.off("conversationMessages");
    socket.off("messageReceived");
    socket.off("messageError");
    socket.off("userTyping");

    // Retrieve existing conversations
    socket.on("conversations", (data) {
      conversations = (data[0] as List)
          .map(
            (item) => Conversation.fromJson(Map.from(item)),
          )
          .toList();

      print("CONVERSATIONS LOADED: ${conversations.length}");
      notifyListeners();
    });

    // Retrieve conversation history
    socket.on("conversationMessages", (data) {
      messages = (data[0]["messages"] as List)
          .map(
            (item) => Message.fromJson(Map.from(item)),
          )
          .toList();

      notifyListeners();

      socket.emit("getConversations");
    });

    // Receive new messages
    socket.on("messageReceived", (data) {
      final message = Message.fromJson(
        Map<String, dynamic>.from(data[0]),
      );

      _typingTimers.remove(message.senderUsername)?.cancel();

      if (!messages.any(
        (existing) => existing.messageId == message.messageId,
      )) {
        messages.add(message);
      }

      notifyListeners();

      if (activeConversationId == message.conversationId) {
        socket.emit("getMessages", message.conversationId);
      } else {
        socket.emit("getConversations");
      }
    });

    // Receive typing indicators
    socket.on("userTyping", (data) {
      print("USER TYPING RECEIVED: $data");
      final username = data[0]["username"] as String;

      _typingTimers[username]?.cancel();

      _typingTimers[username] = Timer(
        const Duration(seconds: 3),
        () {
          _typingTimers.remove(username);
          notifyListeners();
        },
      );

      notifyListeners();
    });

    // Messaging errors
    socket.on("messageError", (data) {
      print("MESSAGE ERROR: $data");
    });

    socket.emit("getConversations");
  }

  void setActiveConversation(String? conversationId) {
    activeConversationId = conversationId;
  }

  @override
  void dispose() {
    SocketIoClient.socket.off("userTyping");
    SocketIoClient.socket.off("conversations");
    SocketIoClient.socket.off("conversationMessages");
    SocketIoClient.socket.off("messageReceived");
    SocketIoClient.socket.off("messageError");

    for (final timer in _typingTimers.values) {
      timer.cancel();
    }

    _typingTimers.clear();
    super.dispose();
  }
}
