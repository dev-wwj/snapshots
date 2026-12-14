import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/recognition/gb11643.dart';

void main() {
  test('computeCheck builds a valid 18-digit id', () {
    const first17 = '11010119900101123';
    final check = Gb11643.computeCheck(first17);
    expect(check, isNotEmpty);
    expect(Gb11643.isValid('$first17$check'), isTrue);
  });

  test('fixes single O to 0 in digit slot', () {
    const first17 = '11010119900101123';
    final valid = '$first17${Gb11643.computeCheck(first17)}';
    final wrong = valid.replaceFirst('0', 'O');
    expect(Gb11643.isValid(wrong), isFalse);
    final fixed = Gb11643.trySingleConfusableFix(wrong);
    expect(fixed, valid);
    expect(Gb11643.isValid(fixed!), isTrue);
  });
}
