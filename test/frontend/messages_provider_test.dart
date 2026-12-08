import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/util/providers/MessagesSocketIoProvider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

// Fake Socket.IO client
class FakeSocket extends Fake implements IO.Socket {
  final handlers = <String, Function>{};
  final emitted = <Map<String, dynamic>>[];

  @override
  Function() on(String event, Function handler) {
    handlers[event] = handler;

    return () {
      handlers.remove(event);
    };
  }

  @override
  void off(String event, [Function? handler]) {
    handlers.remove(event);
  }

  @override
  void emit(String event, [dynamic data]) {
    emitted.add({
      'event': event,
      'data': data,
    });
  }

  void receive(String event, dynamic data) {
    handlers[event]?.call(data);
  }
}

// Test conversation data
Map<String, dynamic> conversationJson() {
  return {
    'conversation_id': 10,
    'username': 'asdf',
    'last_message': 'Hello',
    'timestamp': '2026-12-07T20:00:00Z',
    'unread_count': 2,
  };
}

// Test message data
Map<String, dynamic> messageJson({
  String? readAt,
}) {
  return {
    'message_id': 1,
    'conversation_id': 10,
    'sender_username': 'asdf',
    'content': 'Hello',
    'timestamp': '2026-12-07T20:00:00Z',
    'read_at': readAt,
  };
}

