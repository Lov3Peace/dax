import { test, mock, beforeEach } from "node:test";
import assert from "node:assert/strict";

// Mock PostgreSQL
const pgClient = {
  query: mock.fn(),
};

// Mock Socket.IO
const io = {
  to: mock.fn(() => io),
  emit: mock.fn(),
};

// Prevent the actual server from starting
mock.module("../../node/server.js", {
  namedExports: { pgClient, io },
});

const { sendMessage, getConversations, getMessages, typingIndicator } =
  await import("../../node/controllers/messagesController.js");

// Mock client socket
function createSocket(username = "PrimeApe") {
  return {
    data: { username },
    on: mock.fn(),
    emit: mock.fn(),
  };
}

// Reset mocks before each test
beforeEach(() => {
  pgClient.query.mock.resetCalls();
  pgClient.query.mock.mockImplementation(async () => ({
    rows: [],
  }));

  io.to.mock.resetCalls();
  io.emit.mock.resetCalls();
});

// ========================================
// SEND MESSAGE
// ========================================

test("sendMessage rejects unauthenticated users", async () => {
  const socket = createSocket(null);
  sendMessage(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "asdf",
    content: "Hello",
  });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid message" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("sendMessage rejects empty messages", async () => {
  const socket = createSocket();
  sendMessage(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "asdf",
    content: "   ",
  });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid message" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("sendMessage rejects missing recipients", async () => {
  const socket = createSocket();
  sendMessage(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({ content: "Hello" });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid message" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("sendMessage rejects messaging yourself", async () => {
  const socket = createSocket();
  sendMessage(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "PrimeApe",
    content: "Hello",
  });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid message" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("sendMessage rejects unaccepted connections", async () => {
  const socket = createSocket();
  sendMessage(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "asdf",
    content: "Hello",
  });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "You must be connected to send messages" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 1);
  assert.equal(io.emit.mock.callCount(), 0);
});

test("sendMessage saves and delivers a valid message", async () => {
  const socket = createSocket();
  sendMessage(socket);

  const message = {
    message_id: "1",
    conversation_id: "10",
    sender_username: "PrimeApe",
    content: "Hello",
  };

  pgClient.query.mock.mockImplementation(async (sql) => {
    if (sql.includes("FROM users.connection_requests")) {
      return { rows: [{ request_id: "1" }] };
    }

    if (sql.includes("INSERT INTO messaging.conversations")) {
      return { rows: [{ conversation_id: "10" }] };
    }

    if (sql.includes("INSERT INTO messaging.messages")) {
      return { rows: [message] };
    }

    throw new Error("Unexpected SQL query");
  });
  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "asdf",
    content: "  Hello  ",
  });

  assert.equal(pgClient.query.mock.callCount(), 3);

  assert.deepEqual(pgClient.query.mock.calls[0].arguments[1], [
    "PrimeApe",
    "asdf",
  ]);

  assert.deepEqual(pgClient.query.mock.calls[1].arguments[1], [
    "PrimeApe",
    "asdf",
  ]);

  assert.deepEqual(pgClient.query.mock.calls[2].arguments[1], [
    "10",
    "PrimeApe",
    "Hello",
  ]);

  assert.deepEqual(io.to.mock.calls[0].arguments, ["user: PrimeApe"]);

  assert.deepEqual(io.to.mock.calls[1].arguments, ["user: asdf"]);

  assert.deepEqual(io.emit.mock.calls[0].arguments, [
    "messageReceived",
    message,
  ]);
});

test("sendMessage handles database errors", async () => {
  const socket = createSocket();
  sendMessage(socket);

  pgClient.query.mock.mockImplementation(async () => {
    throw new Error("Database unavailable");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler({
    receiver: "asdf",
    content: "Hello",
  });

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Could not send message" },
  ]);

  assert.equal(io.emit.mock.callCount(), 0);
});

// ========================================
// GET CONVERSATIONS
// ========================================

