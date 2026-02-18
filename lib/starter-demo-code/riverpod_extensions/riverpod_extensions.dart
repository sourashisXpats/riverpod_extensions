import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:tasar_app/core/shared/extensions/size_extension.dart';
import 'package:tasar_app/gen/colors.gen.dart';

// ============================================================================
// SIMPLIFIED PROVIDER ACCESS
// ============================================================================

/// Simplified provider access - allows calling provider as a function
/// Usage: `myProvider(ref)` instead of `ref.read(myProvider)`
extension ProviderAccessExtension<T> on ProviderListenable<T> {
  T call(WidgetRef ref) => ref.read(this as ProviderBase<T>);
}

// ============================================================================
// STATE PROVIDER EXTENSIONS
// ============================================================================

/// Comprehensive helpers for `StateProvider` - the most commonly used provider type
extension StateProviderExtension<T> on StateProvider<T> {
  /// Read the current state value directly
  /// Usage: `myProvider.value(ref)`
  T value(WidgetRef ref) => ref.read(this);

  /// Watch the current state value (causes rebuild on change)
  /// Usage: `myProvider.observe(ref)`
  T observe(WidgetRef ref) => ref.watch(this);

  /// Update the state to a new value
  /// Usage: `myProvider.set(ref, newValue)`
  void set(WidgetRef ref, T newValue) {
    ref.read(notifier).state = newValue;
  }

  /// Legacy alias for `set` - kept for backward compatibility
  void update(WidgetRef ref, T newValue) => set(ref, newValue);

  /// Update the state using a function of the current value
  /// Usage: `myProvider.updateWith(ref, (state) => state + 1)`
  void updateWith(WidgetRef ref, T Function(T current) updateFn) {
    final controller = ref.read(notifier);
    controller.state = updateFn(controller.state);
  }

  /// Reset the state to a default value
  /// Usage: `myProvider.reset(ref, defaultValue)`
  void reset(WidgetRef ref, T defaultValue) {
    ref.read(notifier).state = defaultValue;
  }

  /// Toggle boolean state (only works for StateProvider<bool>)
  void toggle(WidgetRef ref) {
    if (T == bool) {
      final current = ref.read(notifier).state as bool;
      ref.read(notifier).state = !current as T;
    }
  }
}

/// AutoDispose StateProvider extensions
extension AutoDisposeStateProviderExtension<T> on AutoDisposeStateProvider<T> {
  T value(WidgetRef ref) => ref.read(this);
  T observe(WidgetRef ref) => ref.watch(this);

  void set(WidgetRef ref, T newValue) {
    ref.read(notifier).state = newValue;
  }

  void update(WidgetRef ref, T newValue) => set(ref, newValue);

  void updateWith(WidgetRef ref, T Function(T current) updateFn) {
    final controller = ref.read(notifier);
    controller.state = updateFn(controller.state);
  }

  void reset(WidgetRef ref, T defaultValue) {
    ref.read(notifier).state = defaultValue;
  }

  void toggle(WidgetRef ref) {
    if (T == bool) {
      final current = ref.read(notifier).state as bool;
      ref.read(notifier).state = !current as T;
    }
  }
}

// ============================================================================
// STATE NOTIFIER PROVIDER EXTENSIONS
// ============================================================================

/// Extensions for StateNotifierProvider
extension StateNotifierProviderExtension<N extends StateNotifier<S>, S>
    on StateNotifierProvider<N, S> {
  /// Read the current state
  S read(WidgetRef ref) => ref.read(this);

  /// Watch the current state (causes rebuild on change)
  S watch(WidgetRef ref) => ref.watch(this);

  /// Get the notifier to call methods on it
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  /// Execute a function with the notifier
  R withNotifier<R>(WidgetRef ref, R Function(N notifier) fn) {
    return fn(ref.read(notifier));
  }

  /// Execute an async function with the notifier
  Future<R> withNotifierAsync<R>(
    WidgetRef ref,
    Future<R> Function(N notifier) fn,
  ) {
    return fn(ref.read(notifier));
  }
}

/// AutoDispose StateNotifierProvider extensions
extension AutoDisposeStateNotifierProviderExtension<
  N extends StateNotifier<S>,
  S
