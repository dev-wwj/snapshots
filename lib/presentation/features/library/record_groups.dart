import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/domain/store/library_grouping.dart';
import 'package:snapshots/l10n/app_localizations.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';

class RecordSection {
  const RecordSection({
    required this.id,
    required this.title,
    required this.records,
  });

  final String id;
  final String title;
  final List<SnapshotRecord> records;
}

List<RecordSection> groupRecords({
  required List<SnapshotRecord> records,
  required LibraryGrouping grouping,
  required AppLocalizations l10n,
  required List<CustomRatio> customRatios,
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  if (grouping == LibraryGrouping.type) {
    return _byType(records, l10n, customRatios, clock);
  }
  return _byTime(records, l10n, clock);
}

List<RecordSection> _byTime(
  List<SnapshotRecord> records,
  AppLocalizations l10n,
  DateTime now,
) {
  final buckets = <DateTime, List<SnapshotRecord>>{};
  for (final record in records) {
    final day = _dayOf(record, now);
    buckets.putIfAbsent(day, () => []).add(record);
  }
  final days = buckets.keys.toList()..sort((a, b) => b.compareTo(a));
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  return [
    for (final day in days)
      RecordSection(
        id: 'day-${day.year}-${day.month}-${day.day}',
        title: _dayTitle(day, today, yesterday, l10n, buckets[day]!),
        records: _newestFirst(buckets[day]!, now),
      ),
  ];
}

List<RecordSection> _byType(
  List<SnapshotRecord> records,
  AppLocalizations l10n,
  List<CustomRatio> customRatios,
  DateTime now,
) {
  final sections = <RecordSection>[];
  for (final group in captureGroups) {
    final matched = records
        .where((record) => _groupOf(record, customRatios) == group)
        .toList();
    if (matched.isEmpty) continue;
    sections.add(
      RecordSection(
        id: 'group-${group.name}',
        title: l10n.groupLabel(group),
        records: _newestFirst(matched, now),
      ),
    );
  }
  return sections;
}

FrameGroup _groupOf(SnapshotRecord record, List<CustomRatio> customRatios) {
  return captureFrameFor(record, customRatios)?.group ??
      record.group ??
      FrameGroup.custom;
}

DateTime _dayOf(SnapshotRecord record, DateTime now) {
  final saved = record.savedAt?.toLocal();
  if (saved != null) return DateTime(saved.year, saved.month, saved.day);
  final today = DateTime(now.year, now.month, now.day);
  return switch (record.time) {
    RecordTime.justNow || RecordTime.todayMorning => today,
    RecordTime.yesterdayEvening => today.subtract(const Duration(days: 1)),
    RecordTime.july18 => _july18(now),
  };
}

DateTime _july18(DateTime now) {
  final thisYear = DateTime(now.year, 7, 18);
  if (!thisYear.isAfter(DateTime(now.year, now.month, now.day))) return thisYear;
  return DateTime(now.year - 1, 7, 18);
}

String _dayTitle(
  DateTime day,
  DateTime today,
  DateTime yesterday,
  AppLocalizations l10n,
  List<SnapshotRecord> records,
) {
  if (day == today) return l10n.groupToday;
  if (day == yesterday) return l10n.groupYesterday;
  final sampleJuly = records.every(
    (record) => record.savedAt == null && record.time == RecordTime.july18,
  );
  if (sampleJuly) return l10n.timeJuly18;
  if (l10n.localeName.startsWith('en')) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[day.month - 1]} ${day.day}';
  }
  return '${day.month} 月 ${day.day} 日';
}

List<SnapshotRecord> _newestFirst(List<SnapshotRecord> records, DateTime now) {
  final copy = [...records];
  copy.sort((a, b) => _rank(b, now).compareTo(_rank(a, now)));
  return copy;
}

int _rank(SnapshotRecord record, DateTime now) {
  final saved = record.savedAt?.toLocal();
  if (saved != null) return saved.millisecondsSinceEpoch;
  final today = DateTime(now.year, now.month, now.day);
  final at = switch (record.time) {
    RecordTime.justNow => now,
    RecordTime.todayMorning => DateTime(today.year, today.month, today.day, 9, 41),
    RecordTime.yesterdayEvening => today
        .subtract(const Duration(days: 1))
        .add(const Duration(hours: 18, minutes: 22)),
    RecordTime.july18 => DateTime(_july18(now).year, 7, 18, 16, 5),
  };
  return at.millisecondsSinceEpoch;
}