test("getConversations rejects unauthenticated users", async () => {
  const socket = createSocket(null);
  getConversations(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler();

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "User not authenticated" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("getConversations returns user conversations", async () => {
  const socket = createSocket();
  getConversations(socket);

  const conversations = [
    {
      conversation_id: "10",
      username: "asdf",
      last_message: "Hello",
      timestamp: "2026-12-07T20:00:00Z",
      unread_count: 2,
    },
  ];

  pgClient.query.mock.mockImplementation(async () => ({
    rows: conversations,
  }));

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler();

  assert.deepEqual(pgClient.query.mock.calls[0].arguments[1], ["PrimeApe"]);

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "conversations",
    conversations,
  ]);
});

test("getConversations returns an empty conversation list", async () => {
  const socket = createSocket();
  getConversations(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler();

  assert.deepEqual(socket.emit.mock.calls[0].arguments, ["conversations", []]);
});

test("getConversations handles database errors", async () => {
  const socket = createSocket();
  getConversations(socket);

  pgClient.query.mock.mockImplementation(async () => {
    throw new Error("Database unavailable");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler();

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Could not load conversations" },
  ]);
});

// ========================================
// GET MESSAGES
// ========================================

test("getMessages rejects unauthenticated users", async () => {
  const socket = createSocket(null);
  getMessages(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid conversation" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("getMessages rejects missing conversation IDs", async () => {
  const socket = createSocket();
  getMessages(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler(null);

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Invalid conversation" },
  ]);

  assert.equal(pgClient.query.mock.callCount(), 0);
});

test("getMessages requests read status update and returns history", async () => {
  const socket = createSocket();
  getMessages(socket);

  const messages = [
    {
      message_id: "1",
      conversation_id: "10",
      sender_username: "asdf",
      content: "Hello",
      read_at: "2026-12-07T20:00:00Z",
    },
  ];

  pgClient.query.mock.mockImplementation(async (sql) => {
    if (sql.includes("UPDATE messaging.messages")) {
      return { rows: [] };
    }

    if (sql.includes("SELECT m.*")) {
      return { rows: messages };
    }

    throw new Error("Unexpected SQL query");
  });
  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.equal(pgClient.query.mock.callCount(), 2);

  assert.match(
    pgClient.query.mock.calls[0].arguments[0],
    /UPDATE messaging\.messages/,
  );

  assert.deepEqual(pgClient.query.mock.calls[0].arguments[1], [
    "10",
    "PrimeApe",
  ]);

  assert.deepEqual(pgClient.query.mock.calls[1].arguments[1], [
    "10",
    "PrimeApe",
  ]);

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "conversationMessages",
    {
      conversation_id: "10",
      messages,
    },
  ]);
});

test("getMessages returns empty history when no rows are found", async () => {
  const socket = createSocket();
  getMessages(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "conversationMessages",
    {
      conversation_id: "10",
      messages: [],
    },
  ]);
});

test("getMessages handles database errors", async () => {
  const socket = createSocket();
  getMessages(socket);

  pgClient.query.mock.mockImplementation(async () => {
    throw new Error("Database unavailable");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "messageError",
    { message: "Could not load messages" },
  ]);
});

// ========================================
// READ RECEIPTS
// ========================================

