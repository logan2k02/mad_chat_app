import { open } from "sqlite";
import sqlite3 from "sqlite3";

export async function initDB() {
  const db = await open({
    filename: ":memory:",
    driver: sqlite3.Database,
  });

  await db.exec(`
    CREATE TABLE IF NOT EXISTS chat_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      createdBy TEXT,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      updatedAt DATETIME,
      title TEXT
    )
  `);

  await db.exec(`
    CREATE TABLE IF NOT EXISTS chat_session_users (
      chatSessionId INTEGER,
      userId TEXT,
      PRIMARY KEY (chatSessionId, userId),
      FOREIGN KEY (chatSessionId) REFERENCES chat_sessions(id) ON DELETE CASCADE
    )
  `);

  await db.exec(`
    CREATE TABLE IF NOT EXISTS messages (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      chatSessionId INTEGER,
      sender TEXT,
      message TEXT,
      timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (chatSessionId) REFERENCES chat_sessions(id) ON DELETE CASCADE
    )
  `);

  console.log("Database initialized successfully");

  return db;
}
