import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/theme/app_typography.dart';
import 'package:tokigo/features/home/domain/home_action.dart';
import 'package:tokigo/features/home/presentation/home_design_tokens.dart';
import 'package:tokigo/features/search/domain/search_context.dart';
import 'package:tokigo/l10n/app_localizations.dart';

/// One Home quick action, as data.
///
/// The action bar and the legacy four-up row both render this definition, so
/// adding a service means adding a value to [HomeAction] and one entry to
/// [homeActionDefinitions] — the layout code never changes.
@immutable
class HomeActionDefinition {
  const HomeActionDefinition({
    required this.action,
    required this.label,
    required this.icon,
    required this.path,
  });

  /// The in-page selection this tile represents.
  final HomeAction action;

  /// The localized label shown under the glyph.
  final String label;

  /// The service glyph.
  final IconData icon;

  /// Fallback destination for legacy hosts that do not switch in-page.
  final String path;
}

/// The single source of truth for Home's service shortcuts.
///
/// Order is intentional: Flights, Hotels (labelled "Stays"), Cars, Packages.
///
/// **OWNER DECISION (2026-11):** the Trips tile is gone from the quick-action
/// bar — My Trips stays reachable from Profile (and the Bag route), so the row
/// is no longer the only way in. [HomeAction.trips] and its in-page branch are
/// deliberately KEPT: removing them would break the selected-state persistence
/// and the existing `home-trips-content` contract for no gain.
List<HomeActionDefinition> homeActionDefinitions(AppLocalizations l10n) {
  return <HomeActionDefinition>[
    HomeActionDefinition(
      action: HomeAction.flights,
      label: l10n.searchFlights,
      icon: Icons.flight_rounded,
      path: '/flights',
    ),
    HomeActionDefinition(
      action: HomeAction.hotels,
      label: l10n.searchHotels,
      icon: Icons.home_rounded,
      path: '/hotels',
    ),
    HomeActionDefinition(
      action: HomeAction.cars,
      label: l10n.searchCars,
      icon: Icons.directions_car_rounded,
      path: '/cars',
    ),
    HomeActionDefinition(
      action: HomeAction.activities,
      label: l10n.homeNavActivities,
      icon: Icons.beach_access_rounded,
      path: '/packages',
    ),
  ];
}

/// The one glyph recipe shared by every Home service surface.
///
/// Owner follow-up (2026-11-27): the parasol is restored **only** on the
/// Activities/Packages quick-action tile. Every other surface (launcher,
/// splash, AI avatar, the in-app wordmark) keeps the white TokiGo brand with
/// no parasol, so the two assets live in separate files and cannot drift.
///
/// The parasol asset keeps transparent adaptive safe-zone padding, so it is
/// drawn larger than the slot: its opaque pixels occupy only the middle 510 of
/// 1024 rows. Material icons keep internal padding inside their 28dp box, so
/// the parasol's painted mark is reduced one step to 20dp, not the full box,
/// to keep it visually quieter than the 28dp Material icons.
/// looking oversized beside them. Every glyph box is centred in
/// [HomeActionTile.iconSlotHeight], and the label is lifted by the resulting
/// top offset, so the whole icon+label group — not just its layout box — is
/// centred in the 68dp tile while the 4dp gap stays on the shared box.
///
/// The old onboarding page also renders this same widget; it is no longer a
/// startup route, but sharing the recipe keeps any future host identical to
/// Home.
class HomeActionGlyph extends StatelessWidget {
  const HomeActionGlyph({
    super.key,
    required this.definition,
    required this.color,
    this.slotHeight = HomeActionTile.iconSlotHeight,
    this.glyphSize = HomeActionTile.iconSize,
  });

