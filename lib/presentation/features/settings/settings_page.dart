import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/store/record_store_state.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/l10n/app_localizations.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/duo_hinge.dart';
import 'package:snapshots/presentation/shell/duo_top_nav.dart';
import 'package:snapshots/presentation/shell/tablet_content_frame.dart';
import 'package:snapshots/presentation/shared/design_system/overview_header.dart';
import 'package:snapshots/presentation/shared/design_system/preference_tile.dart';
import 'package:snapshots/presentation/shared/design_system/promise_notice.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/domain/capture/capture_country.dart';
import 'package:snapshots/domain/capture/iso_countries.dart';
import 'country_picker_sheet.dart';
import 'language_choice.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final l10n = context.l10n;
    final page = TabletContentFrame(
      child: Column(
      children: [
        OverviewHeader(
          title: l10n.settingsTitle,
          subtitle: l10n.settingsSubtitle,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              Text(
                l10n.privacySection,
                style: AppText.chinese(
                  size: 12,
                  height: 1.5,
                  color: context.palette.muted,
                ),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.maskTitle,
                subtitle: l10n.maskSubtitle,
                value: state.maskByDefault,
                onChanged: actions.setMaskByDefault,
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.localTitle,
                subtitle: l10n.localSubtitle,
                value: state.localProcessing,
                onChanged: actions.setLocalProcessing,
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.lockTitle,
                subtitle: l10n.lockSubtitle,
                value: state.appLock,
                onChanged: actions.setAppLock,
              ),
              const SizedBox(height: 28),
              Text(
                l10n.recognitionSection,
                style: AppText.chinese(
                  size: 12,
                  height: 1.5,
                  color: context.palette.muted,
                ),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.defaultRecognition,
                subtitle: l10n.frameLabel(state.currentFrame),
                onTap: () => _pickType(context, state, actions),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.appearance,
                subtitle: l10n.appearanceLabel(state.appearanceCode),
                onTap: () => _pickAppearance(context, state, actions),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.language,
                subtitle: l10n.languageLabel(state.languageCode),
                onTap: () => _pickLanguage(context, state, actions),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.country,
                subtitle: _countrySubtitle(context, state),
                onTap: () => _pickCountry(context, state, actions),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.dataSection,
                style: AppText.chinese(
                  size: 12,
                  height: 1.5,
                  color: context.palette.muted,
                ),
              ),
              const SizedBox(height: 12),
              PreferenceTile(
                title: l10n.clearCaptureData,
                subtitle: l10n.clearCaptureDataSubtitle,
                onTap: () => _confirmClearCaptureData(context, actions, l10n),
              ),
              const SizedBox(height: 28),
              const PromiseNotice(),
            ],
          ),
        ),
      ],
      ),
    );
    if (AppFormFactorScope.of(context) != AppFormFactor.duoInner) {
      return page;
    }
    return DuoHinge(
      left: Column(
        children: [
          DuoTopNav(location: GoRouterState.of(context).uri.path),
          Expanded(child: page),
        ],
      ),
      right: const SizedBox.expand(),
    );
  }

  Future<void> _pickType(
    BuildContext context,
    RecordStoreState state,
    RecordStore actions,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.palette.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final l10n = context.l10n;
        final currentGroup = state.currentFrame.group;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                l10n.defaultRecognition,
                style: AppText.chinese(size: 16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final group in state.groupOrder)
                ListTile(
                  title: Text(
                    l10n.frameLabel(
                      builtinById(
                        defaultFrameFor(group, state.captureCountry),
                      )!,
                    ),
                    style: AppText.chinese(size: 15),
                  ),
                  trailing: currentGroup == group
                      ? const SspIcon('check', size: 16, tone: IconTone.action)
                      : null,
                  onTap: () => Navigator.of(context).pop(
                    defaultFrameFor(group, state.captureCountry),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) actions.setRecognitionType(selected);
  }

  Future<void> _pickLanguage(
    BuildContext context,
    RecordStoreState state,
    RecordStore actions,
  ) async {
    final selected = await showModalBottomSheet<LanguageChoice>(
      context: context,
      backgroundColor: context.palette.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final l10n = context.l10n;
        final options = <(String?, String)>[
          (null, l10n.languageSystem),
          ('zh', l10n.languageChinese),
          ('en', l10n.languageEnglish),
        ];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                l10n.language,
                style: AppText.chinese(size: 16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final option in options)
                ListTile(
                  title: Text(option.$2, style: AppText.chinese(size: 15)),
                  trailing: state.languageCode == option.$1
                      ? const SspIcon('check', size: 16, tone: IconTone.action)
                      : null,
                  onTap: () =>
                      Navigator.of(context).pop(LanguageChoice(option.$1)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) actions.setLanguageCode(selected.code);
  }

  String _countrySubtitle(BuildContext context, RecordStoreState state) {
    final l10n = context.l10n;
    final chinese = l10n.localeName.startsWith('zh');
    final resolved = state.captureCountry;
    final name = resolved == null
        ? ''
        : isoCountryName(resolved, chinese: chinese);
    if (state.countryCode == null) {
      return name.isEmpty ? l10n.languageSystem : '${l10n.languageSystem} · $name';
    }
    return name;
  }

  Future<void> _pickCountry(
    BuildContext context,
    RecordStoreState state,
    RecordStore actions,
  ) async {
    final selected = await showCountryPicker(
      context,
      selectedCode: state.countryCode,
    );
    if (selected != null) actions.setCountryCode(selected.code);
  }

  Future<void> _pickAppearance(
    BuildContext context,
    RecordStoreState state,
    RecordStore actions,
  ) async {
    final selected = await showModalBottomSheet<LanguageChoice>(
      context: context,
      backgroundColor: context.palette.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final l10n = context.l10n;
        final options = <(String?, String)>[
          (null, l10n.appearanceSystem),
          ('light', l10n.appearanceLight),
          ('dark', l10n.appearanceDark),
        ];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                l10n.appearance,
                style: AppText.chinese(size: 16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final option in options)
                ListTile(
                  title: Text(option.$2, style: AppText.chinese(size: 15)),
                  trailing: state.appearanceCode == option.$1
                      ? const SspIcon('check', size: 16, tone: IconTone.action)
                      : null,
                  onTap: () =>
                      Navigator.of(context).pop(LanguageChoice(option.$1)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) actions.setAppearanceCode(selected.code);
  }

  Future<void> _confirmClearCaptureData(
    BuildContext context,
    RecordStore actions,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearCaptureData),
        content: Text(l10n.clearCaptureDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.close),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearCaptureData),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await actions.clearAllCaptureData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.clearCaptureDataDone)),
    );
  }
}