void main() {
  // ========================================
  // CONVERSATION MODEL
  // ========================================

  group('Conversation Model', () {
    test('Converts JSON into a Conversation', () {
      final conversation = Conversation.fromJson(conversationJson());

      expect(conversation.conversationId, '10');
      expect(conversation.username, 'asdf');
      expect(conversation.lastMessage, 'Hello');
      expect(conversation.unreadCount, 2);
      expect(
        conversation.timestamp,
        DateTime.parse(
          '2026-12-07T20:00:00Z',
        ).toLocal(),
      );
    });

    test('Supports string conversation IDs', () {
      final json = conversationJson();
      json['conversation_id'] = '10';

      final conversation = Conversation.fromJson(json);

      expect(conversation.conversationId, '10');
    });
  });

  // ========================================
  // MESSAGE MODEL
  // ========================================

  group('Message Model', () {
    test('Converts JSON into a Message', () {
      final message = Message.fromJson(messageJson());

      expect(message.messageId, '1');
      expect(message.conversationId, '10');
      expect(message.senderUsername, 'asdf');
      expect(message.content, 'Hello');
      expect(
        message.timestamp,
        DateTime.parse(
          '2026-12-07T20:00:00Z',
        ).toLocal(),
      );
    });

    test('Supports unread messages', () {
      final message = Message.fromJson(messageJson());

      expect(message.readAt, isNull);
    });

    test('Correctly parses read timestamps', () {
      final message = Message.fromJson(
        messageJson(
          readAt: '2026-12-07T20:01:00Z',
        ),
      );

      expect(
        message.readAt,
        DateTime.parse(
          '2026-12-07T20:01:00Z',
        ).toLocal(),
      );
    });
  });

  // ========================================
  // MESSAGES PROVIDER
  // ========================================

  group('Messages Provider', () {
    late FakeSocket socket;
    late MessagesProvider provider;

    setUp(() {
      socket = FakeSocket();
      provider = MessagesProvider(socket: socket);
    });

    tearDown(() {
      provider.dispose();
    });

    test('Starts with empty messaging state', () {
      expect(provider.conversations, isEmpty);
      expect(provider.messages, isEmpty);
      expect(provider.activeConversationId, isNull);
      expect(provider.isTyping('asdf'), isFalse);
    });

    test('Sets active conversation', () {
      provider.setActiveConversation('10');

      expect(provider.activeConversationId, '10');
    });

    test('Clears active conversation', () {
      provider.setActiveConversation('10');
      provider.setActiveConversation(null);

      expect(provider.activeConversationId, isNull);
    });

    test('Registers messaging socket listeners', () {
      provider.enableMessages();

      expect(
          socket.handlers.keys,
          containsAll([
            'conversations',
            'conversationMessages',
            'messageReceived',
            'messageError',
            'userTyping',
          ]));
    });

    test('Requests conversations when enabled', () {
      provider.enableMessages();

      expect(socket.emitted.last['event'], 'getConversations');
    });

    test('Loads received conversations', () {
      provider.enableMessages();

      socket.receive('conversations', [
        [conversationJson()],
      ]);

      expect(provider.conversations.length, 1);
      expect(provider.conversations.first.username, 'asdf');
      expect(provider.conversations.first.unreadCount, 2);
    });

    test('Loads conversation message history', () {
      provider.enableMessages();

      socket.receive('conversationMessages', [
        {
          'conversation_id': '10',
          'messages': [messageJson()],
        },
      ]);

      expect(provider.messages.length, 1);
      expect(provider.messages.first.content, 'Hello');
      expect(socket.emitted.last['event'], 'getConversations');
    });

    test('Receives new messages', () {
      provider.enableMessages();

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(provider.messages.length, 1);
      expect(provider.messages.first.content, 'Hello');
    });

    test('Prevents duplicate messages', () {
      provider.enableMessages();

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(provider.messages.length, 1);
    });

    test('Refreshes active conversation messages', () {
      provider.enableMessages();
      provider.setActiveConversation('10');

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(socket.emitted.last['event'], 'getMessages');
      expect(socket.emitted.last['data'], '10');
    });

    test('Refreshes inactive conversation list', () {
      provider.enableMessages();

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(socket.emitted.last['event'], 'getConversations');
    });

    test('Notifies listeners when a message arrives', () {
      provider.enableMessages();

      int notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(notifications, 1);
    });

    test('Activates typing indicator', () {
      provider.enableMessages();

      socket.receive('userTyping', [
        {'username': 'asdf'},
      ]);

      expect(provider.isTyping('asdf'), isTrue);
    });

    test('Clears typing indicator when message arrives', () {
      provider.enableMessages();

      socket.receive('userTyping', [
        {'username': 'asdf'},
      ]);

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(provider.isTyping('asdf'), isFalse);
    });

    testWidgets(
      'Typing indicator expires after three seconds',
      (tester) async {
        provider.enableMessages();

        socket.receive('userTyping', [
          {'username': 'asdf'},
        ]);

        expect(provider.isTyping('asdf'), isTrue);

        await tester.pump(
          const Duration(seconds: 3),
        );

        expect(provider.isTyping('asdf'), isFalse);
      },
    );
  });

  // ========================================
  // READ RECEIPTS
  // ========================================

  group('Read Receipts', () {
    late FakeSocket socket;
    late MessagesProvider provider;

    setUp(() {
      socket = FakeSocket();
      provider = MessagesProvider(socket: socket);
      provider.enableMessages();
    });

    tearDown(() {
      provider.dispose();
    });

    test('Registers read receipt listener', () {
      expect(
        socket.handlers.containsKey('messagesRead'),
        isTrue,
      );
    });

    test('Updates message read status and notifies listeners', () {
      socket.receive('messageReceived', [
        messageJson(),
      ]);

      expect(provider.messages.first.readAt, isNull);

      int notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      socket.receive('messagesRead', [
        {
          'message_id': 1,
          'conversation_id': 10,
          'read_at': '2026-12-07T20:01:00Z',
        },
      ]);

      expect(
        provider.messages.first.readAt,
        DateTime.parse(
          '2026-12-07T20:01:00Z',
        ).toLocal(),
      );

      expect(notifications, 1);
    });

    test('Does not update unrelated messages', () {
      final otherMessage = messageJson();
      otherMessage['message_id'] = 2;

      socket.receive('messageReceived', [
        messageJson(),
      ]);

      socket.receive('messageReceived', [
        otherMessage,
      ]);

      socket.receive('messagesRead', [
        {
          'message_id': 1,
          'conversation_id': 10,
          'read_at': '2026-12-07T20:01:00Z',
        },
      ]);

      expect(provider.messages[0].readAt, isNotNull);
      expect(provider.messages[1].readAt, isNull);
    });

    test('Ignores receipts for unknown messages or conversations', () {
      socket.receive('messageReceived', [
        messageJson(),
      ]);

      int notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      socket.receive('messagesRead', [
        {
          'message_id': 999,
          'conversation_id': 10,
          'read_at': '2026-12-07T20:01:00Z',
        },
      ]);

      socket.receive('messagesRead', [
        {
          'message_id': 1,
          'conversation_id': 999,
          'read_at': '2026-12-07T20:01:00Z',
        },
      ]);

      expect(provider.messages.first.readAt, isNull);
      expect(notifications, 0);
    });
  });

  // ========================================
  // PROVIDER CLEANUP
  // ========================================

  group('Provider Cleanup', () {
    test('Removes socket listeners on disposal', () {
      final socket = FakeSocket();
      final provider = MessagesProvider(socket: socket);

      provider.enableMessages();
      provider.dispose();

      expect(socket.handlers, isEmpty);
    });

    test('Clears typing indicators on disposal', () {
      final socket = FakeSocket();
      final provider = MessagesProvider(socket: socket);

      provider.enableMessages();

      socket.receive('userTyping', [
        {'username': 'asdf'},
      ]);

      provider.dispose();

      expect(provider.isTyping('asdf'), isFalse);
    });
  });
}