  /// Parasol asset used **only** by the Activities/Packages quick action.
  ///
  /// Kept in dedicated files so restoring the mascot here cannot put it back
  /// on the splash, launcher or AI avatar (those use the white wordmark).
  static String parasolAsset(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? 'assets/icon/packages_parasol_dark_1024.png'
      : 'assets/icon/packages_parasol_1024.png';

  /// Opaque pixel bounds of the parasol master inside its 1024dp canvas.
  /// Centring the canvas therefore centres the visible mark too.
  static const double parasolVisibleTopFraction = 257 / 1024;
  static const double parasolVisibleBottomFraction = 767 / 1024;

  /// Painted height of the parasol.
  ///
  /// A 28dp Material icon box still has internal padding, so its visible mark
  /// is optically smaller. Owner follow-up: match that optical size, not the
  /// nominal box, so Packages does not read as the largest tile.
  static const double parasolVisibleSize = 20;

  /// Canvas size needed for the opaque parasol to be [parasolVisibleSize].
  static const double parasolRenderSize =
      parasolVisibleSize /
      (parasolVisibleBottomFraction - parasolVisibleTopFraction);

  final HomeActionDefinition definition;
  final Color color;
  final double slotHeight;
  final double glyphSize;

  @override
  Widget build(BuildContext context) {
    final double visibleFraction =
        parasolVisibleBottomFraction - parasolVisibleTopFraction;
    return SizedBox(
      height: slotHeight,
      child: Center(
        child: definition.action == HomeAction.activities
            ? Transform.scale(
                // The asset stays 42dp in layout; only its painted pixels grow
                // to the 20dp optical size requested for the Packages glyph.
                scale: parasolVisibleSize / (visibleFraction * slotHeight),
                child: Image.asset(
                  parasolAsset(context),
                  width: slotHeight,
                  height: slotHeight,
                  fit: BoxFit.contain,
                  color: color,
                  colorBlendMode: BlendMode.srcIn,
                ),
              )
            : Icon(definition.icon, size: glyphSize, color: color),
      ),
    );
  }
}

/// Home shortcuts for travel services: pure-white tiles with monochrome
/// ink glyphs and a tactile pressed state, sitting quietly under the
/// photo hero.
///
/// On Home these tiles are a CONTENT SWITCHER, not navigation: when
/// [onActionSelected] is supplied the tile reports the tapped [HomeAction] and
/// the Home route swaps its in-page content. The legacy push behaviour is kept
/// only for standalone hosts/tests that do not provide a callback.
class HomeNavButtons extends StatelessWidget {
  const HomeNavButtons({
    super.key,
    this.searchContext,
    this.selectedAction,
    this.onActionSelected,
  });

  /// Phase 4A — the traveller's travel context (mood, city, country, airport,
  /// budget) handed to the search surface the tile opens. Null keeps the
  /// previous behaviour (an empty search form).
  final SearchContext? searchContext;

  /// The action whose content is currently displayed inside Home.
  final HomeAction? selectedAction;

  /// Switches the in-page Home content instead of pushing a route.
  final ValueChanged<HomeAction>? onActionSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = homeActionDefinitions(l10n);

    // Four equal, responsive tiles: `Expanded` shares whatever width the
    // screen leaves after the gutters, so the row never overflows and the
    // spacing stays balanced from 320pt phones up.
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: HomeActionTile(
              definition: items[i],
              searchContext: searchContext,
              selected: selectedAction == items[i].action,
              onActionSelected: onActionSelected,
            ),
          ),
        ],
      ],
    );
  }
}

/// The Home bottom action bar.
///
/// The same [HomeActionTile] cards sit in a single, centred row directly
/// above the persistent AI composer. The four cards keep equal widths and
/// equal gaps, with matching outer space on both sides. On narrow screens the
/// cards shrink evenly rather than overflowing the viewport.
class HomeActionBar extends StatelessWidget {
  const HomeActionBar({
    super.key,
    this.searchContext,
    this.selectedAction,
    this.onActionSelected,
    this.definitions,
  });

  /// Maximum tile width: square with [HomeActionTile.height], matching the
  /// tile's own proportions. The row may shrink tiles evenly on narrow screens.
  static const double cardWidth = HomeActionTile.height;

  /// Equal space between adjacent cards.
  static const double gap = AppSpacing.lg;

  /// The travel context handed to a legacy (non-switching) destination.
  final SearchContext? searchContext;

  /// The action whose content is currently displayed inside Home.
  final HomeAction? selectedAction;

  /// Switches the in-page Home content instead of pushing a route.
  final ValueChanged<HomeAction>? onActionSelected;

  /// Optional override for tests and future hosts. Null uses the canonical
  /// [homeActionDefinitions].
  final List<HomeActionDefinition>? definitions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<HomeActionDefinition> items =
        definitions ?? homeActionDefinitions(l10n);

