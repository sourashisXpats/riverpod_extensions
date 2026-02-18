# Riverpod Extensions - Quick Reference Cheat Sheet

## 🎯 StateProvider

```dart
final counterProvider = StateProvider<int>((ref) => 0);

// Read/Watch
counterProvider.read(ref)              // Read once, no rebuild
counterProvider.watch(ref)             // Watch and rebuild

// Update
counterProvider.set(ref, 10)           // Set new value
counterProvider.update(ref, 10)        // Alias for set (backward compatible)
counterProvider.updateWith(ref, (v) => v + 1)  // Update based on current
counterProvider.reset(ref, 0)          // Reset to default

// Boolean helpers
boolProvider.toggle(ref)               // Toggle true/false
```

## 🎯 StateNotifierProvider

```dart
final listProvider = StateNotifierProvider<Controller, AsyncValue<Data>>(...);

// Read/Watch
listProvider.read(ref)                 // Read state
listProvider.watch(ref)                // Watch state

// Notifier access
listProvider.getNotifier(ref).method() // Get notifier and call method
listProvider.withNotifier(ref, (n) => n.loadMore())  // Execute with notifier
await listProvider.withNotifierAsync(ref, (n) async => await n.fetch())
```

## 🎯 NotifierProvider (Riverpod 2.0+)

```dart
@riverpod
class Counter extends _$Counter {
  @override
  int build() => 0;
  void increment() => state++;
}

// Read/Watch
counterProvider.read(ref)              // Read state
counterProvider.watch(ref)             // Watch state

// Notifier access
counterProvider.getNotifier(ref).increment()
counterProvider.withNotifier(ref, (n) => n.increment())
```

## 🎯 AsyncNotifierProvider

```dart
@riverpod
class DataNotifier extends _$DataNotifier {
  @override
  Future<Data> build() async => fetchData();
}

// Read/Watch
dataNotifierProvider.read(ref)         // Read AsyncValue
dataNotifierProvider.watch(ref)        // Watch AsyncValue

// Status checks
dataNotifierProvider.isLoading(ref)    // bool
dataNotifierProvider.hasError(ref)     // bool
dataNotifierProvider.hasValue(ref)     // bool
dataNotifierProvider.valueOrNull(ref)  // Data?

// Notifier access
await dataNotifierProvider.withNotifierAsync(ref, (n) async => await n.refresh())
```

## 🎯 FutureProvider

```dart
@riverpod
Future<Data> fetchData(Ref ref) async => getData();

// Read/Watch
fetchDataProvider.read(ref)            // Read AsyncValue
fetchDataProvider.watch(ref)           // Watch AsyncValue
fetchDataProvider.watchData(ref)       // Watch data (null if loading/error)

// Status checks
fetchDataProvider.isLoading(ref)
fetchDataProvider.hasError(ref)
fetchDataProvider.hasValue(ref)
```

## 🎯 StreamProvider

```dart
final streamProvider = StreamProvider<Data>((ref) => stream);

// Read/Watch
streamProvider.read(ref)               // Read AsyncValue
streamProvider.watch(ref)              // Watch AsyncValue
streamProvider.watchData(ref)          // Watch data (null if loading/error)

// Widget rendering
streamProvider.watchStream(
  ref,
  onData: (data) => DataWidget(data),
  onError: (e, s) => ErrorWidget(),
  onLoading: () => LoadingWidget(),
)
```

## 🎯 AsyncValue

```dart
final AsyncValue<Data> asyncValue = ...;

// Widget rendering
asyncValue.whenWidget(
  data: (data) => DataWidget(data),
  error: (e, s) => ErrorWidget(),
  loading: () => LoadingWidget(),
)

// Null-safe widget
asyncValue.dataOrNull((data) => DataWidget(data))  // Widget?

// Callbacks
asyncValue.onData((data) => print(data))
asyncValue.onError((e, s) => print(e))

// Transformations
final AsyncValue<String> names = asyncValue.mapData((d) => d.name)

// Status
asyncValue.isData                      // true if has data (not loading/error)
```

## 🎯 Provider Lifecycle

```dart
// Invalidate (reset)
provider.invalidate(ref)

// Refresh (reset and return new value)
final newValue = provider.refresh(ref)

// Batch operations
ref.invalidateAll([provider1, provider2, provider3])
final values = ref.refreshAll([provider1, provider2, provider3])
```

## 🎯 Caching (AutoDispose)

```dart
@riverpod
Future<Data> cachedData(Ref ref) async {
  ref.cacheFor(Duration(minutes: 5))     // Keep alive for 5 minutes
  ref.cacheUntil(() => condition)        // Keep alive until condition
  return await fetchData();
}
```

## 🎯 Regular Provider

```dart
final provider = Provider<Service>((ref) => Service());

// Read/Watch
provider.read(ref)
provider.watch(ref)
```

## 📋 Common Patterns

### Loading State Pattern
```dart
// Before
ref.read(loadingProvider.notifier).state = true;
// work...
ref.read(loadingProvider.notifier).state = false;

// After
loadingProvider.set(ref, true);
// work...
loadingProvider.set(ref, false);

// Or simplest
loadingProvider.toggle(ref);
// work...
loadingProvider.toggle(ref);
```

### Pagination Pattern
```dart
// Update page and load more
pageProvider.updateWith(ref, (p) => p + 1);
listProvider.getNotifier(ref).loadMore();
```

### Form Reset Pattern
```dart
ref.invalidateAll([
  field1Provider,
  field2Provider,
  field3Provider,
]);
```

### Conditional Update Pattern
```dart
provider.updateWith(ref, (current) {
  return condition ? newValue : current;
});
```

## 🚀 Performance Tips

- Use `.read()` in callbacks (no rebuild)
- Use `.watch()` in build methods (rebuild on change)
- Use `ref.cacheFor()` for expensive operations
- Use `invalidateAll()` for batch resets
- Use `.watchData()` to avoid rebuilding on loading states

## ✨ IDE Shortcuts

Type `provider.` and get autocomplete for:
- `read(ref)` / `watch(ref)`
- `set(ref, value)` / `update(ref, value)`
- `updateWith(ref, fn)`
- `reset(ref, default)`
- `toggle(ref)` (booleans)
- `getNotifier(ref)`
- `isLoading(ref)` / `hasError(ref)` / `hasValue(ref)`
- `invalidate(ref)` / `refresh(ref)`

---

**Remember**: All extensions are type-safe and provide full IDE autocomplete support!
