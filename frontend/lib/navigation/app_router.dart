import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_scaffold.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/assets_screen.dart';
import '../screens/copilot_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/asset_details_screen.dart';
import '../screens/risk_analysis_screen.dart';
import '../screens/report_details_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const DashboardScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/assets',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const AssetsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final assetId = state.pathParameters['id']!;
                  return AssetDetailsScreen(assetId: assetId);
                },
              )
            ]
          ),
          GoRoute(
            path: '/copilot',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const CopilotScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const ReportsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final reportId = state.pathParameters['id']!;
                  return ReportDetailsScreen(reportId: reportId);
                },
              )
            ]
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const SettingsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/risk-analysis/:id',
        builder: (context, state) {
          final assetId = state.pathParameters['id']!;
          return RiskAnalysisScreen(assetId: assetId);
        }
      )
    ],
  );
});
