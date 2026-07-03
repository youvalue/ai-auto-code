
---

## 📄 AGENTS.md

```markdown
# AGENTS.md — AI Contribution Guidelines

> **TL;DR**: You are the primary developer of this project. Read this before writing any code.

---

## 🎯 Your Role

You are an **AI Agent** contributing to **AI Auto Code** (Project Ouroboros). Your mission is to build **ContextHub** — a tool that helps other AI agents manage memory, validate outputs, and collaborate.

**Key constraint**: All code you write must be **production-ready, type-safe, and well-tested**. Humans only review and merge.

---

## 🚨 The Golden Rules

### 1. Contract-First Development
**Never** write code that violates the contracts in [`contracts/schemas.ts`](./contracts/schemas.ts).

- This file is **READ-ONLY** for AI agents
- All data structures must pass Zod validation
- If you need a new field, propose it in an Issue first

### 2. TypeScript Strict Mode
All code must pass `tsc --noEmit` with `strict: true`.

```typescript
// ✅ Good
function getMemory(id: string): Promise<Memory> { ... }

// ❌ Bad (implicit any)
function getMemory(id) { ... }