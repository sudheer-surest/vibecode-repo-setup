---
applyTo: "apps/web/**/*.test.{ts,tsx},apps/web/**/*.spec.{ts,tsx},apps/admin/**/*.test.{ts,tsx},packages/**/*.test.{ts,tsx}"
---

# Frontend & E2E Testing Standards

## Frontend Unit/Component Tests

### Tooling
- **Vitest** for unit/component tests (not Jest — faster, native ESM)
- **React Testing Library (RTL)** for component tests — never test implementation details
- **@testing-library/user-event** for interactions (never `fireEvent`)
- **MSW (Mock Service Worker)** for API mocking — intercepts at network level
- **axe-core** via `@axe-core/react` for accessibility assertions

### Test Structure
```typescript
// Component test pattern
describe('UserCard', () => {
  it('renders user name and email', () => {
    render(<UserCard user={mockUser} />);

    expect(screen.getByRole('heading', { name: mockUser.name })).toBeInTheDocument();
    expect(screen.getByText(mockUser.email)).toBeInTheDocument();
  });

  it('calls onEdit when edit button clicked', async () => {
    const onEdit = vi.fn();
    const user = userEvent.setup();

    render(<UserCard user={mockUser} onEdit={onEdit} />);
    await user.click(screen.getByRole('button', { name: /edit/i }));

    expect(onEdit).toHaveBeenCalledWith(mockUser.id);
  });

  it('has no accessibility violations', async () => {
    const { container } = render(<UserCard user={mockUser} />);
    const results = await axe(container);
    expect(results).toHaveNoViolations();
  });
});
```

### RTL Queries — Priority Order (use highest priority first)
1. `getByRole` — most accessible, preferred
2. `getByLabelText` — form elements
3. `getByPlaceholderText` — inputs without label
4. `getByText` — non-interactive text
5. `getByTestId` — last resort only (`data-testid`)

### MSW Setup for API Mocking
```typescript
// src/mocks/handlers.ts
export const handlers = [
  http.get('/api/v1/users', ({ request }) => {
    const url = new URL(request.url);
    const tenantId = url.searchParams.get('tenantId');
    return HttpResponse.json({ users: mockUsers.filter(u => u.tenantId === tenantId) });
  }),

  http.post('/api/v1/users', async ({ request }) => {
    const body = await request.json();
    return HttpResponse.json({ id: 'new-id', ...body }, { status: 201 });
  }),
];
```

### React Query Testing
```typescript
// Always wrap with QueryClientProvider in tests
function renderWithQuery(ui: ReactElement) {
  const queryClient = new QueryClient({
    defaultOptions: { queries: { retry: false } }, // Don't retry in tests
  });
  return render(<QueryClientProvider client={queryClient}>{ui}</QueryClientProvider>);
}
```

---

## E2E Testing — Playwright (Web)

### Tooling
- **Playwright** for all web E2E
- TypeScript + Playwright Test runner
- Page Object Model (POM) — never raw selectors in test files
- Test against running app (staging URL or local dev server)

### Page Object Model
```typescript
// e2e/pages/LoginPage.ts
export class LoginPage {
  constructor(private readonly page: Page) {}

  async navigate() {
    await this.page.goto('/login');
  }

  async login(email: string, password: string) {
    await this.page.getByLabel('Email').fill(email);
    await this.page.getByLabel('Password').fill(password);
    await this.page.getByRole('button', { name: 'Sign in' }).click();
  }

  async expectErrorMessage(message: string) {
    await expect(this.page.getByRole('alert')).toContainText(message);
  }
}

// e2e/tests/auth.spec.ts
test('successful login redirects to dashboard', async ({ page }) => {
  const loginPage = new LoginPage(page);
  await loginPage.navigate();
  await loginPage.login('user@example.com', 'ValidPass123!');
  await expect(page).toHaveURL('/dashboard');
});
```

### Playwright Configuration
```typescript
// playwright.config.ts
export default defineConfig({
  testDir: './e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  reporter: [['html'], ['github']], // GitHub Actions annotations
  use: {
    baseURL: process.env.E2E_BASE_URL || 'http://localhost:3000',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'Mobile Safari', use: { ...devices['iPhone 14'] } },
  ],
});
```

### Critical Flows — Must Have E2E Coverage
- User registration → email verification → first login
- Login → MFA verify → dashboard
- Core product happy path (feature-specific)
- Subscription upgrade flow
- Settings: change email, reset password
- Tenant admin: invite user, revoke access

### Accessibility in E2E
```typescript
// Run axe on every critical page
test('login page passes accessibility', async ({ page }) => {
  await page.goto('/login');
  const results = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa'])
    .analyze();
  expect(results.violations).toHaveLength(0);
});
```

---

## E2E Testing — Detox (Mobile)

### Coverage Requirements
All flows listed below MUST have Detox tests before shipping:
- App launch → onboarding → signup → home
- Login → main tab navigation
- Core feature interaction
- Offline banner → reconnect → data sync
- Push notification tap → correct screen deeplink

### Detox Test Standards
```typescript
// e2e/flows/auth.e2e.ts
describe('Authentication', () => {
  beforeAll(async () => {
    await device.launchApp({ newInstance: true });
  });

  beforeEach(async () => {
    await device.reloadReactNative();
  });

  it('should complete signup flow', async () => {
    await element(by.id('get-started-button')).tap();
    await element(by.id('email-input')).typeText('new@example.com');
    await element(by.id('password-input')).typeText('SecurePass123!');
    await element(by.id('signup-button')).tap();
    await waitFor(element(by.id('verification-screen')))
      .toBeVisible()
      .withTimeout(5000);
  });
});
```

### testID Convention
- All interactive and observable elements: `testID="kebab-case-descriptive-id"`
- Screen containers: `testID="{screen-name}-screen"`
- Form inputs: `testID="{field-name}-input"`
- Buttons: `testID="{action}-button"`
- Lists: `testID="{list-name}-list"`, items: `testID="{list-name}-item-{index}"`
