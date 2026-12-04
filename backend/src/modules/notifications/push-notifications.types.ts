export interface FirebaseMulticastResponse {
  successCount: number;
  failureCount: number;
  responses: Array<{
    success: boolean;
    error?: { code: string };
  }>;
}

export interface FirebaseMessagingClient {
  sendEachForMulticast(message: {
    tokens: string[];
    notification: { title: string; body: string };
    data: Record<string, string>;
  }): Promise<FirebaseMulticastResponse>;
}

export const FIREBASE_MESSAGING = Symbol('FIREBASE_MESSAGING');
