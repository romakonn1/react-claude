# Testing — React 19 + Jest + RTL

## Test Runner

- **Jest** via `react-scripts test` (CRA built-in)
- Run: `npm test` (interactive watch) or `npm test -- --watchAll=false` (CI)
- Coverage: `npm test -- --watchAll=false --coverage`
- Test files: `*.test.tsx` co-located alongside source files (not a separate `tests/` folder)
- Global APIs (`describe`, `it`/`test`, `expect`, `jest`) available without imports

## Libraries

- `@testing-library/react` — `render`, `screen`
- `@testing-library/user-event` — realistic user interaction simulation
- `@testing-library/jest-dom` — custom matchers (`toBeInTheDocument`, `toHaveValue`, etc.)
- `msw` (Mock Service Worker) — network-level HTTP mocking

## Structure (AAA)

```tsx
describe('UserCard', () => {
  it('displays the user name', () => {
    // Arrange
    render(<UserCard user={{ id: 1, name: 'Alice' }} />);
    // Act + Assert
    expect(screen.getByRole('heading', { name: 'Alice' })).toBeInTheDocument();
  });
});
```

## Component Testing

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { UserForm } from './UserForm';

describe('UserForm', () => {
  it('calls onSubmit with typed name', async () => {
    const user = userEvent.setup();
    const onSubmit = jest.fn();
    render(<UserForm onSubmit={onSubmit} />);

    await user.type(screen.getByLabelText(/name/i), 'Alice');
    await user.click(screen.getByRole('button', { name: /submit/i }));

    expect(onSubmit).toHaveBeenCalledWith({ name: 'Alice' });
  });
});
```

**Query priority** (use highest available):
1. `getByRole` — preferred (accessible semantics)
2. `getByLabelText`, `getByPlaceholderText`, `getByText`, `getByDisplayValue`
3. `getByAltText`, `getByTitle`
4. `getByTestId` — last resort (add `data-testid` sparingly)

**user-event**:
- Call `userEvent.setup()` per test (not in `beforeEach`)
- `await` every interaction: `await user.click(...)`, `await user.type(...)`

## Async Testing

```tsx
// Element that appears after async work
const heading = await screen.findByRole('heading', { name: 'Alice' });

// Multiple async assertions
await waitFor(() => {
  expect(screen.getByText('Loaded')).toBeInTheDocument();
});
```

- `findBy*` = async version of `getBy*`; retries until element appears or timeout
- `waitFor` wraps assertions that depend on async updates

## Custom Hook Testing

```tsx
import { renderHook, act } from '@testing-library/react';
import { useCounter } from './useCounter';

it('increments count', () => {
  const { result } = renderHook(() => useCounter());
  act(() => result.current.increment());
  expect(result.current.count).toBe(1);
});
```

## HTTP Mocking with MSW

```tsx
// src/mocks/handlers.ts
import { http, HttpResponse } from 'msw';
export const handlers = [
  http.get('/api/users', () => HttpResponse.json([{ id: 1, name: 'Alice' }])),
];

// src/mocks/server.ts
import { setupServer } from 'msw/node';
import { handlers } from './handlers';
export const server = setupServer(...handlers);

// In your test file
import { server } from '../mocks/server';
beforeAll(() => server.listen());
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
```

- MSW intercepts at the **network level** — the same handlers work in dev, tests, and Storybook
- `server.resetHandlers()` in `afterEach` prevents handler leakage between tests
- Assert on **UI behavior** (what the user sees), not on which requests were made

## What to Test / Skip

| Test | Skip |
|---|---|
| Custom hook logic (data, loading, error states) | React framework internals |
| Component rendering with meaningful props | Trivial pass-through components |
| User interactions (clicks, form input) | CSS/styling |
| Async state updates (loading → data) | Auto-generated boilerplate |
| Error/empty states | Implementation details (internal state shape) |
| Route protection logic | |
| Context provider + consumer | |

## TDD Workflow

1. **RED** — write a failing `it(...)` describing the expected behavior
2. **GREEN** — write the minimal code to make it pass
3. **REFACTOR** — clean up while keeping green
