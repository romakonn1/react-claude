# Git Operations

## Commit Rules

- **Never commit directly to `main`** — always work on a feature branch
- Branch naming: `feat/<short-description>`, `fix/<short-description>`, `chore/<short-description>`
- Commit messages: imperative mood, present tense (`Add counter component`, not `Added`)
- One logical change per commit — do not bundle unrelated changes
- Never skip hooks (`--no-verify`)
- Never force-push to `main` or shared branches

## Branch Workflow

```bash
git checkout -b feat/my-feature
# ... implement, test, lint ...
git add src/my-feature/
git commit -m "Add my feature component and hook"
```

## Pre-Commit Checklist

Before every commit, verify:
1. `npm run build` completes without errors
2. `npm test -- --watchAll=false` passes
3. `npx prettier --check .` passes (or run `npx prettier --write .` to fix)
4. ESLint clean (CRA reports ESLint errors during `npm run build`)

## PR Description Format

- **Title**: short imperative sentence (`Add user profile page`, not `I added...`)
- **Body**: what changed and why; affected components/hooks; how to test locally
- **No AI mentions**, no stats, no auto-generated checklists
- Link to relevant issue if applicable

## What NOT to Commit

- `node_modules/`, `build/`, `coverage/`
- `.env` / any file with secrets or API keys
- `REACT_APP_*` env vars containing secrets (they are bundled into the public JS output)
- Editor-specific files already in `.gitignore`
