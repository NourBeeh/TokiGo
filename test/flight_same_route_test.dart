import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:tokigo/core/auth/auth_provider.dart';
import 'package:tokigo/core/theme/app_theme.dart';
import 'package:tokigo/features/home/providers/home_providers.dart';
import 'package:tokigo/features/search/presentation/pages/flight_search_page.dart';
import 'package:tokigo/features/search/presentation/widgets/destination_picker_sheet.dart';
import 'package:tokigo/l10n/app_localizations.dart';
import 'package:tokigo/shared/providers/locale_provider.dart';

/// A flight search whose origin and destination are the same airport must
/// be rejected with an explanation instead of firing a search.
void main() {
  group('isSameRouteCode', () {
    test('matches case- and whitespace-insensitively', () {
      expect(isSameRouteCode('CAI', 'cai'), isTrue);
      expect(isSameRouteCode(' DXB ', 'DXB'), isTrue);
    });

    test('different or empty endpoints are not the same route', () {
      expect(isSameRouteCode('CAI', 'DXB'), isFalse);
      expect(isSameRouteCode('', ''), isFalse);
      expect(isSameRouteCode('CAI', ''), isFalse);
    });
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        authUserProvider.overrideWith((ref) => null),
        geoCountryProvider.overrideWith((ref) async => null),
        currencyProvider.overrideWith(() => CurrencyController()),
      ],
    );
    addTearDown(container.dispose);

    final GoRouter router = GoRouter(
      initialLocation: '/flights',
      routes: <RouteBase>[
        GoRoute(
          path: '/flights',
          builder: (BuildContext context, GoRouterState state) =>
              const FlightSearchPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          locale: const Locale('en'),
          supportedLocales: const <Locale>[Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder fieldIcon(IconData icon) => find.byWidgetPredicate(
    (Widget widget) =>
        widget is Icon && widget.icon == icon && widget.size == 20,
  );

  testWidgets('same origin and destination is rejected with a message', (
    tester,
  ) async {
    await pumpPage(tester);

    // Origin: Cairo (CAI).
    await tester.tap(fieldIcon(Icons.flight_takeoff_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cairo International'));
    await tester.pumpAndSettle();

    // Destination: Cairo again (CAI).
    await tester.tap(fieldIcon(Icons.flight_land_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cairo International'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find flights'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(
      find.text('Choose a destination different from your departure airport.'),
      findsOneWidget,
    );
  });
}
