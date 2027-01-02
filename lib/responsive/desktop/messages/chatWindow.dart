import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/ConnectionsSocketIoProvider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/util/providers/MessagesSocketIoProvider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../util/providers/userProvider.dart';
import '../../../util/ui/CarbonCircleAvatar.dart';

class ChatWindow extends StatefulWidget {
  const ChatWindow({
    super.key,
    required this.conversationId,
    required this.recipientUsername,
    required this.onClose,
  });

  final String? conversationId;
  final String recipientUsername;
  final VoidCallback onClose;

  @override
  State<ChatWindow> createState() => _ChatWindowState();
}

class _ChatWindowState extends State<ChatWindow> {
  final TextEditingController _messageController = TextEditingController();

  late MessagesProvider _messagesProvider;
  DateTime? _lastTyping;

  void onTyping(String value) {
    if (value.trim().isEmpty || !SocketIoClient.socket.connected) return;

    final now = DateTime.now();

    if (_lastTyping == null ||
        now.difference(_lastTyping!).inMilliseconds >= 1000) {
      SocketIoClient.socket.emit("typing", widget.recipientUsername);
      _lastTyping = now;
    }
  }

  void sendMessage() {
    final content = _messageController.text.trim();

    if (content.isEmpty || !SocketIoClient.socket.connected) return;

    SocketIoClient.socket.emit("sendMessage", {
      "receiver": widget.recipientUsername,
      "content": content,
    });

    _messageController.clear();
  }

  @override
  void initState() {
    super.initState();

    _messagesProvider = context.read<MessagesProvider>();

    _messagesProvider.setActiveConversation(widget.conversationId);

    if (widget.conversationId != null) {
      SocketIoClient.socket.emit(
        "getMessages",
        widget.conversationId,
      );
    }
  }

  @override
  void dispose() {
    _messagesProvider.setActiveConversation(null);
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final username = context.watch<UserProvider>().username;
    final messagesProvider = context.watch<MessagesProvider>();
    final connectionsProvider = context.watch<ConnectionsProvider>();
    final recipientConnectionData = connectionsProvider.connections.firstWhere(
        (connection) =>
            connection.receiverUsername == username ||
            connection.senderUsername == username);
    String recipientUsername =
        recipientConnectionData.receiverUsername == username
            ? recipientConnectionData.senderUsername
            : recipientConnectionData.receiverUsername;
    bool recipientIsOnline = recipientConnectionData.online;

    String? conversationId = widget.conversationId;

    if (conversationId == null) {
      for (final conversation in messagesProvider.conversations) {
        if (conversation.username == widget.recipientUsername) {
          conversationId = conversation.conversationId;
          break;
        }
      }
    }

    messagesProvider.setActiveConversation(conversationId);

    final messages = messagesProvider.messages
        .where(
          (message) => message.conversationId == conversationId,
        )
        .toList();

    // Identify the latest outgoing message
    final lastSentIndex = messages.lastIndexWhere(
      (message) => message.senderUsername == username,
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        height: 420,
        decoration: BoxDecoration(
          color: deckColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: deckBorderColor),
        ),
        child: Column(
          children: [
            // Chat Header
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CarbonCircleAvatar(
                      username: recipientUsername,
                      statusColor: recipientIsOnline ? green : red,
                      width: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.recipientUsername,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),

            // Message History
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                reverse: true,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final messageIndex = messages.length - 1 - index;
                  final message = messages[messageIndex];
                  final isMine = message.senderUsername == username;

                  final showReceipt = isMine && messageIndex == lastSentIndex;

                  return Align(
                    alignment:
                        isMine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: isMine
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Container(
                            constraints: const BoxConstraints(maxWidth: 220),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? Colors.purple.withOpacity(0.25)
                                  : Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  message.content,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('h:mm a')
                                      .format(message.timestamp),
                                  style: GoogleFonts.montserrat(
                                    fontSize: 9,
                                    color: Colors.white38,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Read Receipt
                          if (showReceipt)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 4,
                                right: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    message.readAt != null
                                        ? Icons.done_all
                                        : Icons.done,
                                    size: 12,
                                    color: Colors.white54,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    message.readAt != null ? "Read" : "Sent",
                                    style: GoogleFonts.montserrat(
                                      fontSize: 9,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            Divider(color: deckBorderColor, height: 1),

            // Typing Indicator
            if (messagesProvider.isTyping(widget.recipientUsername))
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "${widget.recipientUsername} is typing...",
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: Colors.white54,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),

            Divider(color: deckBorderColor, height: 1),

            // Message Input
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      onChanged: onTyping,
                      onSubmitted: (_) => sendMessage(),
                      decoration: const InputDecoration(
                        hintText: "Type a message...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(Icons.send, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openChatWindow(
  BuildContext context,
  String? conversationId,
  String username,
) {
  showDialog(
    context: context,
    barrierColor: Colors.transparent,
    builder: (dialogContext) {
      return Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: EdgeInsets.only(
            right: 12.5.w(context) + 10,
            bottom: 10,
          ),
          child: ChatWindow(
            conversationId: conversationId,
            recipientUsername: username,
            onClose: () {
              Navigator.of(dialogContext).pop();
            },
          ),
        ),
      );
    },
  );
}
