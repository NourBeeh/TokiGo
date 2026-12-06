import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/theme/app_theme.dart';
import 'package:tokigo/features/search/presentation/widgets/destination_picker_sheet.dart';
import 'package:tokigo/l10n/app_localizations.dart';

void main() {
  group('expanded picker catalogs', () {
    test('airports cover far more than the original twenty', () {
      expect(kAirports.length, greaterThanOrEqualTo(55));

      final codes = kAirports.map((PickerEntry e) => e.code).toList();
      expect(codes.toSet().length, codes.length, reason: 'no duplicate codes');
      for (final code in codes) {
        expect(RegExp(r'^[A-Z]{3}$').hasMatch(code), isTrue, reason: code);
      }
      for (final entry in kAirports) {
        expect(entry.name.trim(), isNotEmpty, reason: entry.code);
        expect(entry.country?.trim(), isNotEmpty, reason: entry.code);
      }

      // Representative additions beyond the original list.
      for (final code in <String>[
        'AUH',
        'FRA',
        'MAD',
        'BCN',
        'LIS',
        'AMS',
        'PRG',
        'VIE',
        'ZRH',
        'CPH',
        'ARN',
        'HEL',
        'KEF',
        'NRT',
        'ICN',
        'PEK',
        'PVG',
        'HKG',
        'KUL',
        'DPS',
        'DEL',
        'LAX',
        'SFO',
        'MIA',
        'LAS',
        'CUN',
        'MEX',
        'GIG',
        'EZE',
        'LIM',
        'RAK',
        'CMN',
        'NBO',
        'CPT',
        'SYD',
        'AKL',
        'KWI',
        'BEY',
        'DMM',
        'MCT',
      ]) {
        expect(codes, contains(code), reason: 'missing airport $code');
      }
    });

    test('country suggestions resolve against the expanded airport list', () {
      expect(suggestedAirportForCountryCode('EG')?.code, 'CAI');
      expect(suggestedAirportForCountryCode('DE')?.code, 'FRA');
      expect(suggestedAirportForCountryCode('JP')?.code, 'HND');
      expect(suggestedAirportForCountryCode('AU')?.code, 'SYD');
    });

    test('cities are merged from the Explore catalog and backend cities', () {
      expect(kCities.length, greaterThanOrEqualTo(98));

      final names = kCities.map((PickerEntry e) => e.name).toList();
      final normalized = names
          .map((String n) => n.trim().toLowerCase())
          .toList();
      expect(
        normalized.toSet().length,
        normalized.length,
        reason: 'no duplicate city names',
      );

      for (final entry in kCities) {
        expect(entry.name.trim(), isNotEmpty);
        expect(entry.code.trim(), isNotEmpty, reason: entry.name);
        expect(
          entry.countryCode != null &&
              RegExp(r'^[A-Z]{2}$').hasMatch(entry.countryCode!),
          isTrue,
          reason: '${entry.name} countryCode=${entry.countryCode}',
        );
      }

      // Explore-catalog cities that were unreachable from search before.
      for (final name in <String>[
        'Marrakech',
        'Tokyo',
        'Sydney',
        'Cape Town',
        'Reykjavik',
        'Seoul',
      ]) {
        expect(names, contains(name), reason: 'missing city $name');
      }
      // Backend-canonical cities that are not in the Explore catalog.
      for (final name in <String>[
        'New Cairo',
        'Marsa Alam',
        'Marsa Matruh',
        'Mansoura',
        'Riyadh',
        'Jeddah',
        'Kuwait City',
        'Antalya',
      ]) {
        expect(names, contains(name), reason: 'missing backend city $name');
      }

      // The picker opens on Cairo (popular entries first, Cairo first there).
      expect(kCities.first.name, 'Cairo');
    });
  });

  group('custom entries for destinations outside the lists', () {
    test('airport query becomes an upper-case IATA entry', () {
      final entry = airportEntryForQuery('xyz');
      expect(entry, isNotNull);
      expect(entry!.code, 'XYZ');
      expect(entry.isCustom, isTrue);

      expect(airportEntryForQuery('dx'), isNull);
      expect(airportEntryForQuery('abcd'), isNull);
      expect(airportEntryForQuery('  '), isNull);
      expect(airportEntryForQuery('a1b'), isNull);
    });

    test('city query becomes a free-text entry', () {
      final entry = cityEntryForQuery('  Some   New Place ');
      expect(entry, isNotNull);
      expect(entry!.name, 'Some New Place');
      expect(entry.code, 'some new place');
      expect(entry.isCustom, isTrue);
      expect(cityEntryForQuery('   '), isNull);
    });

    test('an Arabic free-text city still gets a badge', () {
      final entry = cityEntryForQuery('الأقصر')!;
      expect(entry.name, 'الأقصر');
      expect(pickerBadgeFor(entry), isNotEmpty);
    });
  });

  group('custom entry tile in the picker UI', () {
    Future<void> pumpPicker(
      WidgetTester tester,
      List<PickerEntry> entries,
      PickerEntry? Function(String query)? builder,
      ValueChanged<PickerEntry> onSelected,
    ) async {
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
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showPickerSheet(
                    context,
                    title: 'Pick',
                    entries: entries,
                    customEntryBuilder: builder,
                    onSelected: onSelected,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('typed IATA code outside the list is selectable', (
      tester,
    ) async {
      PickerEntry? selected;
      await pumpPicker(tester, kAirports, airportEntryForQuery, (
        PickerEntry entry,
      ) {
        selected = entry;
      });

      await tester.enterText(find.byType(TextField).first, 'XYZ');
      await tester.pumpAndSettle();

      expect(find.text('Use entered value'), findsOneWidget);
      await tester.tap(find.text('Use entered value'));
      await tester.pumpAndSettle();

      expect(selected?.code, 'XYZ');
      expect(selected?.isCustom, isTrue);
    });

    testWidgets('typed city outside the list is selectable', (tester) async {
      PickerEntry? selected;
      await pumpPicker(tester, kCities, cityEntryForQuery, (PickerEntry entry) {
        selected = entry;
      });

      await tester.enterText(find.byType(TextField).first, 'Some New Place');
      await tester.pumpAndSettle();

      expect(find.text('Some New Place'), findsWidgets);
      expect(find.text('Use entered value'), findsOneWidget);
      await tester.tap(find.text('Use entered value'));
      await tester.pumpAndSettle();

      expect(selected?.name, 'Some New Place');
      expect(selected?.isCustom, isTrue);
    });

    testWidgets('Arabic query matches a newly added catalog city', (
      tester,
    ) async {
      await pumpPicker(tester, kCities, cityEntryForQuery, (_) {});

      await tester.enterText(find.byType(TextField).first, 'طوكيو');
      await tester.pumpAndSettle();

      expect(find.text('Tokyo'), findsOneWidget);
    });
  });
}
