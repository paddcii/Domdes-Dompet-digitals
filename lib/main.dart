import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/routes/app_routes.dart';
import 'core/state/account_provider.dart';
import 'core/state/auth_provider.dart';
import 'core/state/notification_prefs.dart';
import 'core/state/finance_provider.dart';
import 'core/state/locale_provider.dart';
import 'core/state/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/lock_gate.dart';
import 'l10n/app_l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final themeProvider = ThemeProvider();
  await themeProvider.init();
  final localeProvider = LocaleProvider();
  await localeProvider.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => FinanceProvider()..init()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => AccountProvider()..init()),
        ChangeNotifierProvider(create: (_) => NotificationPrefs()..init()),
      ],
      child: const DompetkuApp(),
    ),
  );
}

class DompetkuApp extends StatelessWidget {
  const DompetkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeProvider>().mode,
      locale: context.watch<LocaleProvider>().locale,
      supportedLocales: AppL10n.supportedLocales,
      localeResolutionCallback: (device, supported) => AppL10n.resolve(device, supported),
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => LockGate(child: child ?? const SizedBox.shrink()),
      routes: AppRoutes.table,
      initialRoute: AppRoutes.splash,
    );
  }
}
