import { pgClient, io } from "../server.js";

// Send a message
export const sendMessage = (socket) => {
  socket.on("sendMessage", async (data) => {
    try {
      const sender = socket.data.username;
      const { receiver, content } = data;

      if (!sender || !receiver || !content?.trim() || sender === receiver) {
        return socket.emit("messageError", {
          message: "Invalid message",
        });
      }

      // Verify accepted connection
      const connection = await pgClient.query(
        `
        SELECT request_id
        FROM users.connection_requests
        WHERE status = 1
        AND (
          (sender_username = $1 AND receiver_username = $2)
          OR
          (sender_username = $2 AND receiver_username = $1)
        )
        `,
        [sender, receiver],
      );

      if (!connection.rows.length) {
        return socket.emit("messageError", {
          message: "You must be connected to send messages",
        });
      }

      // Find or create conversation
      const conversation = await pgClient.query(
        `
        INSERT INTO messaging.conversations
          (participant_one, participant_two)
        VALUES (LEAST($1::varchar, $2::varchar),
                GREATEST($1::varchar, $2::varchar))
        ON CONFLICT (participant_one, participant_two)
        DO UPDATE SET participant_one = EXCLUDED.participant_one
        RETURNING conversation_id
        `,
        [sender, receiver],
      );

      const conversationId = conversation.rows[0].conversation_id;

      // Save message
      const result = await pgClient.query(
        `
        INSERT INTO messaging.messages
          (conversation_id, sender_username, content)
        VALUES ($1, $2, $3)
        RETURNING *
        `,
        [conversationId, sender, content.trim()],
      );

      const message = result.rows[0];

      // Deliver message to both users
      io.to(`user: ${sender}`)
        .to(`user: ${receiver}`)
        .emit("messageReceived", message);
    } catch (error) {
      console.error("SEND MESSAGE ERROR:", error);

      socket.emit("messageError", {
        message: "Could not send message",
      });
    }
  });
};

// Get User Conversations
export const getConversations = (socket) => {
  socket.on("getConversations", async () => {
    try {
      const username = socket.data.username;

      if (!username) {
        return socket.emit("messageError", {
          message: "User not authenticated",
        });
      }

      const result = await pgClient.query(
        `
        SELECT
          c.conversation_id,
          CASE
            WHEN c.participant_one = $1
            THEN c.participant_two
            ELSE c.participant_one
          END AS username,
          m.content AS last_message,
          m.timestamp,
          (
            SELECT COUNT(*)::int
            FROM messaging.messages
            WHERE conversation_id = c.conversation_id
              AND sender_username != $1
              AND read_at IS NULL
          ) AS unread_count
        FROM messaging.conversations c
        JOIN LATERAL (
          SELECT content, timestamp
          FROM messaging.messages
          WHERE conversation_id = c.conversation_id
          ORDER BY message_id DESC
          LIMIT 1
        ) m ON true
        WHERE c.participant_one = $1
           OR c.participant_two = $1
        ORDER BY m.timestamp DESC
        `,
        [username],
      );

      socket.emit("conversations", result.rows);
    } catch (error) {
      console.error("GET CONVERSATIONS ERROR:", error);

      socket.emit("messageError", {
        message: "Could not load conversations",
      });
    }
  });
};
// Get User Messages
export const getMessages = (socket) => {
  socket.on("getMessages", async (conversationId) => {
    try {
      const username = socket.data.username;

      if (!username || !conversationId) {
        return socket.emit("messageError", {
          message: "Invalid conversation",
        });
      }

      // Mark incoming messages as read
      const readMessages = await pgClient.query(
        `
        UPDATE messaging.messages m
        SET read_at = NOW()
        FROM messaging.conversations c
        WHERE m.conversation_id = c.conversation_id
          AND c.conversation_id = $1
          AND (c.participant_one = $2 OR c.participant_two = $2)
          AND m.sender_username != $2
          AND m.read_at IS NULL
        RETURNING m.message_id, m.sender_username, m.read_at
        `,
        [conversationId, username],
      );

      // Notify original senders
      for (const message of readMessages.rows) {
        io.to(`user: ${message.sender_username}`).emit("messagesRead", {
          conversation_id: conversationId,
          message_id: message.message_id,
          read_at: message.read_at,
        });
      }

      // Retrieve conversation history
      const result = await pgClient.query(
        `
        SELECT m.*
        FROM messaging.messages m
        JOIN messaging.conversations c
          ON m.conversation_id = c.conversation_id
        WHERE c.conversation_id = $1
          AND (c.participant_one = $2 OR c.participant_two = $2)
        ORDER BY m.message_id ASC
        `,
        [conversationId, username],
      );

      socket.emit("conversationMessages", {
        conversation_id: conversationId,
        messages: result.rows,
      });
    } catch (error) {
      console.error("GET MESSAGES ERROR:", error);

      socket.emit("messageError", {
        message: "Could not load messages",
      });
    }
  });
};

// Typing Indicator
export const typingIndicator = (socket) => {
  socket.on("typing", async (receiver) => {
    try {
      const sender = socket.data.username;

      if (
        !sender ||
        typeof receiver !== "string" ||
        !receiver ||
        sender === receiver
      )
        return;

      const connection = await pgClient.query(
        `
        SELECT request_id
        FROM users.connection_requests
        WHERE status = 1
        AND (
          (sender_username = $1 AND receiver_username = $2)
          OR
          (sender_username = $2 AND receiver_username = $1)
        )
        `,
        [sender, receiver],
      );

      if (!connection.rows.length) return;
      io.to(`user: ${receiver}`).emit("userTyping", {
        username: sender,
      });
    } catch (error) {
      console.error("TYPING ERROR:", error);
    }
  });
};
