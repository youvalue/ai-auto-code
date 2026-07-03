
---

### 文件 3：`contracts/schemas.ts` (Zod 接口契约 - 只读)

```typescript
import { z } from 'zod';

// ============================================================
// 核心数据契约 (Contract-First)
// 人类维护此文件，AI Agent 只读不可修改
// ============================================================

// --- Memory (长期记忆) ---
export const MemorySchema = z.object({
  id: z.string().uuid(),
  sessionId: z.string().uuid(),
  content: z.string().min(1).max(10000),
  embedding: z.array(z.number()).optional(),
  metadata: z.record(z.unknown()).default({}),
  createdAt: z.date().default(() => new Date()),
  updatedAt: z.date().default(() => new Date()),
});

// --- Agent Message (对话消息) ---
export const AgentMessageSchema = z.object({
  id: z.string().uuid(),
  role: z.enum(['user', 'assistant', 'system', 'agent']),
  content: z.string().min(1),
  agentId: z.string().uuid().optional(),
  workflowId: z.string().uuid().optional(),
  timestamp: z.date().default(() => new Date()),
});

// --- Workflow Definition (工作流定义) ---
export const WorkflowDefinitionSchema = z.object({
  id: z.string().uuid(),
  name: z.string().min(1).max(100),
  description: z.string().optional(),
  graphConfig: z.record(z.unknown()), // LangGraph 状态图配置
  createdAt: z.date().default(() => new Date()),
});

// --- Type Inference ---
export type Memory = z.infer<typeof MemorySchema>;
export type AgentMessage = z.infer<typeof AgentMessageSchema>;
export type WorkflowDefinition = z.infer<typeof WorkflowDefinitionSchema>;

// --- Validation Helpers (供 AI 调用) ---
export function validateMemory(data: unknown): Memory {
  return MemorySchema.parse(data);
}

export function validateAgentMessage(data: unknown): AgentMessage {
  return AgentMessageSchema.parse(data);
}