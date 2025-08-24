import cors from "cors";
import dotenv from "dotenv";
import express from "express";
import { createServer } from "http";
import { Server } from "socket.io";
import {
  createChatSession,
  deleteChatSession,
  getChatSessionById,
  getChatSessionsByOwner,
  getChatSessionsOfUser,
  joinChatSession,
  leaveChatSession,
} from "./chat-service";
import { initDB } from "./db";

dotenv.config();

const app = express();
const expressServer = createServer(app);
const io = new Server(expressServer, {
  cors: { origin: "*" }, // Allow Flutter app
});

app.use(
  cors({
    credentials: true,
    origin: "*",
  })
);
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get("/", (req, res) => {
  res.send("Welcome to the Chat Server!");
});

const PORT = process.env.PORT || 3000;

(async () => {
  try {
    const db = await initDB();

    io.on("connection", (socket) => {
      console.log(`New client connected: ${socket.id}`);

      // socket.emit("error", "Test Error");

      socket.on("newChatSession", async (title: string) => {
        try {
          const sessionId = await createChatSession(db, socket.id, title);
          if (!sessionId) {
            throw new Error("Failed to create chat session");
          }
          await joinChatSession(db, sessionId, socket.id);
          const session = await getChatSessionById(db, sessionId);
          socket.emit("newChatSessionResult", session);
        } catch (error) {
          const message =
            error instanceof Error ? error.message : "Unknown error";
          socket.emit("newChatSessionError", message);
        }
      });

      socket.on("getChatSessions", async () => {
        try {
          const chatSessions = await getChatSessionsOfUser(db, socket.id);
          await new Promise((resolve) =>
            setTimeout(() => {
              socket.emit("getChatSessionsResult", chatSessions);
            }, 3000)
          ); // Simulate delay
        } catch (error) {
          const message =
            error instanceof Error ? error.message : "Unknown error";
          socket.emit("getChatSessionsError", message);
        }
      });

      socket.on("joinChatSession", async (chatSessionId) => {
        try {
          const session = await getChatSessionById(db, chatSessionId);
          if (!session) {
            throw new Error("Chat session not found");
          }
          await joinChatSession(db, chatSessionId, socket.id);
          socket.join(chatSessionId);
          socket.emit("joinChatSessionResult", session);
          socket.broadcast.to(chatSessionId).emit("userJoined", socket.id);
        } catch (error) {
          const message =
            error instanceof Error ? error.message : "Unknown error";
          socket.emit("joinChatSessionError", message);
        }
      });

      socket.on("leaveChatSession", async (chatSessionId) => {
        try {
          const session = await getChatSessionById(db, chatSessionId);
          if (!session) {
            throw new Error("Chat session not found");
          }
          await leaveChatSession(db, chatSessionId, socket.id);
          socket.leave(chatSessionId);
          socket.broadcast.to(chatSessionId).emit("userLeft", socket.id);
          socket.emit("leaveChatSessionResult", session);
        } catch (error) {
          const message =
            error instanceof Error ? error.message : "Unknown error";
          socket.emit("leaveChatSessionError", message);
        }
      });

      socket.on("disconnect", async () => {
        const createdChatSessions = await getChatSessionsByOwner(db, socket.id);
        for (const session of createdChatSessions) {
          await deleteChatSession(db, session.id);
          socket.broadcast
            .to(session.id.toString())
            .emit("chatSessionDeleted", session.id);
        }

        const chatSessions = await getChatSessionsOfUser(db, socket.id);
        for (const session of chatSessions) {
          await leaveChatSession(db, session.id, socket.id);
          socket.broadcast
            .to(session.id.toString())
            .emit("userLeft", socket.id);
        }
      });
    });

    expressServer.listen(Number(PORT), "0.0.0.0", () => {
      console.log(`Server is running on port ${PORT}`);
    });
  } catch (error) {
    console.error("Error initializing database:", error);
  }
})();
