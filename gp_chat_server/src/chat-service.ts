import { Database } from "sqlite";
import { ChatSession } from "./types";

export async function createChatSession(
  db: Database,
  createdBy: string,
  title: string
) {
  const result = await db.run(
    "INSERT INTO chat_sessions (createdBy, title) VALUES (?, ?)",
    [createdBy, title]
  );
  return result.lastID;
}

export async function getChatSessionsOfUser(
  db: Database,
  userId: string
): Promise<Array<ChatSession>> {
  return db.all(
    `
    SELECT cs.*, 
           COUNT(csu.userId) as membersCount
    FROM chat_sessions cs
    LEFT JOIN chat_session_users csu ON cs.id = csu.chatSessionId
    WHERE csu.userId = ?
    GROUP BY cs.id
    ORDER BY cs.createdAt DESC
  `,
    [userId]
  );
}

export async function getChatSessionsByOwner(
  db: Database,
  ownerId: string
): Promise<Array<ChatSession>> {
  return db.all(
    `
    SELECT cs.*, 
           COUNT(csu.userId) as membersCount
    FROM chat_sessions cs
    LEFT JOIN chat_session_users csu ON cs.id = csu.chatSessionId
    WHERE cs.createdBy = ?
    GROUP BY cs.id
    ORDER BY cs.createdAt DESC
  `,
    [ownerId]
  );
}

export async function getChatSessionById(
  db: Database,
  chatSessionId: number
): Promise<ChatSession | undefined> {
  return db.get(
    `
    SELECT cs.*, 
            COUNT(csu.userId) as membersCount
    FROM chat_sessions cs
    LEFT JOIN chat_session_users csu ON cs.id = csu.chatSessionId
    WHERE cs.id = ?
    GROUP BY cs.id
  `,
    [chatSessionId]
  );
}

export async function saveMessage(
  db: Database,
  chatSessionId: number,
  sender: string,
  message: string
) {
  await db.run(
    "UPDATE chat_sessions SET updatedAt = CURRENT_TIMESTAMP WHERE id = ?",
    [chatSessionId]
  );

  await db.run(
    "INSERT INTO messages (chatSessionId, sender, message) VALUES (?, ?, ?)",
    [chatSessionId, sender, message]
  );
}

export async function deleteChatSession(
  db: Database,
  chatSessionId: number
): Promise<void> {
  await db.run("DELETE FROM chat_sessions WHERE id = ?", [chatSessionId]);
}

export async function joinChatSession(
  db: Database,
  chatSessionId: number,
  userId: string
): Promise<void> {
  const currentRecord = await db.get(
    "SELECT * FROM chat_session_users WHERE chatSessionId = ? AND userId = ?",
    [chatSessionId, userId]
  );
  if (currentRecord) {
    return;
  }
  await db.run(
    "INSERT INTO chat_session_users (chatSessionId, userId) VALUES (?, ?)",
    [chatSessionId, userId]
  );
}

export async function leaveChatSession(
  db: Database,
  chatSessionId: number,
  userId: string
): Promise<void> {
  await db.run(
    "DELETE FROM chat_session_users WHERE userId = ? AND chatSessionId = ?",
    [userId, chatSessionId]
  );
}