>
    on AutoDisposeStateNotifierProvider<N, S> {
  S read(WidgetRef ref) => ref.read(this);
  S watch(WidgetRef ref) => ref.watch(this);
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  R withNotifier<R>(WidgetRef ref, R Function(N notifier) fn) {
    return fn(ref.read(notifier));
  }

  Future<R> withNotifierAsync<R>(
    WidgetRef ref,
    Future<R> Function(N notifier) fn,
  ) {
    return fn(ref.read(notifier));
  }
}

// ============================================================================
// NOTIFIER PROVIDER EXTENSIONS (Riverpod 2.0+)
// ============================================================================

/// Extensions for NotifierProvider (synchronous Notifier-based providers)
extension NotifierProviderExtension<N extends Notifier<S>, S>
    on NotifierProvider<N, S> {
  /// Read the current state
  S read(WidgetRef ref) => ref.read(this);

  /// Watch the current state (causes rebuild on change)
  S watch(WidgetRef ref) => ref.watch(this);

  /// Get the notifier to call methods on it
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  /// Execute a function with the notifier
  R withNotifier<R>(WidgetRef ref, R Function(N notifier) fn) {
    return fn(ref.read(notifier));
  }
}

/// AutoDispose NotifierProvider extensions
extension AutoDisposeNotifierProviderExtension<
  N extends AutoDisposeNotifier<S>,
  S
>
    on AutoDisposeNotifierProvider<N, S> {
  S read(WidgetRef ref) => ref.read(this);
  S watch(WidgetRef ref) => ref.watch(this);
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  R withNotifier<R>(WidgetRef ref, R Function(N notifier) fn) {
    return fn(ref.read(notifier));
  }
}

// ============================================================================
// ASYNC NOTIFIER PROVIDER EXTENSIONS (Riverpod 2.0+)
// ============================================================================

/// Extensions for AsyncNotifierProvider (AsyncNotifier-based providers)
extension AsyncNotifierProviderExtension<N extends AsyncNotifier<S>, S>
    on AsyncNotifierProvider<N, S> {
  /// Read the current AsyncValue state
  AsyncValue<S> read(WidgetRef ref) => ref.read(this);

  /// Watch the current AsyncValue state (causes rebuild on change)
  AsyncValue<S> watch(WidgetRef ref) => ref.watch(this);

  /// Get the notifier to call methods on it
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  /// Execute an async function with the notifier
  Future<R> withNotifierAsync<R>(
    WidgetRef ref,
    Future<R> Function(N notifier) fn,
  ) {
    return fn(ref.read(notifier));
  }

  /// Check if the provider is currently loading
  bool isLoading(WidgetRef ref) => ref.read(this).isLoading;

  /// Check if the provider has an error
  bool hasError(WidgetRef ref) => ref.read(this).hasError;

  /// Check if the provider has data
  bool hasValue(WidgetRef ref) => ref.read(this).hasValue;

  /// Get the data value or null if not available
  S? valueOrNull(WidgetRef ref) => ref.read(this).valueOrNull;
}

/// AutoDispose AsyncNotifierProvider extensions
extension AutoDisposeAsyncNotifierProviderExtension<
  N extends AutoDisposeAsyncNotifier<S>,
  S
>
    on AutoDisposeAsyncNotifierProvider<N, S> {
  AsyncValue<S> read(WidgetRef ref) => ref.read(this);
  AsyncValue<S> watch(WidgetRef ref) => ref.watch(this);
  N getNotifier(WidgetRef ref) => ref.read(notifier);

  Future<R> withNotifierAsync<R>(
    WidgetRef ref,
    Future<R> Function(N notifier) fn,
  ) {
    return fn(ref.read(notifier));
  }

  bool isLoading(WidgetRef ref) => ref.read(this).isLoading;
  bool hasError(WidgetRef ref) => ref.read(this).hasError;
  bool hasValue(WidgetRef ref) => ref.read(this).hasValue;
  S? valueOrNull(WidgetRef ref) => ref.read(this).valueOrNull;
}

