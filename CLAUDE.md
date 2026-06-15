# Core Principles

* Simplicity First: Make every change as simple as possible. Impact minimal code.
* No Laziness: Find root causes. No temporary fixes. Senior developer standards.
* Minimal Impact: Changes should only touch what's necessary. Avoid introducing bugs.

# Task Management

1. Plan First: Write plan to `./docs/todo.md` with checkable items
2. Verify Plan: Check in before starting implementation
3. Track Progress: Mark items complete as you go
4. Explain Changes: High-level summary at each step
5. Document Results: Add review section to `./docs/todo.md`
6. Capture Lessons: Update `./docs/lessons.md` after corrections

# Agent Dispatch (MANDATORY)

* ALWAYS follow the agent pipeline defined in `.claude/rules/workflow.md`
* ALWAYS run independent pipeline steps in parallel (e.g., Security Scanner + QA + Tester can run simultaneously after Developer completes)
* ALWAYS autonomously determine which agents from `.claude/agents/` should execute each part of the user's task — do NOT ask the user which agent to use
* Available agents: `ba`, `developer`, `tester`, `qa`, `reviewer`, `debugger`, `security-scanner`, `ddd-architect`, `docs-writer`
* For every non-trivial task: analyze → select agents → dispatch in parallel where possible → collect results → verify

# Rules (auto-loaded from `.claude/rules/`)

* `code-style.md` — TypeScript strict, React 19 function components + hooks conventions, Prettier + ESLint
* `architecture.md` — Feature-folder structure, function components, custom hooks & Context, React Router
* `testing.md` — Jest + RTL + MSW, user-event, async patterns, coverage policy
* `git-operations.md` — Commit/push rules, PR description format
* `workflow.md` — Agent pipeline: BA → Developer → Tester → Security → QA → DocsWriter

# Build/Configuration Instructions

## System Requirements

* Node.js LTS (20+)
* npm (comes with Node; use the version bundled with Node LTS)

## Key Commands

```bash
npm install                        # install dependencies
npm start                          # dev server at http://localhost:3000
npm run build                      # production build (outputs to build/)
npm test                           # run Jest + RTL tests (interactive watch)
npm test -- --watchAll=false       # run tests once (CI)
npm test -- --watchAll=false --coverage  # with coverage report
npx prettier --write .             # format all files
```

## ESLint

CRA ships ESLint via the `react-app` config (includes `eslint-plugin-react-hooks`).
ESLint errors surface during `npm run build` and `npm test`.

To run ESLint standalone, add to `package.json` scripts:
```json
"lint": "eslint src --ext .ts,.tsx"
```

Then install standalone ESLint + React plugins if you need CLI linting outside CRA:
```bash
npm install -D eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin eslint-plugin-react eslint-plugin-react-hooks
```
