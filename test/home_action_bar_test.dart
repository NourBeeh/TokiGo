import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/app/widgets/home_nav_buttons.dart';
import 'package:tokigo/core/theme/app_theme.dart';
import 'package:tokigo/features/home/domain/home_action.dart';
import 'package:tokigo/l10n/app_localizations.dart';

Widget _app(
  Widget child, {
  Locale locale = const Locale('en'),
  double width = 320,
}) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

List<AnimatedContainer> _tiles(WidgetTester tester) {
  return tester
      .widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(HomeActionBar),
          matching: find.byType(AnimatedContainer),
        ),
      )
      .toList();
}

/// The fixed label row is the geometry contract; the text inside it may be
/// scaled by `FittedBox`, so only this box gives a comparable 4dp gap.
Finder _labelSlot(Finder tile) => find.descendant(
  of: tile,
  matching: find.byWidgetPredicate(
    (Widget widget) =>
        widget.key is ValueKey<String> &&
        (widget.key as ValueKey<String>).value.startsWith('home-action-label-'),
  ),
);

/// The parasol image canvas is deliberately larger than its opaque mark, so
/// geometry must be measured on the visible pixels — not the transparent box.
Rect _visibleGlyphRect(WidgetTester tester, Finder glyph, bool isParasol) {
  final Rect rect = tester.getRect(glyph);
  if (!isParasol) return rect;
  return Rect.fromLTRB(
    rect.left,
    rect.top + rect.height * HomeActionGlyph.parasolVisibleTopFraction,
    rect.right,
    rect.top + rect.height * HomeActionGlyph.parasolVisibleBottomFraction,
  );
}

/// Layout contract: every glyph owns a 28dp box, even though the parasol's
/// painted mark is intentionally smaller to match Material's internal padding.
Rect _glyphBoxRect(WidgetTester tester, Finder glyph, bool isParasol) {
  final Rect visible = _visibleGlyphRect(tester, glyph, isParasol);
  if (!isParasol) return visible;
  return Rect.fromLTRB(
    visible.left,
    visible.center.dy - HomeActionTile.iconSize / 2,
    visible.right,
    visible.center.dy + HomeActionTile.iconSize / 2,
  );
}

