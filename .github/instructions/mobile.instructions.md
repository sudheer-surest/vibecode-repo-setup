---
applyTo: "apps/mobile/**/*.{ts,tsx}"
---

# React Native / Expo Mobile — Coding Standards

## Stack
- React Native 0.74 + Expo SDK 51
- TypeScript strict mode (same rules as frontend.instructions.md)
- Expo Router (file-based routing) — no React Navigation directly
- State: React Query + Zustand + MMKV (offline-first persistence)
- UI: custom design system built on rn-primitives / Gluestack UI v2
- E2E Testing: Detox — all critical flows

## Project Structure
```
app/
├── (auth)/             # Unauthenticated screens
│   ├── login.tsx
│   └── onboarding/
├── (app)/              # Authenticated tab/stack navigator
│   ├── _layout.tsx     # Root authenticated layout + auth guard
│   ├── (tabs)/
│   │   ├── home/
│   │   ├── profile/
│   │   └── settings/
│   └── [feature]/
features/               # Feature modules (same pattern as web)
├── auth/
├── profile/
└── notifications/
components/             # Shared UI components
├── ui/                 # Design system atoms
└── layouts/
hooks/                  # Shared custom hooks
services/               # API client, push notifications, analytics
e2e/                    # Detox test suites
```

## Navigation (Expo Router)
- Use typed routes: `router.push('/(app)/(tabs)/profile')` with Expo Router types
- Always provide `title` and options in `<Stack.Screen />` for accessibility
- Deep link paths must match server-side canonical URLs
- Protected routes: check auth in `_layout.tsx` using `useRootNavigationState`

## Component Rules
- Max 40 lines for component body — same as web
- Use `StyleSheet.create()` — never inline style objects (causes re-renders)
- NativeWind (Tailwind) for styling where possible — fallback to StyleSheet
- Platform-specific files: `Component.ios.tsx`, `Component.android.tsx`
- Safe area: always wrap screen with `useSafeAreaInsets()` or `SafeAreaView`

```typescript
// Screen component pattern
export default function ProfileScreen() {
  const insets = useSafeAreaInsets();
  const { data: user, isLoading } = useCurrentUser();

  if (isLoading) return <LoadingScreen />;
  if (!user) return <Redirect href="/(auth)/login" />;

  return (
    <View style={[styles.container, { paddingTop: insets.top }]}>
      <ProfileContent user={user} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
});
```

## Offline-First Pattern
- All user-facing data must be persisted to MMKV via React Query's `persister`
- Mutations: optimistic updates with rollback on error
- Network awareness: use `@react-native-community/netinfo`
- Sync strategy: background sync on app foreground via `AppState`

## Push Notifications
- Use Expo Notifications SDK only — never raw Firebase/APNs directly
- Register push token via `notifications` feature module on login
- All notification handling in centralized `NotificationService`
- Deep link from notification tap via Expo Router `LinkingOptions`

## Performance
- FlatList / FlashList for all lists — never `map()` into ScrollView
- `useMemo` / `useCallback` only where profiling shows re-render cost
- Image: use `expo-image` — never `<Image>` from React Native core
- Heavy operations in `@shopify/react-native-skia` or native modules — not JS thread
- Enable Hermes engine — verify in `app.json`

## Security
- Never store auth tokens in AsyncStorage — use `expo-secure-store`
- Certificate pinning for production API calls
- Jailbreak/root detection via `expo-device` checks for sensitive features
- Obfuscate JS bundle for production (Metro + Proguard/R8)
- Biometric auth via `expo-local-authentication` for sensitive actions

## Detox E2E Standards
- All critical user flows MUST have Detox E2E coverage:
  - Sign up / Login / Logout
  - Core feature happy paths
  - Offline → online sync
  - Push notification tap → deep link
- Test IDs: always add `testID="kebab-case-id"` to interactive elements
- Detox config: `detox.config.js` at root with debug/release builds
- Run in CI against real device farms (AWS Device Farm or BrowserStack)

```typescript
// Detox test pattern
describe('Login Flow', () => {
  beforeEach(async () => {
    await device.reloadReactNative();
  });

  it('should login with valid credentials', async () => {
    await element(by.id('email-input')).typeText('user@example.com');
    await element(by.id('password-input')).typeText('ValidPass123!');
    await element(by.id('login-button')).tap();
    await expect(element(by.id('home-screen'))).toBeVisible();
  });
});
```

## OTA Updates
- Use `expo-updates` for JS bundle OTA — critical patches only
- Validate update channel per environment: dev/staging/production
- Never OTA changes that touch native modules — submit to store instead