    return SizedBox(
      height: HomeActionTile.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double availableTileWidth =
              (constraints.maxWidth - HomeActionBar.gap * (items.length - 1)) /
              items.length;
          final double tileWidth = availableTileWidth
              .clamp(0.0, HomeActionBar.cardWidth)
              .toDouble();
          return Row(
            key: const ValueKey<String>('home-action-bar'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int index = 0; index < items.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(width: HomeActionBar.gap),
                SizedBox(
                  width: tileWidth,
                  child: HomeActionTile(
                    definition: items[index],
                    searchContext: searchContext,
                    selected: selectedAction == items[index].action,
                    onActionSelected: onActionSelected,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// One pure-white service shortcut with a softly raised edge. Press
/// feedback depresses its face while preserving the native selection
/// haptic sent by [_tap].
class HomeActionTile extends StatefulWidget {
  const HomeActionTile({
    super.key,
    required this.definition,
    this.searchContext,
    this.selected = false,
    this.onActionSelected,
  });

  /// The tile height. Compact by design (23% shorter than the original 88dp
  /// card) while staying far above the 44dp minimum tap target.
  static const double height = 68;

  /// Glyph size — enlarged to 28px by owner request (2026-11-27).
  static const double iconSize = 28;

  /// Every tile reserves the same glyph slot. Material glyphs use the 28dp
  /// box; the parasol's opaque mark is 20dp, one step smaller than the icons.
  /// Both glyph boxes are centred in this slot.
  static const double iconSlotHeight = iconSize * 1.5;

  /// Gap between the visible glyph and its label.
  static const double iconLabelGap = AppSpacing.xs;

  /// Centring a 28dp glyph in a 42dp slot leaves 7dp above it. Lifting the
  /// label by that amount keeps the 4dp visible gap and centres the full
  /// icon+label group in the tile.
  static const double labelLift = (iconSlotHeight - iconSize) / 2;

  /// Label size from the spec (weight w600 comes from `captionSemibold`).
  static const double labelSize = 12;

  /// Fixed label row. Without it, `FittedBox` scales "Cars Rental" down more
  /// than "Stays", changing each tile's column height and pushing the four
  /// glyphs onto different centre lines.
  static const double labelSlotHeight = 16;

  final HomeActionDefinition definition;

  /// Phase 4A — the travel context handed to the search surface this tile
  /// opens (null = an empty search form).
  final SearchContext? searchContext;

  /// True when this tile's service content is displayed inside Home.
  final bool selected;

  /// When non-null, tapping switches Home content instead of navigating.
  final ValueChanged<HomeAction>? onActionSelected;

  @override
  State<HomeActionTile> createState() => _HomeActionTileState();
}

class _HomeActionTileState extends State<HomeActionTile> {
  bool _pressed = false;

  void _tapDown(TapDownDetails _) => setState(() => _pressed = true);

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).brightness == Brightness.dark
        ? AppTypography.forDark()
        : AppTypography.forLight();
    final bool isDark = HomeDesignTokens.isDark(context);
    final selected = widget.selected;
    final definition = widget.definition;
    // Pure white in the light canvas (the token's surface step), ink
    // glyphs/labels for every service — monochrome chrome under the
    // colourful hero photograph, per the design system.
    final Color ink = HomeDesignTokens.accentOf(context);
    final Color faceColor = _pressed
        ? HomeDesignTokens.pressedSurfaceOf(context)
        : HomeDesignTokens.surfaceOf(context);
    final BorderRadius borderRadius = AppRadius.lgBorder;

    return Semantics(
      button: true,
      selected: selected,
      label: definition.label,
      child: GestureDetector(
        key: ValueKey<String>('home-action-${definition.action.id}'),
        onTapDown: _tapDown,
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _tap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _pressed ? 0.955 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: Transform.translate(
            offset: Offset(0, _pressed ? 2 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              height: HomeActionTile.height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[faceColor, faceColor],
                ),
                borderRadius: borderRadius,
                border: Border.all(
                  color: selected
                      ? ink
                      : HomeDesignTokens.borderOf(context),
                  width: selected ? 2 : 1,
                ),
                boxShadow: _pressed
                    ? <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.24 : 0.08,
                          ),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.30 : 0.08,
                          ),
                          blurRadius: 11,
                          offset: const Offset(0, 5),
                        ),
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  HomeActionGlyph(definition: definition, color: ink),
                  const SizedBox(height: HomeActionTile.iconLabelGap),
                  Transform.translate(
                    offset: const Offset(0, -HomeActionTile.labelLift),
                    child: SizedBox(
                      key: ValueKey<String>(
                        'home-action-label-${definition.action.id}',
                      ),
                      height: HomeActionTile.labelSlotHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Center(
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                definition.label,
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: typography.captionSemibold.copyWith(
                                  fontSize: HomeActionTile.labelSize,
                                  color: ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _tap() {
    HapticFeedback.selectionClick();
    final onActionSelected = widget.onActionSelected;
    if (onActionSelected != null) {
      onActionSelected(widget.definition.action);
      return;
    }
    context.push(
      widget.definition.path,
      extra: widget.searchContext == null
          ? null
          : <String, dynamic>{'context': widget.searchContext!.toMap()},
    );
  }
}