// ============================================================================
// FUTURE PROVIDER EXTENSIONS
// ============================================================================

/// Extensions for FutureProvider
extension FutureProviderExtension<T> on FutureProvider<T> {
  /// Read the AsyncValue
  AsyncValue<T> read(WidgetRef ref) => ref.read(this);

  /// Watch the AsyncValue (causes rebuild on change)
  AsyncValue<T> watch(WidgetRef ref) => ref.watch(this);

  /// Watch and return data only when available (null otherwise)
  T? watchData(WidgetRef ref) => ref.watch(this).valueOrNull;

  /// Check if loading
  bool isLoading(WidgetRef ref) => ref.read(this).isLoading;

  /// Check if has error
  bool hasError(WidgetRef ref) => ref.read(this).hasError;

  /// Check if has value
  bool hasValue(WidgetRef ref) => ref.read(this).hasValue;
}

/// AutoDispose FutureProvider extensions
extension AutoDisposeFutureProviderExtension<T>
    on AutoDisposeFutureProvider<T> {
  AsyncValue<T> read(WidgetRef ref) => ref.read(this);
  AsyncValue<T> watch(WidgetRef ref) => ref.watch(this);
  T? watchData(WidgetRef ref) => ref.watch(this).valueOrNull;
  bool isLoading(WidgetRef ref) => ref.read(this).isLoading;
  bool hasError(WidgetRef ref) => ref.read(this).hasError;
  bool hasValue(WidgetRef ref) => ref.read(this).hasValue;
}

// ============================================================================
// STREAM PROVIDER EXTENSIONS
// ============================================================================

/// Extensions for StreamProvider
extension StreamProviderExtension<T> on StreamProvider<T> {
  /// Read the AsyncValue
  AsyncValue<T> read(WidgetRef ref) => ref.read(this);

  /// Watch the AsyncValue (causes rebuild on change)
  AsyncValue<T> watch(WidgetRef ref) => ref.watch(this);

  /// Watch and return data only when available (null otherwise)
  T? watchData(WidgetRef ref) => ref.watch(this).valueOrNull;

  /// Render a widget based on stream state
  Widget watchStream(
    WidgetRef ref, {
    required Widget Function(T data) onData,
    Widget Function(Object error, StackTrace stackTrace)? onError,
    Widget Function()? onLoading,
  }) {
    final asyncValue = ref.watch(this);
    return asyncValue.when(
      data: onData,
      error: onError ?? (e, s) => Text('Error: $e'),
      loading:
          onLoading ??
          () => LoadingAnimationWidget.hexagonDots(
            color: ColorName.backgroundSecondary,
            size: 50.dp,
          ),
    );
  }
}

/// AutoDispose StreamProvider extensions
extension AutoDisposeStreamProviderExtension<T>
    on AutoDisposeStreamProvider<T> {
  AsyncValue<T> read(WidgetRef ref) => ref.read(this);
  AsyncValue<T> watch(WidgetRef ref) => ref.watch(this);
  T? watchData(WidgetRef ref) => ref.watch(this).valueOrNull;

  Widget watchStream(
    WidgetRef ref, {
    required Widget Function(T data) onData,
    Widget Function(Object error, StackTrace stackTrace)? onError,
    Widget Function()? onLoading,
  }) {
    final asyncValue = ref.watch(this);
    return asyncValue.when(
      data: onData,
      error: onError ?? (e, s) => Text('Error: $e'),
      loading:
          onLoading ??
          () => LoadingAnimationWidget.hexagonDots(
            color: ColorName.backgroundSecondary,
            size: 50.dp,
          ),
    );
  }
}

// ============================================================================
// REGULAR PROVIDER EXTENSIONS
// ============================================================================

/// Extensions for regular Provider
extension ProviderExtension<T> on Provider<T> {
  /// Read the value
  T read(WidgetRef ref) => ref.read(this);

  /// Watch the value (causes rebuild on change)
  T watch(WidgetRef ref) => ref.watch(this);
}

/// AutoDispose Provider extensions
extension AutoDisposeProviderExtension<T> on AutoDisposeProvider<T> {
  T read(WidgetRef ref) => ref.read(this);
  T watch(WidgetRef ref) => ref.watch(this);
}

