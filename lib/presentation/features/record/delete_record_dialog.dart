import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';

Future<bool> confirmDeleteRecord(BuildContext context) async {
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteRecord),
      content: Text(l10n.deleteRecordConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.close),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.deleteRecord),
        ),
      ],
    ),
  );
  return ok == true;
}
