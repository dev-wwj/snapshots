import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/domain/record/record_models.dart';

import '../../presentation/features/capture/capture_page.dart';
import '../../presentation/features/capture/desktop_capture_page.dart';
import '../../presentation/features/frames/frame_catalog_page.dart';
import '../../presentation/features/library/library_page.dart';
import '../../presentation/features/record/record_detail_page.dart';
import '../../presentation/features/record/record_field_edit_page.dart';
import '../../presentation/features/settings/settings_page.dart';

import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/app_shell.dart';

import 'app_services_provider.dart';
import 'record_store_provider.dart';

part 'router_provider.g.dart';

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  final desktop = ref.watch(appDesktopProvider);
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(recordStoreProvider, (_, _) {
    refresh.value++;
  });

  final flow = <RouteBase>[
    GoRoute(
      path: '/result',
      redirect: (context, state) {
        final id = ref.read(recordStoreProvider).pendingResult?.id;
        if (id != null) return '/records/$id';
        return '/library';
      },
    ),
    GoRoute(
      path: '/records/:id',
      builder: (context, state) =>
          RecordDetailPage(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/records/:id/fields/:fieldKey',
      builder: (context, state) {
        final fieldKey = FieldKey.values.byName(
          state.pathParameters['fieldKey']!,
        );
        return RecordFieldEditPage(
          recordId: state.pathParameters['id']!,
          fieldKey: fieldKey,
        );
      },
    ),
  ];

  return GoRouter(
    refreshListenable: refresh,
    initialLocation: '/capture',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: '/capture',
            builder: (context, state) =>
                AppFormFactorScope.of(context) == AppFormFactor.desktop
                ? const DesktopCapturePage()
                : const CapturePage(),
          ),
          GoRoute(
            path: '/library',
            builder: (context, state) => const LibraryPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          if (desktop) ...flow,
        ],
      ),
      GoRoute(
        path: '/frames',
        builder: (context, state) => const FrameCatalogPage(),
      ),
      if (!desktop) ...flow,
    ],
  );
}
