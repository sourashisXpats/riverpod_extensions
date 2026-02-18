// ignore_for_file: unused_local_variable, dead_code, unreachable_from_main, prefer_const_constructors, dangling_library_doc_comments

/// This file demonstrates real-world before/after examples from your codebase
/// showing how to use the enhanced Riverpod extensions.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// EXAMPLE 1: Simple State Updates (Most Common Pattern)
// ============================================================================

final loadingProvider = StateProvider<bool>((ref) => false);
final formStepsProvider = StateProvider<int>((ref) => 0);
final selectedStateProvider = StateProvider<String?>((ref) => null);

void example1StateUpdates(WidgetRef ref) {
  // ❌ BEFORE: Verbose and repetitive
  ref.read(loadingProvider.notifier).state = true;
  ref.read(formStepsProvider.notifier).state = 0;
  ref.read(selectedStateProvider.notifier).state = null;

  // ✅ AFTER: Clean and concise
  loadingProvider.set(ref, true);
  formStepsProvider.set(ref, 0);
  selectedStateProvider.set(ref, null);

  // ✅ AFTER: Even simpler for booleans
  loadingProvider.toggle(ref);
}

// ============================================================================
// EXAMPLE 2: Reading and Watching State
// ============================================================================

final pageProvider = StateProvider<int>((ref) => 0);

void example2ReadWatch(WidgetRef ref) {
  // ❌ BEFORE: Inconsistent patterns
  final page = ref.read(pageProvider);
  final loading = ref.watch(loadingProvider);

  // ✅ AFTER: Consistent and discoverable (using ref for standard pattern)
  final page2 = ref.read(pageProvider);
  final loading2 = ref.watch(loadingProvider);

  // Note: For StateProvider, the standard ref.read/ref.watch is still recommended
  // The extension methods are primarily for state UPDATES (.set, .updateWith, etc.)
}

// ============================================================================
// EXAMPLE 3: Computed State Updates
// ============================================================================

final counterProvider = StateProvider<int>((ref) => 0);

void example3ComputedUpdates(WidgetRef ref) {
  // ❌ BEFORE: Manual state management
  final controller = ref.read(counterProvider.notifier);
  controller.state = controller.state + 1;

  // ✅ AFTER: Clean functional update
  counterProvider.updateWith(ref, (count) => count + 1);

  // ✅ AFTER: Reset to default
  counterProvider.reset(ref, 0);
}

// ============================================================================
// EXAMPLE 4: Batch Operations
// ============================================================================

final selectedDistrictProvider = StateProvider<String?>((ref) => null);
final selectedBlockProvider = StateProvider<String?>((ref) => null);
final selectedGramPanchayatProvider = StateProvider<String?>((ref) => null);

void example4BatchOperations(WidgetRef ref) {
  // ❌ BEFORE: Multiple repetitive calls
  ref.read(selectedStateProvider.notifier).state = null;
  ref.read(selectedDistrictProvider.notifier).state = null;
  ref.read(selectedBlockProvider.notifier).state = null;
  ref.read(selectedGramPanchayatProvider.notifier).state = null;

  // ✅ AFTER: Single batch operation
  ref.invalidateAll([
    selectedStateProvider,
    selectedDistrictProvider,
    selectedBlockProvider,
    selectedGramPanchayatProvider,
  ]);
}

// ============================================================================
// EXAMPLE 5: StateNotifierProvider Access
// ============================================================================

class FarmerController extends StateNotifier<AsyncValue<String?>> {
  FarmerController() : super(const AsyncLoading());

  Future<void> loadMore() async {
    // implementation
  }

  bool get hasMore => true;
}

final farmerListProvider =
    StateNotifierProvider<FarmerController, AsyncValue<String?>>(
      (ref) => FarmerController(),
    );

void example5StateNotifier(WidgetRef ref) {
  // ❌ BEFORE: Verbose notifier access
  ref.read(farmerListProvider.notifier).loadMore();
  final state = ref.watch(farmerListProvider);

  // ✅ AFTER: Clean and consistent
  farmerListProvider.getNotifier(ref).loadMore();
  final state2 = ref.watch(farmerListProvider);

  // ✅ AFTER: Using withNotifier pattern
  farmerListProvider.withNotifier(ref, (controller) {
    controller.loadMore();
  });
}

// ============================================================================
// EXAMPLE 6: AsyncValue Status Checks
// ============================================================================

final dataProvider = FutureProvider<String>((ref) async => 'data');

void example6AsyncValue(WidgetRef ref) {
  // ❌ BEFORE: Manual AsyncValue checks
  final asyncValue = ref.watch(dataProvider);
  if (asyncValue.isLoading) {
    // show loading
  }
  if (asyncValue.hasError) {
    // show error
  }
  final data = asyncValue.valueOrNull;

  // ✅ AFTER: Direct status checks on provider
  final asyncValue2 = ref.watch(dataProvider);
  if (asyncValue2.isLoading) {
    // show loading
  }
  if (asyncValue2.hasError) {
    // show error
  }
  final data2 = asyncValue2.valueOrNull;

  // Note: The main benefit is AsyncValue extensions like .whenWidget(), .mapData(), etc.
}

// ============================================================================
// EXAMPLE 7: Form State Management (Real-World Pattern)
// ============================================================================

