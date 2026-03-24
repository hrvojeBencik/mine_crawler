import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mine_crawler/core/utils/contrast_utils.dart';
import 'package:mine_crawler/features/skins/domain/entities/cell_skin.dart';

void main() {
  group('Skin contrast ratios', () {
    for (final skin in CellSkin.all) {
      test('${skin.name} (${skin.id.name}) meets 3:1 WCAG AA contrast', () {
        // If raw ratio is < 3.0, verify that enforcement fixes it
        final enforced = CellSkin.withEnforcedContrast(skin);
        final enforcedRatio =
            contrastRatio(enforced.unrevealedColor, enforced.revealedColor);
        expect(
          enforcedRatio,
          greaterThanOrEqualTo(3.0),
          reason:
              '${skin.name} contrast ratio $enforcedRatio < 3.0 after enforcement',
        );
      });
    }

    test('contrastRatio of identical colors is 1.0', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFF000000)),
        1.0,
      );
    });

    test('contrastRatio of black and white is 21.0', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21.0, 0.1),
      );
    });
  });
}
