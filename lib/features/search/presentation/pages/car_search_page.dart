import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tokigo/core/domain/models/search/car_search_params.dart';
import 'package:tokigo/core/domain/models/offers/car_offer.dart';
import 'package:tokigo/features/search/application/providers/hotel_car_providers.dart';
import 'package:tokigo/features/search/application/controllers/car_search_controller.dart';
import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/ui/app_button.dart';
import 'package:tokigo/features/search/presentation/widgets/search_scaffold.dart';
import 'package:tokigo/features/search/presentation/widgets/search_states_view.dart';
import 'package:tokigo/features/search/presentation/widgets/destination_picker_sheet.dart';
import 'package:tokigo/features/search/presentation/widgets/car_search_card.dart';
import 'package:tokigo/features/search/domain/sort_option.dart';
import 'package:tokigo/features/search/application/search_facets.dart';
import 'package:tokigo/features/search/application/search_results_processing.dart';
import 'package:tokigo/features/search/domain/search_filters.dart';
import 'package:tokigo/features/search/presentation/widgets/filter_panel.dart';
import 'package:tokigo/l10n/app_localizations.dart';

/// Phase 3C — per-vertical sort/filters state (cars).
final carSortProvider = StateProvider<SortOption>(
  (ref) => SortOption.recommended,
);
final carFiltersProvider = StateProvider<SearchFilters>(
  (ref) => const SearchFilters(),
);

/// Sort choices offered on the car surface. Labels are localized where the
/// chips are built — never compared as display strings.
enum _CarSort { recommended, cheapest, topRated }

/// Transmission choices; [any] means "no constraint" (the provider receives
/// null).
enum _CarTransmission { any, automatic, manual }

class CarSearchPage extends ConsumerStatefulWidget {
  const CarSearchPage({super.key, this.embedded = false, this.bottomPadding = 0});

  /// Renders the existing car content inside Home's single Scaffold instead
  /// of its own route-level Scaffold.
  final bool embedded;

  /// Extra space reserved under the scroll content, e.g. Home's floating AI
  /// composer, so the last result is never hidden behind it.
  final double bottomPadding;

  @override
  ConsumerState<CarSearchPage> createState() => _CarSearchPageState();
}

class _CarSearchPageState extends ConsumerState<CarSearchPage> {
  final _pickupCtrl = TextEditingController();
  final _dropoffCtrl = TextEditingController();
  final _pickupDateCtrl = TextEditingController();
  final _dropoffDateCtrl = TextEditingController();

  DateTime _pickupDate = DateTime.now().add(const Duration(days: 1));
  DateTime _dropoffDate = DateTime.now().add(const Duration(days: 2));
  _CarTransmission _transmission = _CarTransmission.any;

  CarSearchParams? _lastParams;

  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    _pickupDateCtrl.text = DateFormat('EEE, MMM d').format(_pickupDate);
    _dropoffDateCtrl.text = DateFormat('EEE, MMM d').format(_dropoffDate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    // Pre-fill from navigation extras — must read the router AFTER
    // initState completes (inherited widgets are legal here). Embedded Home
    // content may have no router state at all.
    final router = GoRouter.maybeOf(context);
    final extra = router == null
        ? null
        : GoRouterState.of(context).extra as Map<String, dynamic>?;
    if (extra != null) {
      _pickupCtrl.text = extra['pickupLocation']?.toString() ?? '';
      _dropoffCtrl.text = extra['dropoffLocation']?.toString() ?? '';
      final initialPickupDate = extra['pickupDate'] as DateTime?;
      if (initialPickupDate != null) {
        _pickupDate = initialPickupDate;
        _pickupDateCtrl.text = DateFormat('EEE, MMM d').format(_pickupDate);
      }
    }
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _dropoffCtrl.dispose();
    _pickupDateCtrl.dispose();
    _dropoffDateCtrl.dispose();
    super.dispose();
  }

  void _pickPickupLocation() {
    final l10n = AppLocalizations.of(context)!;
    showPickerSheet(
      context,
      title: l10n.carPickupLocation,
      entries: kCities,
      customEntryBuilder: cityEntryForQuery,
      onSelected: (entry) => setState(() => _pickupCtrl.text = entry.name),
    );
  }

  void _pickDropoffLocation() {
    final l10n = AppLocalizations.of(context)!;
    showPickerSheet(
      context,
      title: l10n.carDropoffLocation,
      entries: kCities,
      customEntryBuilder: cityEntryForQuery,
      onSelected: (entry) => setState(() => _dropoffCtrl.text = entry.name),
    );
  }

