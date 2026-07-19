
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/expense_list/screens/expense_list_screen.dart';
import '../../features/expense_form/screens/expense_form_screen.dart';
import '../../features/spending_insights/screens/insights_screen.dart';

import 'main_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const ExpenseListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/add',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final startScan = extra?['startScan'] as bool? ?? false;
                  final directToCamera = extra?['directToCamera'] as bool? ?? false;
                  final expenseId = state.uri.queryParameters['id'];
                  return ExpenseFormScreen(
                    startScan: startScan, 
                    expenseId: expenseId,
                    directToCamera: directToCamera,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/edit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return ExpenseFormScreen(expenseId: id);
        },
      ),
    ],
  );
});
