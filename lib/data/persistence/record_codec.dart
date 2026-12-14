import 'dart:convert';
import 'dart:ui';

import '../../domain/capture/capture_frames.dart';
import '../../domain/record/record_revision.dart';
import '../../domain/record/record_models.dart';

/// JSON serialization for persisted records. Omits OCR line caches.
class RecordCodec {
  static Map<String, Object?> recordToMap(SnapshotRecord record) {
    return {
      'id': record.id,
      'time': record.time.name,
      'savedAt': record.savedAt?.toUtc().millisecondsSinceEpoch,
      'frameId': record.frameId,
      'warning': record.warning,
      'originalRelPath': record.originalRelPath,
      'cropRelPath': record.cropRelPath,
      'cropCornersJson': record.cropCornersJson,
      'fields': record.fields.map(fieldToMap).toList(),
      'revisions': record.revisions.map(revisionToMap).toList(),
    };
  }

  static SnapshotRecord recordFromMap(Map<String, Object?> map) {
    return SnapshotRecord(
      id: map['id'] as String,
      time: RecordTime.values.byName(map['time'] as String),
      savedAt: map['savedAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['savedAt'] as int, isUtc: true),
      frameId: _frameIdFromLegacy(map),
      warning: map['warning'] as bool? ?? false,
      originalRelPath: map['originalRelPath'] as String?,
      cropRelPath: map['cropRelPath'] as String?,
      cropCornersJson: map['cropCornersJson'] as String?,
      fields: (map['fields'] as List<dynamic>)
          .map((e) => fieldFromMap(Map<String, Object?>.from(e as Map)))
          .toList(),
      revisions: (map['revisions'] as List<dynamic>? ?? const [])
          .map((e) => revisionFromMap(Map<String, Object?>.from(e as Map)))
          .toList(),
    );
  }

  static String? _frameIdFromLegacy(Map<String, Object?> map) {
    final stored = map['frameId'] as String?;
    if (stored != null && stored.isNotEmpty) return stored;
    return switch (map['kind'] as String?) {
      'idCard' => FrameTemplate.idCard.id,
      'plate' => FrameTemplate.blue.id,
      _ => null,
    };
  }

  static Map<String, Object?> fieldToMap(RecordField field) {
    return {
      'key': field.key.name,
      'plain': field.plain,
      'masked': field.masked,
      'maskBadge': field.maskBadge,
      'value': field.value?.name,
    };
  }

  static RecordField fieldFromMap(Map<String, Object?> map) {
    return RecordField(
      key: FieldKey.values.byName(map['key'] as String),
      plain: map['plain'] as String,
      masked: map['masked'] as String?,
      maskBadge: map['maskBadge'] as bool? ?? false,
      value: map['value'] == null
          ? null
          : FieldValue.values.byName(map['value'] as String),
    );
  }

  static Map<String, Object?> revisionToMap(RecordRevision revision) {
    return {
      'source': revision.source.name,
      'at': revision.at.toUtc().millisecondsSinceEpoch,
      'fields': revision.fields.map(fieldToMap).toList(),
      'touchedKeys': revision.touchedKeys?.map((k) => k.name).toList(),
      'warpShortSidePx': revision.warpShortSidePx,
      if (revision.cropCorners != null)
        'cropCorners': revision.cropCorners!
            .map((c) => {'dx': c.dx, 'dy': c.dy})
            .toList(),
    };
  }

  static RecordRevision revisionFromMap(Map<String, Object?> map) {
    final cornersRaw = map['cropCorners'] as List<dynamic>?;
    return RecordRevision(
      source: RevisionSource.values.byName(map['source'] as String),
      at: DateTime.fromMillisecondsSinceEpoch(map['at'] as int, isUtc: true),
      fields: (map['fields'] as List<dynamic>)
          .map((e) => fieldFromMap(Map<String, Object?>.from(e as Map)))
          .toList(),
      touchedKeys: (map['touchedKeys'] as List<dynamic>?)
          ?.map((k) => FieldKey.values.byName(k as String))
          .toSet(),
      warpShortSidePx: map['warpShortSidePx'] as int?,
      cropCorners: cornersRaw
          ?.map(
            (e) {
              final m = Map<String, Object?>.from(e as Map);
              return Offset(m['dx']! as double, m['dy']! as double);
            },
          )
          .toList(),
    );
  }

  static String encodePrefsGroupOrder(List<FrameGroup> order) {
    return jsonEncode(order.map((g) => g.name).toList());
  }

  static List<FrameGroup> decodePrefsGroupOrder(String? raw) {
    if (raw == null || raw.isEmpty) return List<FrameGroup>.of(captureGroups);
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((n) => FrameGroup.values.byName(n as String)).toList();
  }

  static String encodeSelectedByGroup(Map<FrameGroup, String> map) {
    return jsonEncode({for (final e in map.entries) e.key.name: e.value});
  }

  static Map<FrameGroup, String> decodeSelectedByGroup(String? raw) {
    if (raw == null || raw.isEmpty) {
      return Map<FrameGroup, String>.of(defaultFrameId);
    }
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(FrameGroup.values.byName(k), v as String),
    );
  }

  static String encodeCustomRatios(List<CustomRatio> ratios) {
    return jsonEncode(
      ratios
          .map(
            (r) => {
              'id': r.id,
              'name': r.name,
              'width': r.width,
              'height': r.height,
            },
          )
          .toList(),
    );
  }

  static List<CustomRatio> decodeCustomRatios(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map(
          (e) => CustomRatio(
            id: (e as Map)['id'] as String,
            name: e['name'] as String,
            width: (e['width'] as num).toDouble(),
            height: (e['height'] as num).toDouble(),
          ),
        )
        .toList();
  }
}