  Future<void> _pickPickupDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        _pickupDate = d;
        if (_dropoffDate.isBefore(_pickupDate)) {
          _dropoffDate = _pickupDate.add(const Duration(days: 1));
          _dropoffDateCtrl.text = DateFormat('EEE, MMM d').format(_dropoffDate);
        }
        _pickupDateCtrl.text = DateFormat('EEE, MMM d').format(_pickupDate);
      });
    }
  }

  Future<void> _pickDropoffDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dropoffDate,
      firstDate: _pickupDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        _dropoffDate = d;
        _dropoffDateCtrl.text = DateFormat('EEE, MMM d').format(_dropoffDate);
      });
    }
  }

  void _search() {
    final params = CarSearchParams(
      pickupLocation: _pickupCtrl.text,
      dropoffLocation: _dropoffCtrl.text,
      pickupDateTime: _pickupDate,
      dropoffDateTime: _dropoffDate,
      transmission: switch (_transmission) {
        _CarTransmission.any => null,
        _CarTransmission.automatic => 'automatic',
        _CarTransmission.manual => 'manual',
      },
    );
    _lastParams = params;
    ref.read(carSearchControllerProvider.notifier).search(params);
  }

  void _retry() {
    final params = _lastParams;
    if (params != null) {
      ref.read(carSearchControllerProvider.notifier).search(params);
    }
  }

  /// Phase 3C — shared sort/filter controls (same visual language as
  /// flights/hotels).
  _CarSort _sort = _CarSort.recommended;

  SortOption get _sortOption => switch (_sort) {
    _CarSort.recommended => SortOption.recommended,
    _CarSort.cheapest => SortOption.priceLowHigh,
    _CarSort.topRated => SortOption.rating,
  };

  void _selectSort(_CarSort sort) {
    setState(() => _sort = sort);
    ref.read(carSortProvider.notifier).state = _sortOption;
  }

  void _showFilters() {
    final results = ref.read(carSearchControllerProvider).results;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      builder: (_) => FilterPanel(
        filters: ref.read(carFiltersProvider),
        onChanged: (f) => ref.read(carFiltersProvider.notifier).state = f,
        // Only what these results really contain.
        priceFacet: priceFacetOf(results),
        transmissions: transmissionsOf(results),
        showSeats: true,
        showTransmission: true,
      ),
    );
  }

  Widget _buildSortAndFilters() {
    final l10n = AppLocalizations.of(context)!;
    final filters = ref.watch(carFiltersProvider);
    return SortChipsRow<_CarSort>(
      options: _CarSort.values,
      selected: _sort,
      labelOf: (sort) => switch (sort) {
        _CarSort.recommended => l10n.sortRecommended,
        _CarSort.cheapest => l10n.sortCheapest,
        _CarSort.topRated => l10n.sortTopRated,
      },
      onSelected: _selectSort,
      filtersLabel: l10n.filtersAction,
      filtersActive: !filters.isEmpty,
      onFilters: _showFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // ── Honest gate (owner decision, 2026-10-18/19) ────────────────────────
    // The app must never display a fabricated price or image. The car vendor is
    // deliberately not chosen yet, and the only adapter behind the CarProvider
    // contract (the backend's `mock.car.provider.ts`) now answers every search
    // with an explicit "no provider connected" and ZERO vehicles — the invented
    // catalogue it used to return was removed on 2026-10-19. Since there is no
    // real inventory to search, this surface states the truth instead — and the
    // whole search flow below (form, controller, results, sort/filters) is kept
    // intact for the day a real vendor adapter is configured: flip
    // [_carRentalLive] and it returns.
    if (!_carRentalLive) {
      return SearchScaffold(
        subtitle: l10n.carsSubtitle,
        embedded: widget.embedded,
        bottomPadding: widget.bottomPadding,
        form: const SizedBox.shrink(),
        body: Column(
          children: <Widget>[
            SearchStatesView.idle(
              icon: Icons.directions_car_outlined,
              title: l10n.carsUnavailableTitle,
              body: l10n.carsUnavailableBody,
            ),
            // Two real destinations instead of a dead end. Inset + a clear gap:
            // two full-bleed tinted bars stacked edge-to-edge read as one blob.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                children: <Widget>[
                  AppButton(
                    label: l10n.findFlights,
                    type: AppButtonType.secondary,
                    onPressed: () => context.push('/flights'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.findHotels,
                    type: AppButtonType.secondary,
                    onPressed: () => context.push('/hotels'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final state = ref.watch(carSearchControllerProvider);
    final List<CarOffer> visible = state.status == CarSearchStatus.success
        ? _visibleCars(state)
        : const <CarOffer>[];
    // Same guard as hotels/flights: a long live inventory must not build every
    // card (and every photo) before the user scrolls.
    final bool lazyResults = visible.length > kSearchLazyResultsThreshold;

    return SearchScaffold(
      subtitle: l10n.carsLiveSubtitle,
      embedded: widget.embedded,
      bottomPadding: widget.bottomPadding,
      form: _buildForm(),
      bottomContent: _buildSortAndFilters(),
      body: lazyResults ? const SizedBox.shrink() : _buildResults(state),
      bodySlivers: lazyResults
          ? <Widget>[
              SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final offer = visible[index];
                  return CarSearchCard(
                    offer: offer,
                    onTap: () => context.push('/offer-details', extra: offer),
                  );
                },
              ),
            ]
          : null,
    );
  }

  /// Filter + sort the returned cars once, shared by the eager and lazy paths.
  List<CarOffer> _visibleCars(CarSearchState state) {
    if (state.status != CarSearchStatus.success) return const <CarOffer>[];
    return sortCarResults(
      applyCarFilters(state.results, ref.watch(carFiltersProvider)),
      ref.read(carSortProvider),
    );
  }

  /// Whether the car-rental vertical is backed by a REAL vendor adapter.
  ///
  /// A getter, not a `const`, on purpose: a constant condition would make the
  /// whole search flow below look like dead code to the analyzer.
  static bool get _carRentalLive => false;

  // ── Form ────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchFieldInput(
          icon: Icons.location_on_outlined,
          label: l10n.carPickupLocation,
          hint: l10n.selectAction,
          controller: _pickupCtrl,
          readOnly: true,
          onTap: _pickPickupLocation,
        ),
        const SizedBox(height: AppSpacing.sm),
        SearchFieldInput(
          icon: Icons.flag_outlined,
          label: l10n.carDropoffLocation,
          hint: l10n.selectAction,
          controller: _dropoffCtrl,
          readOnly: true,
          onTap: _pickDropoffLocation,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: SearchFieldInput(
                icon: Icons.calendar_today_outlined,
                label: l10n.carPickUpShort,
                hint: l10n.pickDateHint,
                controller: _pickupDateCtrl,
                readOnly: true,
                onTap: _pickPickupDate,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SearchFieldInput(
                icon: Icons.calendar_today_outlined,
                label: l10n.carDropOffShort,
                hint: l10n.pickDateHint,
                controller: _dropoffDateCtrl,
                readOnly: true,
                onTap: _pickDropoffDate,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildTransmissionChips(),
        const SizedBox(height: AppSpacing.sm),
        SearchSubmitButton(label: l10n.carSearchCta, onPressed: _search),
      ],
    );
  }

  Widget _buildTransmissionChips() {
    final l10n = AppLocalizations.of(context)!;
    String labelOf(_CarTransmission option) => switch (option) {
      _CarTransmission.any => l10n.filterAny,
      _CarTransmission.automatic => l10n.carTransmissionAutomatic,
      _CarTransmission.manual => l10n.carTransmissionManual,
    };
    return Row(
      children: [
        for (final (index, option) in _CarTransmission.values.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.sm),
          SearchChoiceChip(
            label: labelOf(option),
            selected: option == _transmission,
            onTap: () => setState(() => _transmission = option),
          ),
        ],
      ],
    );
  }

  // ── Results ─────────────────────────────────────────────────────────────
  Widget _buildResults(CarSearchState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.status) {
      case CarSearchStatus.idle:
        return SearchStatesView.idle(
          icon: Icons.directions_car_outlined,
          title: l10n.carFindYourRide,
          body: l10n.carIdleBody,
        );
      case CarSearchStatus.loading:
        return const SearchStatesView.loading(
          skeleton: Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: CarSearchCard.loading(),
          ),
        );
      case CarSearchStatus.success:
        // Phase 3C — provider-safe post-processing (filter then sort the
        // returned list; provider order = "recommended").
        final filters = ref.watch(carFiltersProvider);
        final visible = sortCarResults(
          applyCarFilters(state.results, filters),
          ref.read(carSortProvider),
        );
        if (visible.isEmpty && state.results.isNotEmpty) {
          return SearchStatesView.empty(
            icon: Icons.filter_alt_off_outlined,
            title: l10n.carNoMatchesTitle,
            body: l10n.carNoMatchesBody,
          );
        }
        return Column(
          children: [
            for (final offer in visible)
              CarSearchCard(
                offer: offer,
                onTap: () => context.push('/offer-details', extra: offer),
              ),
          ],
        );
      case CarSearchStatus.empty:
        return SearchStatesView.empty(
          icon: Icons.search_off_rounded,
          title: l10n.carNoCarsTitle,
          body: l10n.carNoCarsBody,
        );
      case CarSearchStatus.error:
        return SearchStatesView.error(
          title: l10n.carConnectionErrorTitle,
          body: state.errorMessage ?? l10n.searchErrorBody,
          onAction: _retry,
        );
    }
  }
}