void main() {
  test('the quick-action glyph scale is the owner-approved 28/42', () {
    expect(HomeActionTile.iconSize, 28);
    expect(HomeActionTile.iconSlotHeight, 42);
    expect(HomeActionTile.labelSlotHeight, 16);
    expect(HomeActionGlyph.parasolVisibleSize, 24);
    final double fraction =
        HomeActionGlyph.parasolVisibleBottomFraction -
        HomeActionGlyph.parasolVisibleTopFraction;
    expect(
      HomeActionGlyph.parasolRenderSize,
      closeTo(HomeActionGlyph.parasolVisibleSize / fraction, 0.01),
    );
  });

  testWidgets('centres the visible icon+label group in every tile', (
    tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(
      _app(HomeActionBar(onActionSelected: (_) {}), width: 640),
    );
    await tester.pumpAndSettle();

    final Finder tiles = find.descendant(
      of: find.byType(HomeActionBar),
      matching: find.byType(AnimatedContainer),
    );
    final List<String> labels = <String>[
      'Flights',
      'Stays',
      'Cars Rental',
      'Packages',
    ];
    double? sharedGlyphCenter;
    for (int i = 0; i < 4; i++) {
      final Finder tile = tiles.at(i);
      final Finder glyph = find
          .descendant(
            of: tile,
            matching: i == 3 ? find.byType(Image) : find.byType(Icon),
          )
          .first;
      final Rect mark = _glyphBoxRect(tester, glyph, i == 3);
      final Rect label = tester.getRect(_labelSlot(tile));
      final Rect card = tester.getRect(tile);

      // The parasol's transparent canvas and the Material icons all share one
      // visible centre line, and the lifted label makes the whole group share
      // the tile's centre.
      sharedGlyphCenter ??= mark.center.dy;
      expect(
        mark.center.dy,
        closeTo(sharedGlyphCenter, 0.6),
        reason: labels[i],
      );
      final double groupTop = mark.top < label.top ? mark.top : label.top;
      final double groupBottom = mark.bottom > label.bottom
          ? mark.bottom
          : label.bottom;
      expect(
        (groupTop + groupBottom) / 2,
        closeTo(card.center.dy, 0.6),
        reason: labels[i],
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the parasol is optically smaller than the 28dp icon box', (
    tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(
      _app(HomeActionBar(onActionSelected: (_) {}), width: 640),
    );
    await tester.pumpAndSettle();

    final Finder tile = find
        .descendant(
          of: find.byType(HomeActionBar),
          matching: find.byType(AnimatedContainer),
        )
        .at(3);
    final Finder glyph = find
        .descendant(of: tile, matching: find.byType(Image))
        .first;
    final Rect visible = _visibleGlyphRect(tester, glyph, true);
    final Rect box = _glyphBoxRect(tester, glyph, true);

    expect(visible.height, closeTo(HomeActionGlyph.parasolVisibleSize, 0.5));
    expect(visible.center.dy, closeTo(box.center.dy, 0.5));
    expect(box.height, closeTo(HomeActionTile.iconSize, 0.5));
  });

  testWidgets('renders pure-white cards with monochrome ink glyphs', (
    tester,
  ) async {
    _phoneSize(tester);
    // Wide enough to lay out all five tiles at once (the real Home row is a
    // lazy horizontal list, so a 320dp viewport builds only the first four).
    await tester.pumpWidget(
      _app(HomeActionBar(onActionSelected: (_) {}), width: 640),
    );
    await tester.pumpAndSettle();

    final Finder tileFinders = find.descendant(
      of: find.byType(HomeActionBar),
      matching: find.byType(AnimatedContainer),
    );
    expect(tileFinders, findsNWidgets(4));
    expect(HomeActionBar.gap, 16);

    final List<String> labels = <String>[
      'Flights',
      'Stays',
      'Cars Rental',
      'Packages',
    ];
    final List<IconData> icons = <IconData>[
      Icons.flight_rounded,
      Icons.home_rounded,
      Icons.directions_car_rounded,
      Icons.beach_access_rounded,
    ];
    const Color ink = Color(0xFF111111);

    for (int i = 0; i < 4; i++) {
      final Finder tile = tileFinders.at(i);
      final BoxDecoration decoration =
          tester.widget<AnimatedContainer>(tile).decoration! as BoxDecoration;

      expect(tester.getSize(tile).height, 68);
      expect(tester.getSize(tile).width, HomeActionBar.cardWidth);
      expect(decoration.gradient, isA<LinearGradient>());
      final LinearGradient gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors, <Color>[
        const Color(0xFFFFFFFF),
        const Color(0xFFFFFFFF),
      ]);
      expect(decoration.boxShadow, hasLength(1));
      expect(decoration.borderRadius, BorderRadius.circular(18));
      final Border border = decoration.border! as Border;
      expect(border.top.color, const Color(0xFFDBDBDB));
      expect(border.top.width, 1);

      final Finder glyph = find
          .descendant(
            of: tile,
            matching: i == 3 ? find.byType(Image) : find.byType(Icon),
          )
          .first;
      if (i == 3) {
        // Owner follow-up: the parasol is back on this tile only.
        final Image mark = tester.widget<Image>(glyph);
        expect(mark.width, HomeActionTile.iconSlotHeight);
        expect(mark.height, HomeActionTile.iconSlotHeight);
        expect(mark.color, ink);
        expect(mark.colorBlendMode, BlendMode.srcIn);
        expect(
          (mark.image as AssetImage).assetName,
          HomeActionGlyph.parasolAsset(tester.element(tile)),
        );
      } else {
        final Icon icon = tester.widget<Icon>(glyph);
        expect(icon.icon, icons[i]);
        expect(icon.size, HomeActionTile.iconSize);
        expect(icon.color, ink);
      }

      final Text label = tester.widget<Text>(find.text(labels[i]));
      expect(label.style?.fontSize, 12);
      expect(label.style?.fontWeight, FontWeight.w600);
      expect(label.style?.color, const Color(0xFF111111));

      final double iconBottom = _glyphBoxRect(tester, glyph, i == 3).bottom;
      final double labelTop = tester.getRect(_labelSlot(tile)).top;
      expect(labelTop - iconBottom, closeTo(4, 0.5));
    }
    expect(
      find.descendant(
        of: find.byType(HomeActionBar),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('depresses the card face while it is held', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_app(HomeActionBar(onActionSelected: (_) {})));
    await tester.pumpAndSettle();

    final Finder tile = find.byKey(
      const ValueKey<String>('home-action-flights'),
    );
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(tile),
    );
    await tester.pump();

    final Finder scaleFinder = find.descendant(
      of: tile,
      matching: find.byType(AnimatedScale),
    );
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 0.955);
    final Finder faceFinder = find.descendant(
      of: tile,
      matching: find.byType(AnimatedContainer),
    );
    final BoxDecoration pressedFace =
        tester.widget<AnimatedContainer>(faceFinder).decoration!
            as BoxDecoration;
    expect(pressedFace.boxShadow, hasLength(1));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('centres all four cards with equal outer spacing', (
    tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(_app(HomeActionBar(onActionSelected: (_) {})));
    await tester.pumpAndSettle();

    final Finder bar = find.byKey(const ValueKey<String>('home-action-bar'));
    final Finder tiles = find.descendant(
      of: find.byType(HomeActionBar),
      matching: find.byType(AnimatedContainer),
    );
    expect(tiles, findsNWidgets(4));
    final Rect bounds = tester.getRect(bar);
    final List<Rect> tileRects = <Rect>[
      for (final Element element in tester.elementList(tiles))
        tester.getRect(find.byWidget(element.widget)),
    ];
    final double leftGap =
        tileRects.map((rect) => rect.left).reduce((a, b) => a < b ? a : b) -
        bounds.left;
    final double rightGap =
        bounds.right -
        tileRects.map((rect) => rect.right).reduce((a, b) => a > b ? a : b);
    expect(leftGap, closeTo(rightGap, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the rail reaches both screen edges when unconstrained', (
    tester,
  ) async {
    _phoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // Exactly how the shell chrome renders the rail: unconstrained.
        home: Scaffold(body: HomeActionBar(onActionSelected: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    final Rect bar = tester.getRect(find.byType(HomeActionBar));
    expect(bar.left, 0);
    expect(
      bar.right,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
  });

  testWidgets('a wide viewport shows every card without a hint', (
    tester,
  ) async {
    // A genuinely wide viewport (700dp logical): the six cards plus their gaps
    // total 448dp, so they all fit and the trailing cue must disappear.
    tester.view.physicalSize = const Size(1400, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: HomeActionBar(onActionSelected: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('home-action-bar-overflow')),
      findsNothing,
    );
    // Cards keep the same 68dp width instead of stretching.
    for (final AnimatedContainer tile in _tiles(tester)) {
      expect(tester.getSize(find.byWidget(tile)).width, 68);
    }
  });

  testWidgets('is data-driven and taps switch content without navigation', (
    tester,
  ) async {
    _phoneSize(tester);
    HomeAction? selected;
    final List<MethodCall> platformCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        platformCalls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      _app(HomeActionBar(onActionSelected: (action) => selected = action)),
    );
    await tester.pumpAndSettle();

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(HomeActionBar)),
    )!;
    final List<HomeActionDefinition> definitions = homeActionDefinitions(l10n);
    // The Trips tile is removed from the bar (owner decision, 2026-11): My
    // Trips stays reachable from Profile. The enum value itself is kept.
    // Groups was removed from the bar.
    expect(definitions.length, 4);
    expect(
      definitions.map((definition) => definition.action).toList(),
      isNot(contains(HomeAction.trips)),
    );

    final Row row = tester.widget<Row>(
      find.byKey(const ValueKey<String>('home-action-bar')),
    );
    expect(row.children.length, definitions.length * 2 - 1);

    await tester.tap(
      find.byKey(const ValueKey<String>('home-action-hotels')),
      warnIfMissed: true,
    );
    await tester.pumpAndSettle();
    expect(selected, HomeAction.hotels);
    expect(
      platformCalls
          .where((call) => call.method == 'HapticFeedback.vibrate')
          .map((call) => call.arguments),
      contains('HapticFeedbackType.selectionClick'),
    );
  });

  testWidgets('Arabic keeps the four cards centred in RTL', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(
      _app(HomeActionBar(onActionSelected: (_) {}), locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(HomeActionBar))),
      TextDirection.rtl,
    );
    final Finder bar = find.byKey(const ValueKey<String>('home-action-bar'));
    final Finder tiles = find.descendant(
      of: find.byType(HomeActionBar),
      matching: find.byType(AnimatedContainer),
    );
    final Rect bounds = tester.getRect(bar);
    final List<Rect> tileRects = <Rect>[
      for (final Element element in tester.elementList(tiles))
        tester.getRect(find.byWidget(element.widget)),
    ];
    final double leftGap =
        tileRects.map((rect) => rect.left).reduce((a, b) => a < b ? a : b) -
        bounds.left;
    final double rightGap =
        bounds.right -
        tileRects.map((rect) => rect.right).reduce((a, b) => a > b ? a : b);
    expect(leftGap, closeTo(rightGap, 0.01));
    expect(tester.takeException(), isNull);
  });
}
