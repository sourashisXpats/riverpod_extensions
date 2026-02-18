# 🚀 Quick Start: Using Enhanced Riverpod Extensions

## ⚡ 5-Minute Guide

### 1. StateProvider - Most Common

```dart
// Your existing providers work as-is!
final loadingProvider = StateProvider<bool>((ref) => false);
final pageProvider = StateProvider<int>((ref) => 0);

// ✨ NEW: Simpler state updates
loadingProvider.set(ref, true);              // Instead of: ref.read(loadingProvider.notifier).state = true
loadingProvider.toggle(ref);                 // For booleans: flip true/false

pageProvider.updateWith(ref, (p) => p + 1);  // Instead of: manual increment
pageProvider.reset(ref, 0);                  // Reset to default value
```

### 2. StateNotifierProvider - For Complex State

```dart
final listProvider = StateNotifierProvider<Controller, AsyncValue<Data>>(...);

// ✨ NEW: Cleaner notifier access
listProvider.getNotifier(ref).loadMore();    // Instead of: ref.read(listProvider.notifier).loadMore()

listProvider.withNotifier(ref, (controller) {
  controller.loadMore();
  controller.refresh();
});
```

### 3. AsyncValue - Better UI Handling

```dart
final AsyncValue<Data> asyncValue = ref.watch(someProvider);

// ✨ NEW: Easier widget rendering
asyncValue.whenWidget(
  data: (data) => DataWidget(data),
  error: (e, s) => ErrorWidget(),
  loading: () => LoadingWidget(),
);

// ✨ NEW: Transform data
final names = asyncValue.mapData((data) => data.name);

// ✨ NEW: Check if we have valid data
if (asyncValue.isData) {
  // Has data, not loading or error
}
```

### 4. Batch Operations - Multiple Providers

```dart
// ✨ NEW: Reset many providers at once
ref.invalidateAll([
  field1Provider,
  field2Provider,
  field3Provider,
]);
```

### 5. Caching - AutoDispose Providers

```dart
@riverpod
Future<Data> expensiveData(Ref ref) async {
  ref.cacheFor(Duration(minutes: 5));  // ✨ Keep alive for 5 minutes
  return await fetchData();
}
```

## 📝 Common Patterns

### Loading Pattern
```dart
// Before: 2 lines
ref.read(loadingProvider.notifier).state = true;
ref.read(loadingProvider.notifier).state = false;

// After: 1 line each
loadingProvider.toggle(ref);
loadingProvider.toggle(ref);
```

### Form Reset
```dart
// Before: Many lines
ref.read(provider1.notifier).state = null;
ref.read(provider2.notifier).state = null;
// ...

// After: 1 line
ref.invalidateAll([provider1, provider2, ...]);
```

### Increment/Decrement
```dart
// Before
final current = ref.read(counterProvider);
ref.read(counterProvider.notifier).state = current + 1;

// After
counterProvider.updateWith(ref, (count) => count + 1);
```

## 🎯 Where to Use

| Extension | Use When | Example |
|-----------|----------|---------|
| `.set()` | Simple value update | `loadingProvider.set(ref, true)` |
| `.toggle()` | Boolean flip | `visibleProvider.toggle(ref)` |
| `.updateWith()` | Computed update | `counterProvider.updateWith(ref, (c) => c + 1)` |
| `.reset()` | Back to default | `formProvider.reset(ref, 0)` |
| `.getNotifier()` | Call notifier methods | `listProvider.getNotifier(ref).loadMore()` |
| `.invalidateAll()` | Reset many providers | `ref.invalidateAll([p1, p2, p3])` |
| `.whenWidget()` | Render AsyncValue UI | `asyncValue.whenWidget(data: ...)` |

## ⚠️ Important Notes

1. **Reading/Watching**: Still use standard `ref.read()` and `ref.watch()` - they work perfectly
2. **Backward Compatible**: All your existing code continues to work
3. **Gradual Adoption**: Use new extensions in new code, refactor old code gradually
4. **Type Safe**: Everything is fully type-checked at compile time

## 📚 Learn More

- **Quick Reference**: See `RIVERPOD_EXTENSIONS_CHEATSHEET.md`
- **Detailed Guide**: See `RIVERPOD_EXTENSIONS_GUIDE.md`
- **Examples**: See `examples/before_after_examples.dart`
- **Summary**: See `ENHANCEMENT_SUMMARY.md`

## ✅ You're Ready!

Start using these extensions in your next feature. They'll make your state management code cleaner and more maintainable. 

Remember: **Start small, adopt gradually, and enjoy cleaner code!** 🎉
