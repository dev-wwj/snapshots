import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/domain/capture/template_slots.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/features/record/delete_record_dialog.dart';
import 'package:snapshots/presentation/features/library/library_page.dart';
import 'package:snapshots/presentation/features/library/library_split.dart';
import 'package:snapshots/presentation/shell/app_shell.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/duo_hinge.dart';
import 'package:snapshots/presentation/shell/duo_top_nav.dart';
import 'package:snapshots/presentation/shell/tablet_content_frame.dart';
import 'package:snapshots/presentation/shared/design_system/flow_header.dart';
import 'package:snapshots/presentation/shared/media/media_image_preview.dart';
import 'package:snapshots/presentation/shared/media/media_share_sheet.dart';
import 'package:snapshots/presentation/shared/design_system/privacy_notice.dart';
import 'package:snapshots/presentation/shared/media/read_only_field.dart';
import 'package:snapshots/presentation/shared/records/record_tile.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_button.dart';

class RecordDetailPage extends ConsumerStatefulWidget {
  const RecordDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<RecordDetailPage> createState() => _RecordDetailPageState();
}

class _RecordDetailPageState extends ConsumerState<RecordDetailPage> {
  bool? _detailMask;

  bool _maskSensitive(bool maskByDefault) => _detailMask ?? maskByDefault;

  Future<void> _copyAll(SnapshotRecord record, bool mask) async {
    final l10n = context.l10n;
    final text = joinedRecordText(record, l10n, mask: mask);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.copied)));
  }

  bool _showsMaskToggle(SnapshotRecord record) {
    return record.group == FrameGroup.certificate;
  }

  List<RecordField> _orderedFields(SnapshotRecord record) {
    final active = record.activeFields;
    final frameId = record.frameId;
    if (frameId == null) return active;
    final order = detailFieldOrder(frameId, active);
    if (order.isEmpty) return active;
    final byKey = {for (final f in active) f.key: f};
    final ordered = [
      for (final key in order)
        byKey[key] ??
            RecordField(key: key, plain: '', value: FieldValue.unrecognized),
    ];
    for (final field in active) {
      if (!order.contains(field.key)) ordered.add(field);
    }
    return ordered;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    final record = state.recordById(widget.id);
    if (record == null) {
      return _tabletShell(
        context,
        Scaffold(
          body: SafeArea(
            child: Center(
              child: Text(
                l10n.recordMissing,
                style: AppText.chinese(size: 15, color: context.palette.muted),
              ),
            ),
          ),
        ),
      );
    }
    final mask = _maskSensitive(state.maskByDefault);
    final showsOcr = record.group?.supportsOcr ?? true;
    final cropPath = actions.mediaPathFor(record, crop: true);
    final hasCrop = cropPath != null && File(cropPath).existsSync();
    final maskToggle = _showsMaskToggle(record);
    return _tabletShell(
      context,
      Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              FlowHeader(
                title: l10n.recordTypeLabel(
                  record,
                  customRatios: state.customRatios,
                ),
                onBack: () => context.pop(),
                trailingIcon: maskToggle ? (mask ? 'eye_off' : 'eye') : null,
                trailingTooltip: l10n.masked,
                onTrailing: maskToggle
                    ? () => setState(() => _detailMask = !mask)
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  children: [
                    RecordTile(
                      record: record,
                      customRatios: state.customRatios,
                      masked: mask,
                      onTap: () {},
                      tappable: false,
                      onImageTap: hasCrop
                          ? () => MediaImagePreview.show(
                              context,
                              imagePath: cropPath,
                              text: joinedRecordText(record, l10n, mask: mask),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    if (showsOcr)
                      for (final field in _orderedFields(record)) ...[
                        ReadOnlyField(
                          label: l10n.fieldLabel(field.key),
                          value: fieldText(field, l10n, mask: mask),
                          horizontalScroll:
                              field.key == FieldKey.recognizedText,
                          wrap: field.key == FieldKey.address,
                          onTap: () => context.push(
                            '/records/${widget.id}/fields/${field.key.name}',
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    const SizedBox(height: 12),
                    if (showsOcr)
                      Row(
                        children: [
                          Expanded(
                            child: SspButton(
                              label: l10n.copy,
                              kind: SspButtonKind.secondary,
                              height: 48,
                              onPressed: () => _copyAll(record, mask),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SspButton(
                              label: l10n.shareImage,
                              kind: SspButtonKind.primary,
                              height: 48,
                              onPressed: () => MediaShareSheet.show(
                                context,
                                imagePath: hasCrop ? cropPath : null,
                                text: joinedRecordText(
                                  record,
                                  l10n,
                                  mask: mask,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      SspButton(
                        label: l10n.shareImage,
                        kind: SspButtonKind.primary,
                        height: 48,
                        onPressed: () => MediaShareSheet.show(
                          context,
                          imagePath: hasCrop ? cropPath : null,
                        ),
                      ),
                    const SizedBox(height: 8),
                    SspButton(
                      label: l10n.deleteRecord,
                      kind: SspButtonKind.warning,
                      height: 48,
                      onPressed: () async {
                        final ok = await confirmDeleteRecord(context);
                        if (!ok || !context.mounted) return;
                        await actions.deleteRecord(widget.id);
                        if (!context.mounted) return;
                        context.pop();
                      },
                    ),
                    const SizedBox(height: 12),
                    PrivacyNotice(l10n.recordsStayLocal),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabletShell(BuildContext context, Widget detail) {
    if (AppFormFactorScope.of(context) == AppFormFactor.duoInner) {
      return DuoHinge(
        left: Column(
          children: [
            DuoTopNav(location: '/records/${widget.id}'),
            Expanded(child: detail),
          ],
        ),
        right: const SizedBox.expand(),
      );
    }
    final framed = TabletContentFrame(child: detail);
    if (AppFormFactorScope.of(context) != AppFormFactor.tablet) return framed;
    return AppShell(
      location: '/records/${widget.id}',
      child: LibrarySplit(
        list: const LibraryPage(embedded: true),
        detail: framed,
      ),
    );
  }
}
