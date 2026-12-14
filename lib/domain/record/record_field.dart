import 'field_key.dart';

class RecordField {
  const RecordField({
    required this.key,
    required this.plain,
    this.masked,
    this.maskBadge = false,
    this.value,
  });

  final FieldKey key;
  final String plain;
  final String? masked;
  final bool maskBadge;
  final FieldValue? value;

  String display(bool mask) {
    if (mask && masked != null) return masked!;
    return plain;
  }

  bool showBadge(bool mask) => mask && maskBadge;
}