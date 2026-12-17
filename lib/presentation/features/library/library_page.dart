import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/features/record/delete_record_dialog.dart';
import 'package:snapshots/presentation/features/library/library_group_button.dart';
import 'package:snapshots/presentation/features/library/library_split.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/duo_hinge.dart';
import 'package:snapshots/presentation/shell/duo_top_nav.dart';
import 'package:snapshots/presentation/features/library/record_group_header.dart';
import 'package:snapshots/presentation/features/library/record_groups.dart';
import 'package:snapshots/presentation/shared/design_system/overview_header.dart';
import 'package:snapshots/presentation/shared/design_system/privacy_notice.dart';
import 'package:snapshots/presentation/shared/design_system/search_field.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_button.dart';
import 'package:snapshots/presentation/shared/records/record_tile.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, this.embedded = false});

  /// List pane inside [LibrarySplit]. Skips wrapping another split.
  final bool embedded;

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _collapsed = <String>{};

  Future<void> _confirmDelete(String id) async {
    final ok = await confirmDeleteRecord(context);
    if (!ok || !mounted) return;
    await ref.read(recordStoreProvider.notifier).deleteRecord(id);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    final records = visibleRecords(state, l10n);
    final sections = groupRecords(
      records: records,
      grouping: state.libraryGrouping,
      l10n: l10n,
      customRatios: state.customRatios,
    );
    final list = Column(
      children: [
        OverviewHeader(
          title: l10n.libraryTitle,
          subtitle: l10n.librarySubtitle(state.records.length),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              widget.embedded ? 16 : 24,
              8,
              widget.embedded ? 16 : 24,
              24,
            ),
            children: [
              SearchField(onChanged: actions.setQuery),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    l10n.recentRecords,
                    style: AppText.chinese(
                      size: 12,
                      color: context.palette.muted,
                    ),
                  ),
                  const Spacer(),
                  LibraryGroupButton(
                    grouping: state.libraryGrouping,
                    onSelected: (value) {
                      if (value == state.libraryGrouping) return;
                      setState(_collapsed.clear);
                      actions.setLibraryGrouping(value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (records.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      l10n.noMatches,
                      style: AppText.chinese(
                        size: 13,
                        color: context.palette.muted,
                      ),
                    ),
                  ),
                )
              else
                for (final section in sections) ...[
                  RecordGroupHeader(
                    title: section.title,
                    expanded: !_collapsed.contains(section.id),
                    onTap: () {
                      setState(() {
                        if (!_collapsed.add(section.id)) {
                          _collapsed.remove(section.id);
                        }
                      });
                    },
                  ),
                  if (!_collapsed.contains(section.id))
                    for (final record in section.records) ...[
                      const SizedBox(height: 4),
                      RecordTile(
                        record: record,
                        customRatios: state.customRatios,
                        masked: state.maskByDefault,
                        onTap: () => context.push('/records/${record.id}'),
                        onLongPress: () => _confirmDelete(record.id),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              const SizedBox(height: 8),
              SspButton(
                label: l10n.captureNew,
                kind: SspButtonKind.primary,
                height: 48,
                onPressed: () => context.go('/capture'),
              ),
              const SizedBox(height: 14),
              PrivacyNotice(l10n.recordsStayLocal),
            ],
          ),
        ),
      ],
    );
    final factor = AppFormFactorScope.of(context);
    if (!widget.embedded && factor == AppFormFactor.duoInner) {
      return DuoHinge(
        left: Column(
          children: [
            DuoTopNav(location: GoRouterState.of(context).uri.path),
            Expanded(child: list),
          ],
        ),
        right: ColoredBox(
          color: context.palette.canvas,
          child: Center(
            child: Text(
              l10n.librarySubtitle(state.records.length),
              style: AppText.chinese(size: 14, color: context.palette.muted),
            ),
          ),
        ),
      );
    }
    if (!widget.embedded && factor == AppFormFactor.tablet) {
      return LibrarySplit(
        list: list,
        detail: ColoredBox(
          color: context.palette.surface,
          child: Center(
            child: Text(
              l10n.librarySubtitle(state.records.length),
              style: AppText.chinese(size: 14, color: context.palette.muted),
            ),
          ),
        ),
      );
    }
    return list;
  }
}
