import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/features/capture/capture_session.dart';

class DesktopCapturePage extends ConsumerWidget {
  const DesktopCapturePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    final colors = context.palette;
    final specs = <(String, String)>[
      ('a4', l10n.desktopSpecA4),
      ('id-card', l10n.desktopSpecId),
      ('blue', l10n.desktopSpecPlate),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 36, 36, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.desktopChoose,
            style: AppText.chinese(size: 28, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.desktopSubtitle,
            style: AppText.chinese(size: 14, color: colors.muted),
          ),
          const SizedBox(height: 43),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(
                  child: CaptureSession(
                    allowCamera: false,
                    showTemplates: false,
                  ),
                ),
                const SizedBox(width: 28),
                SizedBox(
                  width: 276,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.frameSpec,
                            style: AppText.chinese(
                              size: 16,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 28),
                          for (final spec in specs) ...[
                            _SpecRow(
                              label: spec.$2,
                              selected: state.frameId == spec.$1,
                              onTap: () => actions.selectFrame(spec.$1),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Material(
      color: selected ? colors.surfaceSelected : colors.surfaceSubtle,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 48,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                label,
                style: AppText.chinese(
                  size: 14,
                  weight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? colors.action : colors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}