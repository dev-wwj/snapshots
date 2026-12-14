import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:snapshots/l10n/app_localizations.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class ReadOnlyField extends StatefulWidget {
  const ReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.horizontalScroll = false,
    this.wrap = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String? trailing;
  final bool horizontalScroll;
  final bool wrap;
  final VoidCallback? onTap;

  @override
  State<ReadOnlyField> createState() => _ReadOnlyFieldState();
}

class _ReadOnlyFieldState extends State<ReadOnlyField> {
  bool _selecting = false;

  Future<void> _copyValue(AppLocalizations l10n) async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.copiedLine)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = context.palette.ink;
    final valueStyle = AppText.chinese(size: 15, color: ink);

    Widget value;
    if (_selecting) {
      value = SelectableText(
        widget.value,
        style: valueStyle,
        autofocus: true,
        scrollPhysics: widget.horizontalScroll
            ? const ClampingScrollPhysics()
            : null,
        maxLines: widget.horizontalScroll ? 1 : null,
        contextMenuBuilder: (ctx, state) => _selectionToolbar(ctx, state, l10n),
        selectionControls: _FieldTextSelectionControls(l10n),
        onSelectionChanged: (selection, cause) {
          if (selection.isCollapsed &&
              cause == SelectionChangedCause.tap &&
              mounted) {
            setState(() => _selecting = false);
          }
        },
      );
      if (widget.horizontalScroll) {
        value = ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: true,
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: value,
          ),
        );
      }
    } else {
      value = GestureDetector(
        onLongPress: () => setState(() => _selecting = true),
        behavior: HitTestBehavior.opaque,
        child: widget.horizontalScroll
            ? ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: true,
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    widget.value,
                    softWrap: false,
                    style: valueStyle,
                  ),
                ),
              )
            : Text(
                widget.value,
                maxLines: widget.wrap ? null : 2,
                overflow: widget.wrap ? TextOverflow.visible : TextOverflow.ellipsis,
                style: valueStyle,
              ),
      );
    }

    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: widget.onTap,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.chinese(
                        size: 11,
                        color: context.palette.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    value,
                  ],
                ),
              ),
            ),
            if (widget.trailing != null) ...[
              Flexible(
                child: Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.palette.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.trailing!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.chinese(
                      size: 10,
                      color: context.palette.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (widget.value.trim().isNotEmpty) ...[
              const SizedBox(width: 8),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                tooltip: l10n.copy,
                onPressed: () => _copyValue(l10n),
                icon: const SspIcon('copy', size: 16, tone: IconTone.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _selectionToolbar(
  BuildContext context,
  EditableTextState editableTextState,
  AppLocalizations l10n,
) {
  final text = editableTextState.textEditingValue.text;
  final sel = editableTextState.textEditingValue.selection;
  final allSelected =
      sel.isValid && sel.start == 0 && sel.end == text.length && text.isNotEmpty;

  final items = <ContextMenuButtonItem>[
    ContextMenuButtonItem(
      onPressed: () {
        final slice = sel.textInside(text);
        if (slice.isNotEmpty) {
          Clipboard.setData(ClipboardData(text: slice));
        }
        ContextMenuController.removeAny();
        editableTextState.hideToolbar();
      },
      label: l10n.copy,
    ),
    if (!allSelected)
      ContextMenuButtonItem(
        onPressed: () {
          editableTextState.selectAll(SelectionChangedCause.toolbar);
          ContextMenuController.removeAny();
          editableTextState.hideToolbar();
        },
        label: l10n.selectAll,
      ),
  ];

  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: items,
  );
}

class _FieldTextSelectionControls extends MaterialTextSelectionControls {
  _FieldTextSelectionControls(this.l10n);

  final AppLocalizations l10n;

  @override
  Widget buildToolbar(
    BuildContext context,
    Rect globalEditableRegion,
    double textLineHeight,
    Offset selectionMidpoint,
    List<TextSelectionPoint> endpoints,
    TextSelectionDelegate delegate,
    ValueListenable<ClipboardStatus>? clipboardStatus,
    Offset? lastSecondaryTapDownPosition,
  ) {
    final value = delegate.textEditingValue;
    final text = value.text;
    final sel = value.selection;
    final allSelected =
        sel.isValid && sel.start == 0 && sel.end == text.length && text.isNotEmpty;

    final items = <ContextMenuButtonItem>[
      ContextMenuButtonItem(
        onPressed: () {
          final slice = sel.textInside(text);
          if (slice.isNotEmpty) {
            Clipboard.setData(ClipboardData(text: slice));
          }
          delegate.hideToolbar();
        },
        label: l10n.copy,
      ),
      if (!allSelected)
        ContextMenuButtonItem(
          onPressed: () {
            delegate.selectAll(SelectionChangedCause.toolbar);
            delegate.hideToolbar();
          },
          label: l10n.selectAll,
        ),
    ];

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: TextSelectionToolbarAnchors(
        primaryAnchor: selectionMidpoint,
      ),
      buttonItems: items,
    );
  }
}