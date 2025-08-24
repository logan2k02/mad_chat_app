export interface ChatSession {
  id: number;
  createdBy: string;
  createdAt: string;
  updatedAt: string;
  membersCount: number;
  title: string;
}

export interface ChatMessage {
  id: number;
  chatSessionId: number;
  sender: string;
  message: string;
  timestamp: string;
}
