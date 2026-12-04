import { Injectable } from '@nestjs/common';
import { RegisteredAgent, TokiAgent } from './agent-contract';

/** Shared registry; agents keep their domain logic in their own modules. */
@Injectable()
export class AgentRegistry {
  private readonly agents = new Map<string, TokiAgent>();

  register(agent: TokiAgent): void {
    const existing = this.agents.get(agent.agentId);
    if (existing && existing !== agent) {
      throw new Error(`Agent id already registered: ${agent.agentId}`);
    }
    this.agents.set(agent.agentId, agent);
  }

  list(): RegisteredAgent[] {
    return [...this.agents.values()]
      .map(({ agentId, responsibility }) => ({
        id: agentId,
        responsibility,
      }))
      .sort((a, b) => a.id.localeCompare(b.id));
  }

  get<T extends TokiAgent>(id: string): T | undefined {
    return this.agents.get(id) as T | undefined;
  }
}