test("getMessages sends read receipts to the original sender", async () => {
  const socket = createSocket();
  getMessages(socket);

  const readAt = "2026-12-07T20:01:00Z";

  pgClient.query.mock.mockImplementation(async (sql) => {
    if (sql.includes("UPDATE messaging.messages")) {
      return {
        rows: [
          {
            message_id: "1",
            sender_username: "asdf",
            read_at: readAt,
          },
        ],
      };
    }

    if (sql.includes("SELECT m.*")) {
      return { rows: [] };
    }

    throw new Error("Unexpected SQL query");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.equal(io.to.mock.callCount(), 1);
  assert.equal(io.emit.mock.callCount(), 1);

  assert.deepEqual(io.to.mock.calls[0].arguments, ["user: asdf"]);

  assert.deepEqual(io.emit.mock.calls[0].arguments, [
    "messagesRead",
    {
      conversation_id: "10",
      message_id: "1",
      read_at: readAt,
    },
  ]);
});

test("getMessages does not emit receipts when no messages are newly read", async () => {
  const socket = createSocket();
  getMessages(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.equal(pgClient.query.mock.callCount(), 2);
  assert.equal(io.to.mock.callCount(), 0);
  assert.equal(io.emit.mock.callCount(), 0);

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "conversationMessages",
    {
      conversation_id: "10",
      messages: [],
    },
  ]);
});

test("getMessages emits receipts for multiple newly read messages", async () => {
  const socket = createSocket();
  getMessages(socket);

  const readAt = "2026-12-07T20:01:00Z";

  const readMessages = [
    {
      message_id: "1",
      sender_username: "asdf",
      read_at: readAt,
    },
    {
      message_id: "2",
      sender_username: "asdf",
      read_at: readAt,
    },
  ];

  pgClient.query.mock.mockImplementation(async (sql) => {
    if (sql.includes("UPDATE messaging.messages")) {
      return { rows: readMessages };
    }

    if (sql.includes("SELECT m.*")) {
      return { rows: [] };
    }

    throw new Error("Unexpected SQL query");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.equal(io.to.mock.callCount(), 2);
  assert.equal(io.emit.mock.callCount(), 2);

  for (let i = 0; i < readMessages.length; i++) {
    assert.deepEqual(io.to.mock.calls[i].arguments, ["user: asdf"]);

    assert.deepEqual(io.emit.mock.calls[i].arguments, [
      "messagesRead",
      {
        conversation_id: "10",
        message_id: readMessages[i].message_id,
        read_at: readAt,
      },
    ]);
  }
});

test("getMessages restricts read receipts to authorized conversations", async () => {
  const socket = createSocket("UnauthorizedUser");
  getMessages(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("10");

  assert.equal(pgClient.query.mock.callCount(), 2);

  const [sql, params] = pgClient.query.mock.calls[0].arguments;

  assert.match(sql, /c\.participant_one = \$2 OR c\.participant_two = \$2/);

  assert.match(sql, /m\.sender_username != \$2/);
  assert.match(sql, /m\.read_at IS NULL/);
  assert.match(sql, /RETURNING m\.message_id/);

  assert.deepEqual(params, ["10", "UnauthorizedUser"]);

  assert.equal(io.to.mock.callCount(), 0);
  assert.equal(io.emit.mock.callCount(), 0);

  assert.deepEqual(socket.emit.mock.calls[0].arguments, [
    "conversationMessages",
    {
      conversation_id: "10",
      messages: [],
    },
  ]);
});

// ========================================
// TYPING INDICATOR
// ========================================

test("typingIndicator rejects unauthenticated users", async () => {
  const socket = createSocket(null);
  typingIndicator(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("asdf");

  assert.equal(pgClient.query.mock.callCount(), 0);
  assert.equal(io.emit.mock.callCount(), 0);
});

test("typingIndicator rejects invalid recipients", async () => {
  const socket = createSocket();
  typingIndicator(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler(null);
  await handler("");
  await handler(123);

  assert.equal(pgClient.query.mock.callCount(), 0);
  assert.equal(io.emit.mock.callCount(), 0);
});

test("typingIndicator rejects typing events to yourself", async () => {
  const socket = createSocket();
  typingIndicator(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("PrimeApe");

  assert.equal(pgClient.query.mock.callCount(), 0);
  assert.equal(io.emit.mock.callCount(), 0);
});

test("typingIndicator rejects unaccepted connections", async () => {
  const socket = createSocket();
  typingIndicator(socket);

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("asdf");

  assert.equal(pgClient.query.mock.callCount(), 1);
  assert.equal(io.emit.mock.callCount(), 0);
});

test("typingIndicator forwards typing events to the recipient", async () => {
  const socket = createSocket();
  typingIndicator(socket);

  pgClient.query.mock.mockImplementation(async () => ({
    rows: [{ request_id: "1" }],
  }));

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("asdf");

  assert.deepEqual(pgClient.query.mock.calls[0].arguments[1], [
    "PrimeApe",
    "asdf",
  ]);

  assert.equal(io.to.mock.callCount(), 1);

  assert.deepEqual(io.to.mock.calls[0].arguments, ["user: asdf"]);

  assert.deepEqual(io.emit.mock.calls[0].arguments, [
    "userTyping",
    { username: "PrimeApe" },
  ]);
});

test("typingIndicator handles database errors", async () => {
  const socket = createSocket();
  typingIndicator(socket);

  pgClient.query.mock.mockImplementation(async () => {
    throw new Error("Database unavailable");
  });

  const handler = socket.on.mock.calls[0].arguments[1];

  await handler("asdf");

  assert.equal(io.emit.mock.callCount(), 0);
});
