import 'package:flutter/material.dart';

import 'package:snapshots/domain/capture/iso_countries.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/shared/design_system/search_field.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class CountryChoice {
  const CountryChoice(this.code);

  /// `null` follows the system country.
  final String? code;
}

Future<CountryChoice?> showCountryPicker(
  BuildContext context, {
  required String? selectedCode,
}) {
  return showModalBottomSheet<CountryChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.palette.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _CountryPicker(selectedCode: selectedCode),
  );
}

class _CountryPicker extends StatefulWidget {
  const _CountryPicker({required this.selectedCode});

  final String? selectedCode;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chinese = l10n.localeName.startsWith('zh');
    final query = _query.trim().toLowerCase();
    final countries = [
      for (final country in isoCountries)
        if (query.isEmpty ||
            country.code.toLowerCase().contains(query) ||
            country.en.toLowerCase().contains(query) ||
            country.zh.contains(_query.trim()))
          country,
    ]..sort((a, b) {
        final left = chinese ? a.zh : a.en;
        final right = chinese ? b.zh : b.en;
        return left.compareTo(right);
      });
    final height = MediaQuery.sizeOf(context).height * 0.72;
    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              l10n.country,
              style: AppText.chinese(size: 16, weight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SearchField(
                hint: l10n.country,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: 8),
            if (query.isEmpty)
              ListTile(
                title: Text(
                  l10n.languageSystem,
                  style: AppText.chinese(size: 15),
                ),
                trailing: widget.selectedCode == null
                    ? const SspIcon('check', size: 16, tone: IconTone.action)
                    : null,
                onTap: () => Navigator.of(context).pop(const CountryChoice(null)),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  final name = chinese ? country.zh : country.en;
                  return ListTile(
                    title: Text(name, style: AppText.chinese(size: 15)),
                    trailing: Text(
                      country.code,
                      style: AppText.chinese(size: 13, color: context.palette.muted),
                    ),
                    selected: widget.selectedCode == country.code,
                    onTap: () => Navigator.of(context).pop(CountryChoice(country.code)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
