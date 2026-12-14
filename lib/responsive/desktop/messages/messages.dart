import 'package:flutter/material.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/util/socket_io/socket_io_client.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/util/providers/ConnectionsSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/MessagesSocketIoProvider.dart';

import '../../../util/ui/CarbonCircleAvatar.dart';
import 'chatWindow.dart';

class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  String search = "";

  @override
  Widget build(BuildContext context) {
    final conversations = context
        .watch<MessagesProvider>()
        .conversations
        .where(
          (conversation) => conversation.username
              .toLowerCase()
              .contains(search.toLowerCase()),
        )
        .toList();

    final connections = context.watch<ConnectionsProvider>().connections;

    return Hero(
      tag: "messages",
      flightShuttleBuilder: textFlightShuttleBuilder,
      child: Container(
        constraints: 100.w(context) > 2560
            ? const BoxConstraints(minHeight: 900, minWidth: 185)
            : const BoxConstraints(minHeight: 450, minWidth: 185),
        decoration: BoxDecoration(
          color: deckColor,
          border: Border.all(
            color: const Color.fromARGB(147, 58, 58, 58),
          ),
          boxShadow: const [],
        ),
        width: 12.5.w(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                1.w(context),
                1.5.w(context),
                1.w(context),
                1.w(context),
              ),
              child: Text(
                'Messages',
                style: GoogleFonts.montserrat(
                  textStyle: TextStyle(
                    fontSize: 4.sp(context),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(
                  1.w(context),
                  0,
                  1.w(context),
                  2.w(context),
                ),
                constraints: const BoxConstraints(
                  minWidth: 250,
                  minHeight: 650,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1.w(context)),
                  color: tran,
                  border: Border.all(color: deckBorderColor),
                ),
                child: Column(
                  children: [
                    // Search Conversations
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            search = value;
                          });
                        },
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                        ),
                        decoration: InputDecoration(
                          hintText: "Search messages",
                          hintStyle: GoogleFonts.montserrat(
                            fontSize: 10,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 15,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 28,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 6,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: deckBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: deckBorderColor,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Conversation List
                    Expanded(
                      child: ListView.builder(
                        itemCount: conversations.length,
                        itemBuilder: (context, index) {
                          final conversation = conversations[index];

                          final online = connections.any(
                            (connection) =>
                                connection.online &&
                                (connection.senderUsername ==
                                        conversation.username ||
                                    connection.receiverUsername ==
                                        conversation.username),
                          );

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              hoverColor: Colors.white.withOpacity(0.05),
                              onTap: () {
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
                                          conversationId:
                                              conversation.conversationId,
                                          username: conversation.username,
                                          onClose: () {
                                            Navigator.of(dialogContext).pop();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    // Avatar and Presence
                                    Stack(
                                      children: [
                                        CarbonCircleAvatar(
                                          width: 34,
                                        ),
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: online
                                                  ? Colors.greenAccent
                                                  : Colors.grey,
                                              border: Border.all(
                                                color: deckColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(width: 8),

                                    // Conversation Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            conversation.username,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            conversation.lastMessage,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.montserrat(
                                              fontSize: 10,
                                              color: Colors.white54,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            DateFormat('h:mm a').format(
                                              conversation.timestamp.toLocal(),
                                            ),
                                            style: GoogleFonts.montserrat(
                                              fontSize: 9,
                                              color: Colors.white38,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Unread Message Indicator
                                    if (conversation.unreadCount > 0)
                                      Container(
                                        margin: const EdgeInsets.only(
                                          left: 4,
                                        ),
                                        padding: const EdgeInsets.all(5),
                                        decoration: const BoxDecoration(
                                          color: Colors.pinkAccent,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          conversation.unreadCount.toString(),
                                          style: GoogleFonts.montserrat(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
