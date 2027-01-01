import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/app/theme/app_theme.dart';

void main() {
  for (final highContrast in [false, true]) {
    test(
      'Texto e ações têm contraste no tema (alto contraste: $highContrast)',
      () {
        final theme = AppTheme.forContrast(enabled: highContrast);
        final colors = theme.colorScheme;
        final action = theme.filledButtonTheme.style!;
        final input = theme.inputDecorationTheme;
        expect(input.filled, isTrue);
        expect(input.fillColor, const Color(0xFFFFFFFF));
        expect(
          _contrast(colors.onSurface, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onSurfaceVariant, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(input.labelStyle!.color!, input.fillColor!),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(
            action.foregroundColor!.resolve({})!,
            action.backgroundColor!.resolve({})!,
          ),
          greaterThanOrEqualTo(4.5),
        );
      },
    );
  }

  testWidgets('Poppins é incluída com os pesos e licença do tema', (
    tester,
  ) async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final families = manifest.whereType<Map<String, dynamic>>();
    final poppins = families.singleWhere(
      (family) => family['family'] == AppTheme.fontFamily,
    );
    final fonts = (poppins['fonts'] as List).whereType<Map<String, dynamic>>();
    expect(fonts.map((font) => font['weight']), unorderedEquals([400, 600]));
    expect(
      AppTheme.light().textTheme.bodyMedium?.fontFamily,
      AppTheme.fontFamily,
    );
    final license = await rootBundle.loadString('assets/fonts/poppins/OFL.txt');
    expect(license, contains('SIL OPEN FONT LICENSE'));
  });
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a >= b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}
