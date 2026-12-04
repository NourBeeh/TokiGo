import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/theme/app_theme.dart';
import 'package:tokigo/core/theme/app_typography.dart';

void main() {
  test(
    'ordinary text styles leave font and script fallback to the platform',
    () {
      final AppTypography typography = AppTypography.forLight();
      List<TextStyle?> themeStyles(TextTheme theme) => <TextStyle?>[
        theme.displayLarge,
        theme.displayMedium,
        theme.displaySmall,
        theme.headlineLarge,
        theme.headlineMedium,
        theme.headlineSmall,
        theme.titleLarge,
        theme.titleMedium,
        theme.titleSmall,
        theme.bodyLarge,
        theme.bodyMedium,
        theme.bodySmall,
        theme.labelLarge,
        theme.labelMedium,
        theme.labelSmall,
      ];
      final List<TextStyle> styles = <TextStyle>[
        typography.display,
        typography.headline,
        typography.title,
        typography.titleMedium,
        typography.bodyLarge,
        typography.bodyLargeMedium,
        typography.body,
        typography.bodyMedium,
        typography.caption,
        typography.captionSemibold,
        typography.label,
        typography.priceHero,
        ...themeStyles(typography.buildTextTheme()).whereType<TextStyle>(),
      ];

      for (final TextStyle style in styles) {
        expect(style.fontFamily, isNull);
        expect(style.fontFamilyFallback, isNull);
        expect(style.letterSpacing, isNull);
      }

      final List<TextStyle?> systemLightStyles = themeStyles(
        ThemeData(useMaterial3: true, brightness: Brightness.light).textTheme,
      );
      final List<TextStyle?> appLightStyles = themeStyles(
        AppTheme.light().textTheme,
      );
      final List<TextStyle?> systemDarkStyles = themeStyles(
        ThemeData(useMaterial3: true, brightness: Brightness.dark).textTheme,
      );
      final List<TextStyle?> appDarkStyles = themeStyles(
        AppTheme.dark().textTheme,
      );

      for (int i = 0; i < systemLightStyles.length; i++) {
        expect(appLightStyles[i]?.fontFamily, systemLightStyles[i]?.fontFamily);
        expect(
          appLightStyles[i]?.fontFamilyFallback,
          systemLightStyles[i]?.fontFamilyFallback,
        );
        expect(appDarkStyles[i]?.fontFamily, systemDarkStyles[i]?.fontFamily);
        expect(
          appDarkStyles[i]?.fontFamilyFallback,
          systemDarkStyles[i]?.fontFamilyFallback,
        );
      }
    },
  );

  testWidgets('mixed scripts, numerals and punctuation follow text direction', (
    WidgetTester tester,
  ) async {
    const String mixedText = 'العربية ١٢٣، English 42! français 中文 हिन्दी';
    const int arabicStart = 0;
    const int arabicEnd = 'العربية'.length;
    final int englishStart = mixedText.indexOf('English');
    final int numberStart = mixedText.indexOf('42!');
    final TextSpan span = TextSpan(
      style: AppTypography.forLight().body,
      children: <InlineSpan>[
        const TextSpan(text: 'العربية ١٢٣، '),
        const TextSpan(text: 'English 42! français '),
        const TextSpan(text: '中文 हिन्दी'),
      ],
    );

    for (final TextDirection direction in <TextDirection>[
      TextDirection.rtl,
      TextDirection.ltr,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: Text.rich(
                span,
                key: const ValueKey<String>('mixed-script-text'),
                textDirection: direction,
                textAlign: TextAlign.start,
              ),
            ),
          ),
        ),
      );

      final RichText rendered = tester.widget<RichText>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('mixed-script-text')),
          matching: find.byType(RichText),
        ),
      );
      expect(rendered.textDirection, direction);
      expect(rendered.text.toPlainText(), mixedText);

      final TextPainter painter = TextPainter(
        text: rendered.text,
        textDirection: direction,
      )..layout(maxWidth: 1000);
      final List<TextBox> arabicBoxes = painter.getBoxesForSelection(
        const TextSelection(baseOffset: arabicStart, extentOffset: arabicEnd),
      );
      final List<TextBox> englishBoxes = painter.getBoxesForSelection(
        TextSelection(
          baseOffset: englishStart,
          extentOffset: englishStart + 'English'.length,
        ),
      );
      final List<TextBox> numberPunctuationBoxes = painter.getBoxesForSelection(
        TextSelection(
          baseOffset: numberStart,
          extentOffset: numberStart + '42!'.length,
        ),
      );

      expect(arabicBoxes, isNotEmpty);
      expect(englishBoxes, isNotEmpty);
      expect(numberPunctuationBoxes, isNotEmpty);
      expect(
        numberPunctuationBoxes.first.left,
        greaterThan(englishBoxes.first.left),
      );
      if (direction == TextDirection.rtl) {
        expect(arabicBoxes.first.left, greaterThan(englishBoxes.first.left));
      } else {
        expect(arabicBoxes.first.left, lessThan(englishBoxes.first.left));
      }
      painter.dispose();
    }
  });
}
