# Riverpod Extensions Guide

This guide explains how to use the enhanced Riverpod extensions in your project for cleaner, more maintainable state management.

## Table of Contents

1. [StateProvider Extensions](#stateprovider-extensions)
2. [StateNotifierProvider Extensions](#statenotifierprovider-extensions)
3. [NotifierProvider Extensions](#notifierprovider-extensions)
4. [AsyncNotifierProvider Extensions](#asyncnotifierprovider-extensions)
5. [FutureProvider Extensions](#futureprovider-extensions)
6. [StreamProvider Extensions](#streamprovider-extensions)
7. [AsyncValue Extensions](#asyncvalue-extensions)
8. [Provider Lifecycle](#provider-lifecycle)
9. [Batch Operations](#batch-operations)
10. [Migration Examples](#migration-examples)

---

## StateProvider Extensions

`StateProvider` is the most common provider type in your project. The extensions make it much easier to work with.

### Basic Operations

```dart
// Define a StateProvider
final counterProvider = StateProvider<int>((ref) => 0);
final nameProvider = StateProvider<String?>((ref) => null);
final loadingProvider = StateProvider<bool>((ref) => false);

// ✅ NEW: Read value
final count = counterProvider.read(ref);

// ✅ NEW: Watch value (rebuilds on change)
final count = counterProvider.watch(ref);

// ✅ NEW: Set value (cleaner than .update)
counterProvider.set(ref, 10);

// ✅ IMPROVED: Update still works for backward compatibility
counterProvider.update(ref, 10);

// ✅ NEW: Update based on current value
counterProvider.updateWith(ref, (current) => current + 1);

// ✅ NEW: Reset to default
counterProvider.reset(ref, 0);

// ✅ NEW: Toggle boolean providers
loadingProvider.toggle(ref);
```

### Real-World Example

**Before:**
```dart
// Old verbose way
final currentStep = ref.watch(formStepsProvider);
ref.read(formStepsProvider.notifier).state = currentStep + 1;
ref.read(loadingProvider.notifier).state = true;
```

**After:**
```dart
// New concise way
final currentStep = formStepsProvider.watch(ref);
formStepsProvider.updateWith(ref, (step) => step + 1);
loadingProvider.set(ref, true);
// or even simpler for booleans:
loadingProvider.toggle(ref);
```

---

## StateNotifierProvider Extensions

For `StateNotifierProvider`, which you use for complex state management like pagination.

### Basic Operations

```dart
final farmerListProvider = StateNotifierProvider<FarmerController, AsyncValue<FarmerListModel?>>(
  (ref) => FarmerController(ref: ref)
);

// ✅ NEW: Read the state
final farmers = farmerListProvider.read(ref);

// ✅ NEW: Watch the state
final farmers = farmerListProvider.watch(ref);

// ✅ NEW: Get the notifier (controller)
final controller = farmerListProvider.getNotifier(ref);
controller.loadMore();

// ✅ NEW: Execute function with notifier
farmerListProvider.withNotifier(ref, (controller) {
  controller.loadMore();
  return controller.hasMore;
});

// ✅ NEW: Async operations
final hasMore = await farmerListProvider.withNotifierAsync(ref, (controller) async {
  await controller.loadMore();
  return controller.hasMore;
});
```

### Real-World Example

**Before:**
```dart
ref.read(farmerListProvider.notifier).loadMore();
final state = ref.watch(farmerListProvider);
```

**After:**
```dart
farmerListProvider.getNotifier(ref).loadMore();
final state = farmerListProvider.watch(ref);
```

---

## NotifierProvider Extensions

For Riverpod 2.0+ `NotifierProvider` (code generation with `@riverpod`).

### Basic Operations

```dart
@riverpod
class ExpandedStateNotifier extends _$ExpandedStateNotifier {
  @override
  bool build(String tileId) => false;
  
  void toggle() => state = !state;
}

// ✅ NEW: Read/Watch state
final isExpanded = expandedStateNotifierProvider(tileId).read(ref);
final isExpanded = expandedStateNotifierProvider(tileId).watch(ref);

// ✅ NEW: Get notifier and call methods
expandedStateNotifierProvider(tileId).getNotifier(ref).toggle();

// ✅ NEW: With notifier pattern
expandedStateNotifierProvider(tileId).withNotifier(ref, (notifier) {
  notifier.toggle();
});
```

---

## AsyncNotifierProvider Extensions

For async state management with `@riverpod` annotation.

### Basic Operations

```dart
@riverpod
class FormNotifier extends _$FormNotifier {
  @override
  Future<FormData> build() async {
    return await fetchFormData();
  }
}

// ✅ NEW: Read AsyncValue
final asyncValue = formNotifierProvider.read(ref);

// ✅ NEW: Watch AsyncValue
final asyncValue = formNotifierProvider.watch(ref);

// ✅ NEW: Quick status checks
if (formNotifierProvider.isLoading(ref)) {
  // Show loading
}

if (formNotifierProvider.hasError(ref)) {
  // Show error
}

if (formNotifierProvider.hasValue(ref)) {
  final data = formNotifierProvider.valueOrNull(ref);
  // Use data
}

// ✅ NEW: Get notifier for async operations
await formNotifierProvider.withNotifierAsync(ref, (notifier) async {
  await notifier.refresh();
});
```

---

## FutureProvider Extensions

For `@riverpod` Future providers.

### Basic Operations

```dart
@riverpod
Future<FarmerListModel?> getFarmerList(Ref ref, {
  required int limit,
  required int page,
  required int patchId,
}) async {
  // ... implementation
}

// ✅ NEW: Read/Watch AsyncValue
final asyncValue = getFarmerListProvider(limit: 5, page: 0, patchId: 1).read(ref);
final asyncValue = getFarmerListProvider(limit: 5, page: 0, patchId: 1).watch(ref);

// ✅ NEW: Watch data directly (null if loading/error)
final farmers = getFarmerListProvider(limit: 5, page: 0, patchId: 1).watchData(ref);

// ✅ NEW: Status checks
final provider = getFarmerListProvider(limit: 5, page: 0, patchId: 1);
if (provider.isLoading(ref)) { /* ... */ }
if (provider.hasError(ref)) { /* ... */ }
if (provider.hasValue(ref)) { /* ... */ }
```

---

## StreamProvider Extensions

For real-time data streams.

### Widget Rendering

```dart
final notificationStreamProvider = StreamProvider<NotificationModel>((ref) {
  // ... stream implementation
});

// ✅ NEW: Render widget based on stream state
Widget build(BuildContext context, WidgetRef ref) {
  return notificationStreamProvider.watchStream(
    ref,
    onData: (notification) => NotificationTile(notification: notification),
    onError: (error, stack) => ErrorWidget(error: error),
    onLoading: () => CircularProgressIndicator(),
  );
}

// ✅ NEW: Watch data directly
final notification = notificationStreamProvider.watchData(ref);
```

---

## AsyncValue Extensions

Enhanced helpers for working with `AsyncValue`.

### Widget Rendering

```dart
// ✅ NEW: Render widget with custom loading/error
asyncValue.whenWidget(
  data: (data) => DataWidget(data),
  error: (error, stack) => ErrorWidget(error),
  loading: () => LoadingWidget(),
);

// ✅ NEW: Get widget or null
final widget = asyncValue.dataOrNull((data) => DataWidget(data));

// ✅ NEW: Execute callbacks
asyncValue.onData((data) {
  print('Data received: $data');
});

asyncValue.onError((error, stack) {
  print('Error: $error');
});

// ✅ NEW: Map data to different type
final AsyncValue<String> names = asyncValue.mapData((user) => user.name);

// ✅ NEW: Check if we have valid data
if (asyncValue.isData) {
  // We have data, not loading, not error
}
```

---

## Provider Lifecycle

### Invalidation and Refresh

```dart
// ✅ NEW: Invalidate (reset) a provider
farmerListProvider.invalidate(ref);

// ✅ NEW: Refresh and get new value
final newData = farmerListProvider.refresh(ref);
```

### Caching (AutoDispose providers)

```dart
@riverpod
Future<Data> expensiveData(Ref ref) async {
  // ✅ NEW: Keep alive for 5 minutes
  ref.cacheFor(Duration(minutes: 5));
  
  return await fetchExpensiveData();
}

@riverpod
Future<Data> conditionalCache(Ref ref) async {
  // ✅ NEW: Keep alive until condition is met
  ref.cacheUntil(() => someCondition);
  
  return await fetchData();
}
```

---

## Batch Operations

Handle multiple providers at once.

```dart
// ✅ NEW: Invalidate multiple providers
ref.invalidateAll([
  selectedStateProvider,
  selectedDistrictProvider,
  selectedBlockProvider,
]);

// ✅ NEW: Refresh multiple providers
final values = ref.refreshAll([
  provider1,
  provider2,
  provider3,
]);
```

---

## Migration Examples

### Example 1: Land Identification Form

**Before:**
```dart
ref.read(selectedStateProvider.notifier).state = null;
ref.read(selectedDistrictProvider.notifier).state = null;
ref.read(selectedBlockProvider.notifier).state = null;
ref.read(loadingProvider.notifier).state = true;

final selectedState = ref.watch(selectedStateProvider);
final selectedDistrict = ref.watch(selectedDistrictProvider);
```

**After:**
```dart
// Clear values
ref.invalidateAll([
  selectedStateProvider,
  selectedDistrictProvider,
  selectedBlockProvider,
]);
loadingProvider.set(ref, true);

// Watch values
final selectedState = selectedStateProvider.watch(ref);
final selectedDistrict = selectedDistrictProvider.watch(ref);
```

### Example 2: Auth Controller

**Before:**
```dart
ref.read(loadingStateProvider.notifier).update((state) => true);
// ... do work
ref.read(loadingStateProvider.notifier).update((state) => false);
```

**After:**
```dart
loadingStateProvider.set(ref, true);
// ... do work
loadingStateProvider.set(ref, false);

// Or even simpler if just toggling:
loadingStateProvider.toggle(ref);
// ... do work
loadingStateProvider.toggle(ref);
```

### Example 3: Farmer List Pagination

**Before:**
```dart
final state = ref.watch(farmerListProvider);
ref.read(farmerListProvider.notifier).loadMore();
ref.read(pageProvider.notifier).update((state) => state + 1);
```

**After:**
```dart
final state = farmerListProvider.watch(ref);
farmerListProvider.getNotifier(ref).loadMore();
pageProvider.updateWith(ref, (page) => page + 1);
```

### Example 4: Form Step Management

**Before:**
```dart
final currentStep = ref.watch(formStepsProvider);
ref.read(formStepsProvider.notifier).state = currentStep + 1;
ref.read(visitedMaxStepProvider.notifier).state = max(currentStep + 1, visitedMax);
```

**After:**
```dart
final currentStep = formStepsProvider.watch(ref);
formStepsProvider.updateWith(ref, (step) => step + 1);
visitedMaxStepProvider.updateWith(ref, (max) => max > currentStep + 1 ? max : currentStep + 1);
```

---

## Best Practices

1. **Use `.watch()` in build methods**: Rebuilds when state changes
2. **Use `.read()` in callbacks**: Doesn't rebuild, just reads current value
3. **Use `.set()` for simple updates**: Cleaner than `.update()`
4. **Use `.updateWith()` for computed updates**: When new value depends on old
5. **Use `.toggle()` for booleans**: Most readable way to flip a boolean
6. **Use batch operations**: When updating multiple related providers
7. **Use caching for expensive operations**: Prevent unnecessary recomputation
8. **Use provider extensions consistently**: Makes code more predictable

---

## Performance Tips

1. **Avoid unnecessary watches**: Use `.read()` when you don't need rebuilds
2. **Cache expensive providers**: Use `ref.cacheFor()` for data that rarely changes
3. **Batch invalidations**: Use `invalidateAll()` instead of multiple `invalidate()` calls
4. **Use AutoDispose**: For providers that aren't needed all the time
5. **Watch specific data**: Use `.watchData()` to avoid rebuilding on loading/error states

---

## Type Safety

All extensions maintain full type safety:

```dart
// ✅ Type-safe
final int count = counterProvider.read(ref);

// ✅ Type-safe with nullability
final String? name = nameProvider.read(ref);

// ✅ Type-safe with complex types
final AsyncValue<FarmerListModel?> farmers = farmerListProvider.watch(ref);
```

---

## Summary

These extensions provide:

- ✅ **Cleaner syntax**: Less boilerplate, more readable
- ✅ **Consistency**: Same patterns across all provider types
- ✅ **Type safety**: Full Dart type inference support
- ✅ **Discoverability**: IDE autocomplete shows all available methods
- ✅ **Backward compatibility**: Old code still works, migrate gradually
- ✅ **Performance**: No overhead, just convenience methods
- ✅ **Coverage**: All provider types (State, StateNotifier, Notifier, AsyncNotifier, Future, Stream)

Start using these extensions in your project to write cleaner, more maintainable Riverpod code!
