---
name: mobile-feature
description: Design and implement a React Native/Expo feature with offline support, accessibility, and Detox E2E tests
mode: agent
tools: [codebase, editFiles, runTerminalCommand]
---

Design and implement the following mobile feature for React Native/Expo.

**Feature:** ${input:featureDescription}
**Screen(s) affected:** ${input:screenNames}

## Implementation Workflow:

### Phase 1: Screen & Navigation Design
1. Map the feature to Expo Router file structure
2. Define screen components needed (list, detail, modal, form)
3. Identify navigation flow (stack, modal, tab, deep link)
4. Plan the `testID` scheme for Detox

### Phase 2: Data Layer
```typescript
// React Query hook pattern — always with tenant scoping
export function useFeatureData(filters?: FeatureFilters) {
  const { tenantId } = useTenantContext();

  return useQuery({
    queryKey: ['feature', tenantId, filters],
    queryFn: () => featureApi.list({ tenantId, ...filters }),
    staleTime: 30_000,
    // Persisted to MMKV for offline-first
  });
}

// Mutation with optimistic update
export function useCreateFeature() {
  const queryClient = useQueryClient();
  const { tenantId } = useTenantContext();

  return useMutation({
    mutationFn: (data: CreateFeatureInput) =>
      featureApi.create({ ...data, tenantId }),
    onMutate: async (newItem) => {
      // Cancel outgoing refetches
      await queryClient.cancelQueries({ queryKey: ['feature', tenantId] });
      // Snapshot for rollback
      const previous = queryClient.getQueryData(['feature', tenantId]);
      // Optimistically update
      queryClient.setQueryData(['feature', tenantId], (old: any[]) => [
        ...old,
        { ...newItem, id: 'temp-' + Date.now() },
      ]);
      return { previous };
    },
    onError: (err, newItem, context) => {
      queryClient.setQueryData(['feature', tenantId], context?.previous);
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: ['feature', tenantId] });
    },
  });
}
```

### Phase 3: UI Components
Follow the component hierarchy:
1. Screen component (thin — layout + data fetching)
2. Feature-specific components (co-located in `features/{name}/components/`)
3. Shared atoms from design system

```typescript
// Screen pattern
export default function FeatureScreen() {
  const insets = useSafeAreaInsets();
  const { data, isLoading, isError } = useFeatureData();

  if (isLoading) return <LoadingScreen testID="feature-loading" />;
  if (isError) return <ErrorScreen testID="feature-error" onRetry={() => refetch()} />;

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}
          testID="feature-screen">
      <FlashList
        data={data?.items ?? []}
        renderItem={({ item }) => <FeatureItem item={item} testID={`feature-item-${item.id}`} />}
        estimatedItemSize={80}
        ListEmptyComponent={<EmptyState testID="feature-empty" />}
      />
    </View>
  );
}
```

### Phase 4: Offline Support
```typescript
// Persist React Query cache to MMKV
import { createSyncStoragePersister } from '@tanstack/query-sync-storage-persister';
import { MMKV } from 'react-native-mmkv';

const storage = new MMKV({ id: 'react-query-cache' });
export const mmkvPersister = createSyncStoragePersister({
  storage: {
    getItem: (key) => storage.getString(key) ?? null,
    setItem: (key, value) => storage.set(key, value),
    removeItem: (key) => storage.delete(key),
  },
});
```

### Phase 5: Detox E2E Tests
Write tests in `apps/mobile/e2e/flows/{feature}.e2e.ts`:
- Happy path: full feature flow from entry to completion
- Error state: API failure handling
- Offline: disconnect → use feature → reconnect → sync
- Deep link: open from notification

```typescript
describe('{Feature} Flow', () => {
  beforeAll(async () => {
    await device.launchApp({ newInstance: true });
    await loginAsTestUser(); // helper
  });

  beforeEach(async () => {
    await device.reloadReactNative();
  });

  it('should complete happy path', async () => {
    await element(by.id('nav-feature-tab')).tap();
    await waitFor(element(by.id('feature-screen'))).toBeVisible().withTimeout(3000);
    // ... continue test
    await expect(element(by.id('success-toast'))).toBeVisible();
  });

  it('should handle offline gracefully', async () => {
    await device.setURLBlacklist(['.*api.*']);
    await element(by.id('feature-action-button')).tap();
    await expect(element(by.id('offline-banner'))).toBeVisible();
    await device.setURLBlacklist([]);
  });
});
```

### Phase 6: Accessibility
- [ ] All interactive elements have `accessibilityLabel`
- [ ] `accessibilityRole` set on custom interactive elements
- [ ] `accessibilityState` for toggles/checkboxes
- [ ] Focus management on navigation (use `AccessibilityInfo.setAccessibilityFocus`)
- [ ] Color contrast passes WCAG AA
- [ ] Test with iOS VoiceOver and Android TalkBack

### Done Checklist
- [ ] Feature implementation complete
- [ ] Unit tests for hooks and utilities
- [ ] Detox E2E for critical paths
- [ ] Offline behavior tested manually
- [ ] Accessibility tested with screen reader
- [ ] Deep link configured if applicable
- [ ] testID added to all interactive/observable elements
- [ ] OTA-safe (no native changes if using expo-updates)
