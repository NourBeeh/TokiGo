/** Metadata every application agent exposes for discovery and operations. */
export interface TokiAgent {
  readonly agentId: string;
  readonly responsibility: string;
}

export interface RegisteredAgent {
  id: string;
  responsibility: string;
}
