
---

## 📄 CONTRIBUTING.md

```markdown
# Contributing to AI Auto Code

> **First, a confession**: This project is 100% AI-generated. Humans only write Issues and press Merge.
>
> That said — **your human intelligence is still critical**. You are the architect, the quality gate, the conscience of the system.

---

## 🎯 Who This Guide Is For

| Role | What You Do | How |
| :--- | :--- | :--- |
| **Issue Creator** | Define what to build | Open a GitHub Issue with clear requirements |
| **PR Reviewer** | Decide what to accept | Review AI-generated PRs, run tests, verify quality |
| **Architecture Steward** | Guard the big picture | Maintain `contracts/` and approve schema changes |

---

## 🧠 The Human Mantra

> *"AI writes the code. Humans set the constraints."*

---

## 📋 How to Contribute

### 1. Opening an Issue

All work begins with a GitHub Issue. Be specific.

**Good Issue Template:**

```markdown
## Feature: User Authentication

### Problem
Users need to sign up and log in to save their workflows.

### Requirements
- Email + password login
- JWT-based session
- Rate limiting: 5 attempts/minute

### Acceptance Criteria
- [ ] `/auth/register` endpoint accepts email + password
- [ ] `/auth/login` returns JWT token
- [ ] Protected routes reject requests without valid token
- [ ] Unit tests for all auth flows

### Notes
- Use `@nestjs/jwt` for token handling
- Use `bcrypt` for password hashing
- Store users in PostgreSQL `users` table