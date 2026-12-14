import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/domain/capture/capture_country.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon_button.dart';

class FrameCatalogPage extends ConsumerStatefulWidget {
  const FrameCatalogPage({super.key});

  @override
  ConsumerState<FrameCatalogPage> createState() => _FrameCatalogPageState();
}

class _FrameCatalogPageState extends ConsumerState<FrameCatalogPage> {
  Set<FrameGroup>? _open;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _open ??= {ref.read(recordStoreProvider).currentFrame.group};
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.palette.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Row(
                children: [
                  SspIconButton(
                    icon: 'chevron_left',
                    onPressed: () => context.pop(),
                    tooltip: l10n.back,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.allFrames,
                      style: AppText.chinese(size: 22, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.allFramesHint,
                style: AppText.chinese(size: 12, color: context.palette.muted),
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                itemCount: state.groupOrder.length,
                onReorderItem: actions.reorderGroups,
                itemBuilder: (context, index) {
                  final group = state.groupOrder[index];
                  final open = _open!.contains(group);
                  final frames = state.framesFor(group);
                  return Container(
                    key: ValueKey(group),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: context.palette.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.only(
                            left: 8,
                            right: 8,
                          ),
                          leading: ReorderableDragStartListener(
                            index: index,
                            child: const SspIcon(
                              'ellipsis',
                              size: 18,
                              tone: IconTone.muted,
                            ),
                          ),
                          title: Text(
                            l10n.groupLabel(group),
                            style: AppText.chinese(
                              size: 16,
                              weight: FontWeight.w700,
                            ),
                          ),
                          trailing: Icon(
                            open ? Icons.expand_less : Icons.expand_more,
                            color: context.palette.muted,
                          ),
                          onTap: () {
                            setState(() {
                              if (open) {
                                _open!.remove(group);
                              } else {
                                _open!.add(group);
                              }
                            });
                          },
                        ),
                        if (open)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final frame in frames)
                                  _FrameCell(
                                    label: l10n.frameLabel(frame),
                                    selected: frame.id == state.frameId,
                                    isDefault:
                                        frame.id ==
                                            defaultFrameFor(
                                              group,
                                              state.captureCountry,
                                            ),
                                    defaultLabel: l10n.defaultBadge,
                                    aspect: frame.aspect,
                                    onTap: () {
                                      actions.selectFrame(frame.id);
                                      context.pop();
                                    },
                                  ),
                                if (group == FrameGroup.custom)
                                  _FrameCell(
                                    label: l10n.addRatio,
                                    selected: false,
                                    isDefault: false,
                                    defaultLabel: '',
                                    aspect: 1,
                                    onTap: () => _addRatio(context, actions),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addRatio(BuildContext context, RecordStore actions) async {
    final l10n = context.l10n;
    final name = TextEditingController();
    final width = TextEditingController(text: '3');
    final height = TextEditingController(text: '4');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addRatio,
                style: AppText.chinese(size: 18, weight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: l10n.ratioName),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: width,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.ratioWidth),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: height,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.ratioHeight),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.saveRatio),
              ),
            ],
          ),
        );
      },
    );
    final parsedWidth = double.tryParse(width.text.trim());
    final parsedHeight = double.tryParse(height.text.trim());
    final label = name.text.trim();
    name.dispose();
    width.dispose();
    height.dispose();
    if (saved != true || !context.mounted) return;
    if (label.isEmpty || parsedWidth == null || parsedHeight == null) return;
    if (parsedWidth <= 0 || parsedHeight <= 0) return;
    actions.addCustomRatio(
      name: label,
      width: parsedWidth,
      height: parsedHeight,
    );
    context.pop();
  }
}

class _FrameCell extends StatelessWidget {
  const _FrameCell({
    required this.label,
    required this.selected,
    required this.isDefault,
    required this.defaultLabel,
    required this.aspect,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDefault;
  final String defaultLabel;
  final double aspect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final wide = aspect >= 1;
    final preview = wide ? Size(72, 72 / aspect) : Size(72 * aspect, 72);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? context.palette.surfaceSelected
                    : context.palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: preview.width,
                height: preview.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: selected
                        ? context.palette.action
                        : context.palette.muted,
                    width: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.chinese(
                size: 12,
                weight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? context.palette.action : context.palette.ink,
              ),
            ),
            if (isDefault)
              Text(
                defaultLabel,
                style: AppText.chinese(
                  size: 10,
                  color: context.palette.tertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