// ============================================================================
// ASYNC VALUE EXTENSIONS
// ============================================================================

/// Enhanced AsyncValue extensions for better UI handling
extension AsyncValueExtension<T> on AsyncValue<T> {
  /// Render a widget based on async state with custom loading/error widgets
  Widget whenWidget({
    required Widget Function(T data) data,
    Widget Function(Object error, StackTrace stackTrace)? error,
    Widget Function()? loading,
  }) {
    return when(
      data: data,
      error: error ?? (e, s) => Text('Error: $e'),
      loading:
          loading ??
          () => LoadingAnimationWidget.hexagonDots(
            color: ColorName.backgroundSecondary,
            size: 50.dp,
          ),
    );
  }

  /// Build widget or return null if loading/error
  Widget? dataOrNull(Widget Function(T data) builder) {
    return whenOrNull(data: builder);
  }

  /// Execute a callback when data is available
  void onData(void Function(T data) callback) {
    whenData(callback);
  }

  /// Execute a callback when error occurs
  void onError(void Function(Object error, StackTrace stackTrace) callback) {
    whenOrNull(error: callback);
  }

  /// Map the data value to a different type
  AsyncValue<R> mapData<R>(R Function(T data) mapper) {
    return when(
      data: (data) => AsyncValue.data(mapper(data)),
      error: (error, stack) => AsyncValue.error(error, stack),
      loading: () => const AsyncValue.loading(),
    );
  }

  /// Check if we have valid data (not loading, not error)
  bool get isData => hasValue && !isLoading && !hasError;
}

// ============================================================================
// PROVIDER LIFECYCLE & CACHING EXTENSIONS
// ============================================================================

/// Extensions for provider invalidation and refresh (for WidgetRef)
extension ProviderLifecycleWidgetRefExtension<T> on ProviderBase<T> {
  /// Invalidate (reset) the provider
  void invalidate(WidgetRef ref) => ref.invalidate(this);

  /// Refresh the provider and return its new value
  T refresh(WidgetRef ref) => ref.refresh(this);
}

/// Extensions for provider invalidation and refresh (for Ref)
extension ProviderLifecycleRefExtension<T> on ProviderBase<T> {
  /// Invalidate (reset) the provider
  void invalidateRef(Ref ref) => ref.invalidate(this);

  /// Refresh the provider and return its new value
  T refreshRef(Ref ref) => ref.refresh(this);
}

/// AutoDispose caching helper for Ref
extension RefCacheExtension on Ref<Object?> {
  /// Keep the provider alive for a specific duration
  /// Usage: `ref.cacheFor(Duration(minutes: 5))`
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, link.close);
    onDispose(timer.cancel);
  }

  /// Keep alive until a condition is met
  void cacheUntil(bool Function() condition) {
    if (!condition()) {
      final link = keepAlive();
      // Check condition periodically
      Timer.periodic(const Duration(seconds: 1), (timer) {
        if (condition()) {
          timer.cancel();
          link.close();
        }
      });
    }
  }
}

// ============================================================================
// BATCH OPERATIONS
// ============================================================================

/// Batch operations on multiple providers
extension BatchOperations on WidgetRef {
  /// Invalidate multiple providers at once
  /// Usage: `ref.invalidateAll([provider1, provider2, provider3])`
  void invalidateAll(List<ProviderBase<Object?>> providers) {
    for (final provider in providers) {
      invalidate(provider);
    }
  }

  /// Refresh multiple providers at once and return their values
  /// Usage: `final values = ref.refreshAll([provider1, provider2, provider3])`
  List<Object?> refreshAll(List<ProviderBase<Object?>> providers) {
    return providers.map((provider) => refresh(provider)).toList();
  }
}

// ============================================================================
// COMMON PATTERNS
// ============================================================================

/// Helper for reading dependencies
extension ProviderDependencyExtension on Ref {
  /// Read a dependency provider
  T dependOn<T>(ProviderBase<T> provider) => read(provider);

  /// Watch a dependency provider
  T watchDependency<T>(ProviderListenable<T> provider) => watch(provider);
}
