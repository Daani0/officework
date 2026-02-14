// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// // Theme Provider
// final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

// // App State Provider
// final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
//   return AppStateNotifier();
// });

// class AppState {
//   final bool isLoading;
//   final String? error;
//   final bool isAuthenticated;
  
//   AppState({
//     this.isLoading = false,
//     this.error,
//     this.isAuthenticated = false,
//   });
  
//   AppState copyWith({
//     bool? isLoading,
//     String? error,
//     bool? isAuthenticated,
//   }) {
//     return AppState(
//       isLoading: isLoading ?? this.isLoading,
//       error: error ?? this.error,
//       isAuthenticated: isAuthenticated ?? this.isAuthenticated,
//     );
//   }
// }

// class AppStateNotifier extends StateNotifier<AppState> {
//   AppStateNotifier() : super(AppState());
  
//   void setLoading(bool loading) {
//     state = state.copyWith(isLoading: loading);
//   }
  
//   void setError(String? error) {
//     state = state.copyWith(error: error);
//   }
  
//   void setAuthenticated(bool authenticated) {
//     state = state.copyWith(isAuthenticated: authenticated);
//   }
  
//   void clearError() {
//     state = state.copyWith(error: null);
//   }
// }
