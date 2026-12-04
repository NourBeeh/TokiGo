import { Global, Module } from '@nestjs/common';
import { AgentRegistry } from './agent-registry.service';

/** Global registry makes new domain agents discoverable without coupling modules. */
@Global()
@Module({
  providers: [AgentRegistry],
  exports: [AgentRegistry],
})
export class AgentsModule {}
