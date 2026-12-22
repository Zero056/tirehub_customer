import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth/session.dart';
import 'core/config/app_config.dart';
import 'core/config/server_address.dart';
import 'core/config/server_scope.dart';
import 'core/widgets/maintenance_gate.dart';
import 'core/l10n_ext/locale_controller.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/services/data/services_repository.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServerAddress.load();
  runApp(const ServerScope(child: TireHubApp()));
}

class TireHubApp extends ConsumerWidget {
  const TireHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Register for push once a user is signed in.
    ref.listen(sessionProvider, (prev, next) {
      if (prev?.value == null && next.value != null) {
        ref.invalidate(appConfigProvider); // first loaded before sign-in, when the server may refuse it
        // Never show the previous account's data.
        ref.invalidate(ordersProvider);
        ref.invalidate(orderDetailProvider);
        ref.invalidate(profileProvider);
        ref.invalidate(addressesProvider);
        ref.invalidate(notificationsProvider);
        ref.invalidate(servicesListProvider);
        ref.read(pushServiceProvider).init(app: 'Customer', language: ref.read(localeProvider)?.languageCode ?? 'en');
      }
    });
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c)!.appTitle,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MaintenanceGate(child: child ?? const SizedBox()),
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales, // en (LTR) + ar (RTL, automatic)
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
