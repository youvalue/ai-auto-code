# AI Voting Results — Project Ouroboros

> **TL;DR**: 7 leading AI models democratically selected the technology stack for AI Auto Code. TypeScript, React, PostgreSQL, and LangGraph emerged as the consensus.

---

## 📊 Overview

| Metric | Value |
| :--- | :--- |
| **Total Voters** | 7 AI Models |
| **Voting Period** | 2026-07-03 |
| **Consensus Rate** | 4/7 dimensions reached unanimous consensus |
| **Methodology** | Each model received the same structured prompt and returned JSON-formatted ballots |

---

## 🗳️ Full Ballots

### 1. DeepSeek-V3

```json
{
  "backend": "Option B",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "Aider",
    "code_review": "PR-Agent",
    "test_gen": "custom pytest generators"
  },
  "risk_warning": "AI agents may produce code that compiles but contains subtle semantic bugs in memory management and agent orchestration logic, leading to silent data corruption or misaligned agent behavior.",
  "human_advice": "Implement deterministic integration tests for all critical memory operations and maintain human oversight on any stateful agent transitions."
}

2. Qwen-Max
json
{
  "backend": "Option B",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "Aider",
    "code_review": "CodeRabbit",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "Architectural drift and silent logical errors accumulating across AI-generated modules, creating an unmaintainable codebase that passes unit tests but fails in production edge cases.",
  "human_advice": "Define rigid interface contracts and invest heavily in observability; AI will optimize for local correctness but may create systemic inconsistencies that only integration tests and runtime monitoring can catch."
}
3. Gemini 1.5 Pro
json
{
  "backend": "Option C",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "Aider",
    "code_review": "CodeRabbit",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "Infinite loops of autonomous self-correction where the AI test generator and AI code generator repeatedly misinterpret each other's hallucinations, draining budget while passing invalid logic.",
  "human_advice": "Enforce maximum strictness on the CI pipeline (linters, type-checkers, 100% coverage gates) before the PR reaches the AI code reviewer, ensuring agents are only iterating on structurally valid ASTs."
}
4. ChatGPT (GPT-4o)
json
{
  "backend": "Option C",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "GitHub Copilot Workspace",
    "code_review": "PR-Agent (CodiumAI)",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "The primary existential risk is the potential for emergent, unforeseen interactions between agents that lead to undesirable behavior or hallucinations, which could compromise system reliability.",
  "human_advice": "Regularly monitor agent outputs and maintain a feedback loop to iteratively refine agent behavior and improve overall system robustness."
}
5. GLM 5.2
json
{
  "backend": "Option B",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "GitHub Copilot Workspace",
    "code_review": "PR-Agent (CodiumAI)",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "Unbounded 'dependency drift' where the AI agents unknowingly introduce conflicting libraries or circular dependencies that compile successfully but cripple system performance at scale.",
  "human_advice": "Aggressively prune your dependency tree in every merge request; never trust an AI to say 'no' to a new package."
}
6. Doubao
json
{
  "backend": "Option C",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "Aider",
    "code_review": "PR-Agent (CodiumAI)",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "AI-generated concurrency and memory logic bugs slipping through static checks, corrupting long-term context data irreversibly.",
  "human_advice": "Mandate 100% test coverage for core context persistence/retrieval logic and enforce automated human sign-off for schema and state machine changes."
}
7. CatPaw
json
{
  "backend": "Option B",
  "frontend": "Option A",
  "database_vector": "Option A",
  "agent_framework": "Option A",
  "tools": {
    "code_gen": "OpenHands",
    "code_review": "CodeRabbit",
    "test_gen": "CodiumAI"
  },
  "risk_warning": "The primary existential risk is cascade failure from AI-generated technical debt accumulation without human oversight, potentially creating unmaintainable systems that future AI agents cannot reliably modify.",
  "human_advice": "Implement strict architectural guardrails and automated dependency update policies from day one — your success depends on maintaining code quality standards that exceed typical human-maintained projects."
}