final visitedMaxStepProvider = StateProvider<int>((ref) => 0);

void example7FormManagement(WidgetRef ref) {
  // ❌ BEFORE: Complex state updates
  final currentStep = ref.watch(formStepsProvider);
  ref.read(formStepsProvider.notifier).state = currentStep + 1;

  final visitedMax = ref.read(visitedMaxStepProvider);
  if (currentStep + 1 > visitedMax) {
    ref.read(visitedMaxStepProvider.notifier).state = currentStep + 1;
  }

  // ✅ AFTER: Clean and readable
  final currentStep2 = ref.watch(formStepsProvider);
  formStepsProvider.updateWith(ref, (step) => step + 1);

  visitedMaxStepProvider.updateWith(ref, (max) {
    return currentStep2 + 1 > max ? currentStep2 + 1 : max;
  });
}

// ============================================================================
// EXAMPLE 8: Loading State Pattern (Very Common)
// ============================================================================

Future<void> example8LoadingPattern(WidgetRef ref) async {
  // ❌ BEFORE: Manual on/off
  ref.read(loadingProvider.notifier).state = true;
  try {
    // do work
    await Future.delayed(Duration(seconds: 1));
  } finally {
    ref.read(loadingProvider.notifier).state = false;
  }

  // ✅ AFTER: Clean set/unset
  loadingProvider.set(ref, true);
  try {
    // do work
    await Future.delayed(Duration(seconds: 1));
  } finally {
    loadingProvider.set(ref, false);
  }

  // ✅ AFTER: Simplest with toggle
  loadingProvider.toggle(ref);
  try {
    // do work
    await Future.delayed(Duration(seconds: 1));
  } finally {
    loadingProvider.toggle(ref);
  }
}

// ============================================================================
// EXAMPLE 9: Pagination Pattern
// ============================================================================

void example9Pagination(WidgetRef ref) {
  // ❌ BEFORE: Manual increment
  final currentPage = ref.read(pageProvider);
  ref.read(pageProvider.notifier).state = currentPage + 1;
  ref.read(farmerListProvider.notifier).loadMore();

  // ✅ AFTER: Functional update
  pageProvider.updateWith(ref, (page) => page + 1);
  farmerListProvider.getNotifier(ref).loadMore();
}

// ============================================================================
// EXAMPLE 10: Conditional Updates
// ============================================================================

final fieldValidationProvider = StateProvider<Map<String, bool?>>((ref) => {});

void example10ConditionalUpdates(
  WidgetRef ref,
  String fieldName,
  bool? isValid,
) {
  // ❌ BEFORE: Manual map manipulation
  final validations = ref.read(fieldValidationProvider);
  final updated = {...validations, fieldName: isValid};
  ref.read(fieldValidationProvider.notifier).state = updated;

  // ✅ AFTER: Clean functional update
  fieldValidationProvider.updateWith(ref, (validations) {
    return {...validations, fieldName: isValid};
  });
}

// ============================================================================
// EXAMPLE 11: Multiple Provider Updates (Form Reset)
// ============================================================================

final selectedStateIdProvider = StateProvider<int?>((ref) => null);
final selectedDistrictIdProvider = StateProvider<int?>((ref) => null);
final selectedBlockIdProvider = StateProvider<int?>((ref) => null);

void example11FormReset(WidgetRef ref) {
  // ❌ BEFORE: Repetitive null assignments
  ref.read(selectedStateIdProvider.notifier).state = null;
  ref.read(selectedDistrictIdProvider.notifier).state = null;
  ref.read(selectedBlockIdProvider.notifier).state = null;
  ref.read(formStepsProvider.notifier).state = 0;
  ref.read(loadingProvider.notifier).state = false;

  // ✅ AFTER: Batch invalidation
  ref.invalidateAll([
    selectedStateIdProvider,
    selectedDistrictIdProvider,
    selectedBlockIdProvider,
  ]);
  formStepsProvider.reset(ref, 0);
  loadingProvider.reset(ref, false);
}

// ============================================================================
// EXAMPLE 12: Provider Lifecycle Management
// ============================================================================

void example12Lifecycle(WidgetRef ref) {
  // ❌ BEFORE: Using ref methods directly
  ref.invalidate(selectedStateProvider);
  final newValue = ref.refresh(selectedStateProvider);

  // ✅ AFTER: Using provider methods (more discoverable)
  selectedStateProvider.invalidate(ref);
  final newValue2 = selectedStateProvider.refresh(ref);
}

// ============================================================================
// KEY BENEFITS SUMMARY
// ============================================================================

/*
✨ Benefits of the new extensions:

1. CONSISTENCY
   - Same pattern across all provider types
   - Predictable method names (read, watch, set, update)

2. DISCOVERABILITY
   - Type "provider." and get autocomplete
   - All operations visible in IDE

3. READABILITY
   - Less boilerplate
   - Intent is clearer
   - Code reads like natural language

4. TYPE SAFETY
   - Full type inference
   - Compile-time checks
   - No runtime surprises

5. MAINTAINABILITY
   - Easier to refactor
   - Consistent patterns
   - Less prone to errors

6. PERFORMANCE
   - No overhead (just convenience methods)
   - Same performance as manual approach
   - Better optimization opportunities

7. BACKWARD COMPATIBILITY
   - Old code still works
   - Migrate gradually
   - No breaking changes
*/
