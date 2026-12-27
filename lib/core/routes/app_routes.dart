import 'package:flutter/material.dart';

import '../../features/analytics/analytics_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/budgets/budgets_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/notifications/notification_settings_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/receipt_scanner/scan_receipt_screen.dart';
import '../../features/recurring/recurring_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import '../../features/wallets/wallets_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const wallets = '/wallets';
  static const recurring = '/recurring';
  static const settings = '/settings';
  static const scan = '/scan';
  static const budgets = '/budgets';
  static const analytics = '/analytics';
  static const transactions = '/transactions';

  static Map<String, WidgetBuilder> get table => {
        splash: (_) => const SplashScreen(),
        login: (_) => const LoginScreen(),
        home: (_) => const HomeScreen(),
        profile: (_) => const ProfileScreen(),
        notifications: (_) => const NotificationSettingsScreen(),
        wallets: (_) => const WalletsScreen(),
        recurring: (_) => const RecurringScreen(),
        settings: (_) => const SettingsScreen(),
        scan: (_) => const ScanReceiptScreen(),
        budgets: (_) => const BudgetsScreen(),
        analytics: (_) => const AnalyticsScreen(),
        transactions: (_) => const TransactionsScreen(),
      };
}
