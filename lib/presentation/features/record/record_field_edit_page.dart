import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/flow_header.dart';

class RecordFieldEditPage extends ConsumerStatefulWidget {
  const RecordFieldEditPage({
    super.key,
    required this.recordId,
    required this.fieldKey,
  });

  final String recordId;
  final FieldKey fieldKey;

  @override
  ConsumerState<RecordFieldEditPage> createState() =>
      _RecordFieldEditPageState();
}

class _RecordFieldEditPageState extends ConsumerState<RecordFieldEditPage> {
  late final TextEditingController _controller;
  String _initial = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final record =
        ref.read(recordStoreProvider).recordById(widget.recordId);
    final field = record?.activeFields
        .where((f) => f.key == widget.fieldKey)
        .firstOrNull;
    _initial = field?.plain ?? '';
    _controller = TextEditingController(text: _initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _persistIfNeeded() async {
    if (_saving) return;
    final text = _controller.text;
    if (text == _initial) return;
    _saving = true;
    await ref.read(recordStoreProvider.notifier).updateRecordField(
          recordId: widget.recordId,
          key: widget.fieldKey,
          plain: text,
        );
    _initial = text;
    _saving = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    final title = l10n.fieldLabel(widget.fieldKey);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _persistIfNeeded();
        if (context.mounted) context.pop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FlowHeader(
                title: title,
                onBack: () async {
                  await _persistIfNeeded();
                  if (context.mounted) context.pop();
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        maxLines: null,
                        style: AppText.chinese(size: 15, color: colors.ink),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}