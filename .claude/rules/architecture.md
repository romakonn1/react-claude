# Architecture — React 19

## Application Bootstrap

- Entry: `src/index.tsx` → `ReactDOM.createRoot(document.getElementById('root')!).render(<App />)`
- Root component: `src/App.tsx` — sets up `RouterProvider` with the app router
- Routes: `src/routes.tsx` — exports the `createBrowserRouter(...)` config
- No module system — the app is component/hook based

## Feature Folder Structure

Organise by **feature/domain**, not by type:

```
src/
  App.tsx              # root component (RouterProvider)
  index.tsx            # entry point (createRoot)
  routes.tsx           # createBrowserRouter config (lazy feature routes)
  shared/
    components/        # truly reusable UI (Button, Modal, etc.)
    hooks/             # cross-feature custom hooks (useAuth, useMediaQuery)
    api/               # shared fetch utilities / base fetcher
    types/             # shared TypeScript interfaces/types
  <feature>/           # e.g. users/, products/, dashboard/
    components/        # feature-specific smart + presentational components
    hooks/             # feature data hooks (useFetchUsers, useUserForm)
    api/               # feature-specific fetch functions
    types/             # feature-specific interfaces
```

> Avoid `components/`, `hooks/`, `api/` flat top-level directories — they grow unmanageably.

## Smart vs Presentational Components

Custom hooks own data/state (the "smart" layer); components that use hooks are containers; presentational components receive everything via props.

| Container (Smart) | Presentational |
|---|---|
| Uses custom hooks for data | Receives data via typed props |
| Manages loading/error state | No hook calls for data fetching |
| Handles routing | Emits callbacks via props |
| Co-located with its hook | Pure: same props → same output |

## Data Flow

```
Routes → Container Component → Custom Hook → fetch() / API module
              ↓
        Presentational Components (props/callbacks)
```

- API modules hold raw `fetch` calls and return typed `Promise` results
- Custom hooks wrap API calls, manage loading/error state, and expose clean data
- Presentational components are pure: same props → same output

## State Management

| Scope | Approach |
|---|---|
| Component-local UI state | `useState()` inside component |
| Derived/computed values | `useMemo()` |
| Async state (loading/data/error) | `useState` in custom hook |
| Feature shared state | `useContext` + provider at feature level |
| App-wide shared state | `useContext` + provider in `App.tsx`; add Zustand/Redux only when context graph becomes complex |

> Default to `useState` and `useContext`. Introduce Zustand or Redux only when the state graph becomes hard to reason about without it.

## Routing

- Use `createBrowserRouter` + `RouterProvider` (React Router v6+)
- Lazy-load every feature: `React.lazy(() => import('./features/users/components/UserPage'))` wrapped in `<Suspense>`
- Or use React Router's route `lazy` property for co-located loaders and component
- Protected routes: wrapper component that reads auth state and redirects via `<Navigate>`, or route `loader` that calls `redirect('/login')`
- Data loading: route `loader` functions for data that must exist before the component renders

## What Lives Where

| Logic type | Location |
|---|---|
| HTTP fetch calls | `src/<feature>/api/*.ts` |
| Async loading/error state wrapping fetch | `src/<feature>/hooks/useX.ts` |
| Shared app-wide state | Context provider in `App.tsx` or `src/shared/hooks/` |
| Route protection / auth | Protected-route component or route `loader` |
| Shared fetch utilities | `src/shared/api/` |
| Reusable UI | `src/shared/components/` |
| Feature UI | `src/<feature>/components/` |
| TypeScript interfaces/types | `src/<feature>/types/` or `src/shared/types/` |
| CSS styling | `*.module.css` co-located with component |
