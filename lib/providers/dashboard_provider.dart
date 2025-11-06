import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Define the "shape" of our state
// For now, it just holds the hours. We can add streaks, email, etc., later.
class DashboardState {
  final double totalHours;

  DashboardState({required this.totalHours});
}

// 2. Create the "Notifier" - a class that can change the state
class DashboardNotifier extends StateNotifier<DashboardState> {
  // 3. Set the initial state (our old mock data)
  DashboardNotifier() : super(DashboardState(totalHours: 150.5));

  // 4. Create a function to update the state
  void logHours(double hours) {
    // This creates a new state, triggering all listeners (like the dashboard)
    state = DashboardState(totalHours: state.totalHours + hours);
  }
}

// 5. Create the global provider that our UI will use
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});