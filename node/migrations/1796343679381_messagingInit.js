export const shorthands = undefined;

export const up = (pgm) => {
  pgm.sql(`
    CREATE SCHEMA messaging;

    CREATE TABLE messaging.conversations (
      conversation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
      participant_one VARCHAR NOT NULL,
      participant_two VARCHAR NOT NULL,
      created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

      CONSTRAINT unique_conversation
        UNIQUE (participant_one, participant_two),

      CONSTRAINT ordered_participants
        CHECK (participant_one < participant_two)
    );

    CREATE TABLE messaging.messages (
      message_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
      conversation_id BIGINT NOT NULL,
      sender_username VARCHAR NOT NULL,
      content TEXT NOT NULL,
      timestamp TIMESTAMPTZ DEFAULT NOW() NOT NULL,
      read_at TIMESTAMPTZ,

      CONSTRAINT fk_conversation
        FOREIGN KEY (conversation_id)
        REFERENCES messaging.conversations(conversation_id)
        ON DELETE CASCADE
    );

    CREATE INDEX messages_conversation_idx
    ON messaging.messages (conversation_id, message_id);

    GRANT USAGE ON SCHEMA messaging TO carbon_user;

    GRANT SELECT, INSERT, UPDATE, DELETE
    ON ALL TABLES IN SCHEMA messaging TO carbon_user;
  `);
};

export const down = (pgm) => {};
