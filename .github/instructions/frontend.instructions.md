---
applyTo: "apps/web/**/*.{ts,tsx},apps/admin/**/*.{ts,tsx},packages/ui-components/**/*.{ts,tsx},packages/shared-utils/**/*.ts,packages/shared-types/**/*.ts"
---

# Frontend TypeScript/React — Coding Standards

## TypeScript Rules
- Strict mode always: `"strict": true` in tsconfig — no exceptions
- Zero `any` — if unavoidable, annotate with `// reason: <explanation>`
- Use `unknown` over `any` for externally sourced data
- Prefer `type` over `interface` for unions/intersections; use `interface` for extendable object shapes
- Exhaustive type narrowing — use discriminated unions with `never` checks

```typescript
// Always use discriminated unions for state
type ApiState<T> =
  | { status: 'idle' }
  | { status: 'loading' }
  | { status: 'success'; data: T }
  | { status: 'error'; error: Error };
```

## Next.js 14 App Router Conventions

### Folder Structure (Feature-based)
```
app/
├── (public)/               # Unauthenticated routes
│   ├── login/
│   └── signup/
├── (dashboard)/            # Authenticated layout group
│   ├── layout.tsx          # Auth guard + shell
│   ├── dashboard/
│   └── settings/
└── api/                    # Route handlers
    └── v1/

features/                   # Feature modules (co-located)
├── users/
│   ├── components/
│   ├── hooks/
│   ├── actions/            # Server actions
│   ├── queries/            # React Query hooks
│   ├── types.ts
│   └── index.ts            # Barrel export
└── billing/
```

### Server vs Client Components
- Default to Server Components — add `'use client'` only when needed
- `'use client'` required for: event handlers, browser APIs, useState/useEffect, React Query
- Never fetch data in Client Components directly — use Server Components + React Query for client state
- Use Server Actions for mutations (forms, state changes)

```typescript
// Server Component (default — no directive needed)
export default async function UserList({ tenantId }: { tenantId: string }) {
  const users = await getUsersFromDb(tenantId); // Direct DB/service call
  return <UserTable users={users} />;
}

// Client Component (only when interactive)
'use client';
export function UserSearch() {
  const [query, setQuery] = useState('');
  // ...
}
```

## Component Standards
- Max 40 lines for TSX component function body — extract sub-components if longer
- One component per file — filename matches component name (PascalCase)
- Co-locate test: `UserCard.tsx` → `UserCard.test.tsx`
- Use `shadcn/ui` base components — never raw HTML for UI primitives
- Tailwind only for styling — no inline styles, no CSS modules unless animating

## State Management
- Server state: React Query (`@tanstack/react-query`) — never useEffect for data fetching
- Global client state: Zustand — small focused slices, not one giant store
- Form state: React Hook Form + Zod validation
- URL state: `nuqs` for search params ↔ state sync

```typescript
// React Query — always include tenantId in query key
const { data: users } = useQuery({
  queryKey: ['users', tenantId, filters],
  queryFn: () => fetchUsers({ tenantId, ...filters }),
  staleTime: 30_000,
});
```

## Data Fetching & Error Handling
- Use Zod schemas to validate ALL external API responses — never trust raw JSON
- Handle loading, error, and empty states explicitly — never ignore them
- Use React Error Boundaries for graceful degradation
- Wrap Server Actions in `try/catch`, return typed result objects (not throw)

```typescript
// Server Action — typed result pattern
export async function createUser(
  data: CreateUserInput
): Promise<{ success: true; user: User } | { success: false; error: string }> {
  try {
    const validated = CreateUserSchema.parse(data);
    const user = await userService.create(validated);
    return { success: true, user };
  } catch (error) {
    return { success: false, error: 'Failed to create user' };
  }
}
```

## Security in Frontend
- Never store auth tokens in localStorage — use httpOnly cookies (handled by auth-service)
- Never expose API secrets or service credentials in client bundles
- Sanitize user-generated content rendered as HTML (use DOMPurify)
- All forms must have CSRF protection via Next.js built-in mechanisms
- Route guards: always check auth + tenant context server-side in layouts

## Performance
- Dynamic imports for large dependencies: `const Chart = dynamic(() => import('...'), { ssr: false })`
- Images: always use `next/image` — never raw `<img>` tags
- Fonts: use `next/font` — no external font CDN calls
- Bundle analysis: run `next build && next analyze` before major releases

## Naming Conventions
- Components: `PascalCase.tsx`
- Hooks: `useFeatureName.ts`
- Utilities: `camelCase.ts`
- Constants: `SCREAMING_SNAKE_CASE`
- Server Actions: `actionName.ts` in `features/*/actions/`
- Types: `PascalCase` — export from `features/*/types.ts`

## Accessibility (a11y)
- All interactive elements must be keyboard navigable
- Use semantic HTML (`<button>` not `<div onClick>`)
- ARIA labels on icon-only buttons
- Color contrast minimum: AA (4.5:1)
- Test with `axe-core` in Playwright E2E tests
