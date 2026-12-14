import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers/app_services_provider.dart';
import '../application/providers/record_store_provider.dart';
import '../application/providers/router_provider.dart';
import '../application/record_store_state_ui.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class _SystemLocaleBinder extends ConsumerStatefulWidget {
  const _SystemLocaleBinder({required this.child});

  final Widget child;

  @override
  ConsumerState<_SystemLocaleBinder> createState() => _SystemLocaleBinderState();
}

class _SystemLocaleBinderState extends ConsumerState<_SystemLocaleBinder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final locale = locales?.isNotEmpty == true
        ? locales!.first
        : PlatformDispatcher.instance.locale;
    ref.read(recordStoreProvider.notifier).setSystemLocale(locale);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class SnapshotsApp extends ConsumerWidget {
  const SnapshotsApp({super.key, this.locale, this.desktop});

  /// Forces a locale. Tests use this so they do not follow the host language.
  final Locale? locale;

  /// Forces the desktop shell. Tests use this so they do not follow the host OS.
  final bool? desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (desktop != null) {
      return ProviderScope(
        overrides: [appDesktopProvider.overrideWithValue(desktop!)],
        child: Consumer(
          builder: (context, ref, _) => _appBody(ref, desktop!),
        ),
      );
    }
    final bool effectiveDesktop = ref.watch(appDesktopProvider);
    return _appBody(ref, effectiveDesktop);
  }

  Widget _appBody(WidgetRef ref, bool effectiveDesktop) {
    final router = ref.watch(goRouterProvider);
    final store = ref.watch(recordStoreProvider);
    return _SystemLocaleBinder(
      child: MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale ?? store.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(AppPalette.light),
      darkTheme: buildAppTheme(AppPalette.dark),
      themeMode: store.themeMode,
      routerConfig: router,
      builder: (context, child) {
        final palette = context.palette;
        final media = MediaQuery.sizeOf(context);
        final columnWidth = effectiveDesktop
            ? media.width
            : (media.width > 390 ? 390.0 : media.width);
        return DesktopScope(
          enabled: effectiveDesktop,
          child: ColoredBox(
            color: palette.frame,
            child: Center(
              child: SizedBox(
                width: columnWidth,
                height: media.height,
                child: ColoredBox(
                  color: palette.canvas,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
      },
      ),
    );
  }
}

class DesktopScope extends InheritedWidget {
  const DesktopScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DesktopScope>();
    return scope?.enabled ?? false;
  }

  @override
  bool updateShouldNotify(DesktopScope oldWidget) =>
      enabled != oldWidget.enabled;
}