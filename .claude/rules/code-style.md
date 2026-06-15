# Code Style — React 19

## TypeScript

- `strict: true` is enforced — no implicit `any`, no implicit returns, no fallthrough
- Prefer `readonly` for props/state that don't mutate
- Use union types and `const` enums over open strings; avoid untyped `object` / `any`
- `import type { Foo } from './foo'` for type-only imports — erased at build, avoids circular issues
- Avoid `any`; use `unknown` + narrowing for truly unknown shapes

## React Conventions

### Components

- Function components only — no class components
- File naming: `PascalCase.tsx` (e.g. `UserCard.tsx`)
- One component per file (exceptions: tiny co-located helpers)
- Export named or default — be consistent within a feature

### Hooks

- Follow Rules of Hooks: call only at top level; never inside loops, conditions, or nested functions
- Enforce with `eslint-plugin-react-hooks` (ships in CRA's `react-app` ESLint config)
- Name custom hooks `useX` (e.g. `useUsers`, `useAuth`)

### CSS

- CSS Modules for component-scoped styles: `import styles from './Button.module.css'`
- Global styles in `src/index.css`
- No inline `style={{}}` for layout — use CSS classes

## State

- `useState<T>()` for local mutable state; always provide type when initial value can't be inferred
- `useReducer` + discriminated-union actions for complex state transitions:
  ```ts
  type Action = { type: 'set'; payload: User[] } | { type: 'clear' };
  ```
- `useContext` to share state without prop-drilling; create typed context:
  ```ts
  const AuthContext = createContext<AuthState | null>(null);
  ```
- `useMemo` for expensive derived values — not as a default optimization
- **"You Might Not Need an Effect"**: derive values during render instead of syncing with effects; use Effects only to sync with external systems (subscriptions, browser APIs, 3rd-party widgets, fetch with cleanup)

## Data Fetching

```ts
function useUsers() {
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<Error | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    fetch('/api/users', { signal: controller.signal })
      .then(r => r.json())
      .then(setUsers)
      .catch(e => { if (e.name !== 'AbortError') setError(e); })
      .finally(() => setLoading(false));
    return () => controller.abort();
  }, []);

  return { users, loading, error };
}
```

- Always cancel with `AbortController` on cleanup
- Return typed `{ data, loading, error }` shape

## Forms

- Controlled inputs: `value` + `onChange` tied to `useState`
- For complex forms, React Hook Form is the recommended library
- Validate on submit or on blur — avoid validating on every keystroke

## Formatting

- **Prettier** controls all formatting — do not fight it
- Config (`.prettierrc`): `printWidth: 100`, `singleQuote: true`, `trailingComma: 'es5'`
- Run `npx prettier --write .` before committing
- **No manual formatting tweaks** — if Prettier disagrees, Prettier wins

## Linting

- ESLint via CRA's built-in `react-app` config (includes `react-hooks` rules)
- `eslint-plugin-react-hooks` rules: `rules-of-hooks` (error), `exhaustive-deps` (warn)
- Fix all errors; treat `exhaustive-deps` warnings seriously

## Naming

| Item | Convention |
|---|---|
| Component files | `PascalCase.tsx` (`UserCard.tsx`) |
| Hook files | `camelCase.ts` (`useUsers.ts`) |
| API module files | `camelCase.ts` (`usersApi.ts`) |
| Type/interface files | `camelCase.ts` or `PascalCase.ts` |
| CSS Module files | `PascalCase.module.css` |
| Test files | `PascalCase.test.tsx` co-located |
| Context files | `PascalCase.context.tsx` |
