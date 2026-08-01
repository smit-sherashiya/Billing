import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan_taka_pdf_layout_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';

void main() {
  const policy = ChallanTakaPdfLayoutPolicy();

  test('counts 1 through 48 select the exact adaptive block count', () {
    for (var count = 1; count <= 48; count++) {
      final layout = policy.layoutFor(count);
      final expected = (count + 11) ~/ 12;
      expect(layout.blockCount, expected, reason: '$count taka');
      expect(layout.blockWidthFraction, 0.25);
      expect(layout.alignment, ChallanTakaGridAlignment.center);
    }
  });

  test('boundary counts have exact sequential ranges', () {
    final expected = <int, List<List<int>>>{
      12: [
        [1, 12],
      ],
      13: [
        [1, 12],
        [13, 13],
      ],
      24: [
        [1, 12],
        [13, 24],
      ],
      25: [
        [1, 12],
        [13, 24],
        [25, 25],
      ],
      36: [
        [1, 12],
        [13, 24],
        [25, 36],
      ],
      37: [
        [1, 12],
        [13, 24],
        [25, 36],
        [37, 37],
      ],
    };

    for (final fixture in expected.entries) {
      final ranges = policy
          .layoutFor(fixture.key)
          .blocks
          .map((range) => [range.firstSerialNumber, range.lastSerialNumber])
          .toList();
      expect(ranges, fixture.value, reason: '${fixture.key} taka');
    }
  });

  test('every taka is assigned once and every block contains at most 12', () {
    for (var count = 1; count <= 48; count++) {
      final layout = policy.layoutFor(count);
      final assigned = layout.blocks
          .expand(
            (range) => List.generate(
              range.entryCount,
              (index) => range.firstSerialNumber + index,
            ),
          )
          .toList();
      expect(assigned, List.generate(count, (index) => index + 1));
      expect(assigned.toSet(), hasLength(count));
      expect(
        layout.blocks.every(
          (range) =>
              range.entryCount > 0 &&
              range.entryCount <= ChallanTakaPdfLayoutPolicy.entriesPerBlock,
        ),
        isTrue,
      );
    }
  });

  test('invalid taka counts are rejected', () {
    expect(() => policy.layoutFor(0), throwsRangeError);
    expect(() => policy.layoutFor(49), throwsRangeError);
  });

  test(
    'both PDF copies receive identical adaptive blocks without data loss',
    () {
      for (final count in [1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, 48]) {
        final layout = ChallanPdfLayout.fromChallan(
          testChallan(takaCount: count),
        );
        expect(layout.copies, hasLength(2));
        expect(
          layout.copies.first.challan.toSnapshotJson(),
          layout.copies.last.challan.toSnapshotJson(),
        );
        expect(layout.copies.first.takaGrid.blockCount, (count + 11) ~/ 12);
        expect(
          layout.copies.first.takaBlocks
              .expand((block) => block)
              .map((entry) => entry.serialNumber),
          orderedEquals(List.generate(count, (index) => index + 1)),
        );
        expect(
          layout.copies.first.takaBlocks
              .expand((block) => block)
              .map((entry) => entry.takaNumber),
          orderedEquals(
            layout.copies.last.takaBlocks
                .expand((block) => block)
                .map((entry) => entry.takaNumber),
          ),
        );
      }
    },
  );
}
