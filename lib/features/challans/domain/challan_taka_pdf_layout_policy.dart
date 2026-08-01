import 'dart:math' as math;

import 'challan_validation_service.dart';

enum ChallanTakaGridAlignment { center }

class ChallanTakaBlockRange {
  const ChallanTakaBlockRange({
    required this.startIndex,
    required this.endIndexExclusive,
  });

  final int startIndex;
  final int endIndexExclusive;

  int get entryCount => endIndexExclusive - startIndex;
  int get firstSerialNumber => startIndex + 1;
  int get lastSerialNumber => endIndexExclusive;
}

class ChallanTakaGridLayout {
  const ChallanTakaGridLayout({
    required this.takaCount,
    required this.blocks,
    required this.blockWidthFraction,
    required this.blockGapPoints,
    required this.alignment,
  });

  final int takaCount;
  final List<ChallanTakaBlockRange> blocks;

  /// Each displayed block keeps the same width as one block in the approved
  /// four-block layout. Fewer blocks therefore remain compact and centered.
  final double blockWidthFraction;
  final double blockGapPoints;
  final ChallanTakaGridAlignment alignment;

  int get blockCount => blocks.length;
}

class ChallanTakaPdfLayoutPolicy {
  const ChallanTakaPdfLayoutPolicy();

  static const entriesPerBlock = 12;
  static const maximumBlocks = 4;

  ChallanTakaGridLayout layoutFor(int takaCount) {
    if (takaCount < 1 ||
        takaCount > ChallanValidationService.maximumTakaEntries) {
      throw RangeError.range(
        takaCount,
        1,
        ChallanValidationService.maximumTakaEntries,
        'takaCount',
      );
    }
    final blockCount = (takaCount + entriesPerBlock - 1) ~/ entriesPerBlock;
    final blocks = List<ChallanTakaBlockRange>.generate(blockCount, (index) {
      final start = index * entriesPerBlock;
      return ChallanTakaBlockRange(
        startIndex: start,
        endIndexExclusive: math.min(start + entriesPerBlock, takaCount),
      );
    }, growable: false);
    return ChallanTakaGridLayout(
      takaCount: takaCount,
      blocks: blocks,
      blockWidthFraction: 1 / maximumBlocks,
      blockGapPoints: 3,
      alignment: ChallanTakaGridAlignment.center,
    );
  }
}
