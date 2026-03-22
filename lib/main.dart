import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/storage/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/splash_page.dart';
import 'features/settings/data/settings_repository.dart';
import 'shared/navigation/app_router.dart';
import 'features/dashboard/presentation/home_themes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: FinasApp()));
}

class FinasApp extends ConsumerStatefulWidget {
  const FinasApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  ConsumerState<FinasApp> createState() => _FinasAppState();
}

class _FinasAppState extends ConsumerState<FinasApp> {
  late bool _showSplash;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.showSplash;
    _router = AppRouter.router();
    if (_showSplash) {
      Future.delayed(const Duration(seconds: 5), () {
        if (!mounted) return;
        setState(() => _showSplash = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final themes = homeThemes(context);
    final selectedScheme = themes
        .firstWhere(
          (theme) => theme.id == settings.homeThemeId,
          orElse: () => themes.first,
        )
        .scheme;
    final resolvedTheme = AppTheme.fromScheme(selectedScheme);
    return MaterialApp.router(
      title: 'Finas',
      theme: resolvedTheme,
      darkTheme: resolvedTheme,
      themeMode: ThemeMode.light,
      themeAnimationDuration: const Duration(milliseconds: 900),
      themeAnimationCurve: Curves.easeInOutCubic,
      routerConfig: _router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
      ],
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            if (_showSplash)
              const Positioned.fill(
                child: AbsorbPointer(
                  child: SplashPage(),
                ),
              ),
          ],
        );
      },
    );
  }
}
