import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:snapshots/domain/capture/capture_country.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/store/record_store_state.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class FrameTabs extends ConsumerWidget {
  const FrameTabs({
    super.key,
    required this.onOpenCatalog,
  });

  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    final current = state.currentFrame;
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.tabGroups.length,
              separatorBuilder: (_, _) => const SizedBox(width: 4),
              itemBuilder: (context, index) {
                final group = state.tabGroups[index];
                final selected = group == current.group;
                final childId =
                    state.selectedByGroup[group] ?? defaultFrameId[group]!;
                final child = state
                    .framesFor(group)
                    .where((frame) => frame.id == childId);
                final frame = child.isEmpty
                    ? state.framesFor(group).first
                    : child.first;
                return _Tab(
                  group: l10n.groupLabel(group),
                  child: l10n.frameLabel(frame),
                  selected: selected,
                  onTap: (anchor) {
                    if (!selected) {
                      actions.selectGroup(group);
                      return;
                    }
                    _openChildren(context, state, actions, group, anchor);
                  },
                );
              },
            ),
          ),
          IconButton(
            tooltip: l10n.allFrames,
            onPressed: onOpenCatalog,
            icon: const SspIcon('grid', size: 22, tone: IconTone.action),
          ),
        ],
      ),
    );
  }

  Future<void> _openChildren(
    BuildContext context,
    RecordStoreState state,
    RecordStore actions,
    FrameGroup group,
    Rect anchor,
  ) async {
    final l10n = context.l10n;
    final frames = state.framesFor(group);
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(anchor, Offset.zero & overlay.size),
      color: context.palette.surface,
      items: [
        for (final frame in frames)
          PopupMenuItem(
            value: frame.id,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.frameLabel(frame),
                    style: AppText.chinese(
                      size: 14,
                      weight: frame.id == state.frameId
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: frame.id == state.frameId
                          ? context.palette.action
                          : context.palette.ink,
                    ),
                  ),
                ),
                if (frame.id == defaultFrameFor(group, state.captureCountry))
                  Text(
                    l10n.defaultBadge,
                    style: AppText.chinese(
                      size: 11,
                      color: context.palette.tertiary,
                    ),
                  ),
              ],
            ),
          ),
        if (group == FrameGroup.custom)
          PopupMenuItem(
            value: '__add__',
            child: Text(
              l10n.addRatio,
              style: AppText.chinese(size: 14, color: context.palette.action),
            ),
          ),
      ],
    );
    if (selected == null || !context.mounted) return;
    if (selected == '__add__') {
      onOpenCatalog();
      return;
    }
    actions.selectFrame(selected);
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.group,
    required this.child,
    required this.selected,
    required this.onTap,
  });

  final String group;
  final String child;
  final bool selected;
  final ValueChanged<Rect> onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.palette.action : context.palette.muted;
    return GestureDetector(
      onTap: () {
        final box = context.findRenderObject()! as RenderBox;
        onTap(box.localToGlobal(Offset.zero) & box.size);
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              group,
              style: AppText.chinese(
                size: 14,
                weight: selected ? FontWeight.w700 : FontWeight.w400,
                color: color,
              ),
            ),
            Text(
              child,
              style: AppText.chinese(size: 11, color: context.palette.tertiary),
            ),
            const SizedBox(height: 4),
            Container(
              width: 26,
              height: 2,
              color: selected ? context.palette.action : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}