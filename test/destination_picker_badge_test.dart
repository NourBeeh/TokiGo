import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/features/search/presentation/widgets/destination_picker_sheet.dart';

void main() {
  group('pickerBadgeFor', () {
    test('keeps a three-letter airport code as the badge', () {
      expect(
        pickerBadgeFor(
          const PickerEntry(code: 'DXB', name: 'Dubai International'),
        ),
        'DXB',
      );
    });

    test('uses both words for a multi-word city instead of its first word', () {
      expect(
        pickerBadgeFor(const PickerEntry(code: 'new york', name: 'New York')),
        'NY',
      );
      expect(
        pickerBadgeFor(const PickerEntry(code: 'abu dhabi', name: 'Abu Dhabi')),
        'AD',
      );
      expect(
        pickerBadgeFor(
          const PickerEntry(code: 'kuala lumpur', name: 'Kuala Lumpur'),
        ),
        'KL',
      );
    });

    test('falls back to the first word when initials would repeat', () {
      // Sharm El Sheikh -> naive initials "SS" are useless; the first
      // word's opening letters identify the city better.
      expect(
        pickerBadgeFor(
          const PickerEntry(code: 'sharm el sheikh', name: 'Sharm El Sheikh'),
        ),
        'SH',
      );
    });

    test('uses the first two letters for a single-word city', () {
      expect(
        pickerBadgeFor(const PickerEntry(code: 'cairo', name: 'Cairo')),
        'CA',
      );
    });

    test('does not crash on very short codes or names', () {
      expect(pickerBadgeFor(const PickerEntry(code: 'x', name: 'X')), 'X');
      expect(pickerBadgeFor(const PickerEntry(code: '', name: '')), '');
    });
  });
}
