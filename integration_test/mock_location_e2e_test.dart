import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import 'package:location_app/main.dart';
import 'package:location_app/providers/location_provider.dart';

/// E2E test: Set mock location to New York → map moves to New York
///           → clear mock → map returns to real GPS
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Mock Location E2E Flow', () {
    testWidgets(
      'Set mock to New York → verify map → clear mock → verify reset',
      (tester) async {
        // Launch the full app
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        // ── Step 1: Navigate to Mock Location tab ──
        await tester.tap(find.text('Mock Location'));
        await tester.pumpAndSettle();

        // ── Step 2: Enable mock mode ──
        final mockToggle = find.byType(SwitchListTile);
        await tester.ensureVisible(mockToggle);
        await tester.pumpAndSettle();
        await tester.tap(mockToggle);
        await tester.pumpAndSettle();

        // Verify mock mode is ON
        expect(find.text('Preset Locations'), findsOneWidget);

        // ── Step 3: Select "New York" preset ──
        final newYorkTile = find.text('New York');
        await tester.ensureVisible(newYorkTile);
        await tester.pumpAndSettle();
        await tester.tap(newYorkTile);
        await tester.pumpAndSettle();

        // Verify snackbar confirmation
        expect(find.text('Location set to New York'), findsOneWidget);

        // Verify coordinates in Current Location card (exact text match)
        expect(find.text('Lat: 40.712800'), findsOneWidget);
        expect(find.text('Lng: -74.006000'), findsOneWidget);

        // ── Step 4: Navigate to Home tab to verify map ──
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();

        // Verify mock mode indicator chip in app bar
        expect(find.text('MOCK'), findsOneWidget);

        // Verify info bar shows New York coordinates
        expect(find.textContaining('40.712800'), findsOneWidget);
        expect(find.textContaining('-74.006000'), findsOneWidget);

        // Verify MOCKED badge in info bar
        expect(find.text('MOCKED'), findsOneWidget);

        // Verify orange pin (mock location marker)
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Icon &&
                widget.icon == Icons.location_pin &&
                widget.color == Colors.orange,
          ),
          findsOneWidget,
        );

        // Verify provider state directly
        final provider = tester
            .element(find.byType(MaterialApp))
            .read<LocationProvider>();
        expect(provider.currentLocation, isNotNull);
        expect(provider.currentLocation!.latitude, closeTo(40.7128, 0.001));
        expect(provider.currentLocation!.longitude, closeTo(-74.0060, 0.001));
        expect(provider.currentLocation!.isMocked, isTrue);

        // ── Step 5: Navigate back to Mock Location and disable mock mode ──
        await tester.tap(find.text('Mock Location'));
        await tester.pumpAndSettle();

        // Scroll to top and toggle mock mode OFF
        final mockToggleOff = find.byType(SwitchListTile);
        await tester.ensureVisible(mockToggleOff);
        await tester.pumpAndSettle();
        await tester.tap(mockToggleOff);
        await tester.pumpAndSettle();

        // Verify mock mode is OFF — presets gone
        expect(find.text('Preset Locations'), findsNothing);

        // ── Step 6: Navigate to Home tab to verify mock cleared ──
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();

        // MOCK chip should be gone
        expect(find.text('MOCK'), findsNothing);

        // MOCKED badge should be gone
        expect(find.text('MOCKED'), findsNothing);

        // Orange pin should be gone
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Icon &&
                widget.icon == Icons.location_pin &&
                widget.color == Colors.orange,
          ),
          findsNothing,
        );

        // Provider state should be reset
        expect(provider.isMockMode, isFalse);
        expect(provider.currentLocation, isNull);
      },
    );

    testWidgets(
      'Set mock to New York via coordinate input → verify → clear',
      (tester) async {
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        // Navigate to Mock Location tab
        await tester.tap(find.text('Mock Location'));
        await tester.pumpAndSettle();

        // Enable mock mode
        final toggle = find.byType(SwitchListTile);
        await tester.ensureVisible(toggle);
        await tester.pumpAndSettle();
        await tester.tap(toggle);
        await tester.pumpAndSettle();

        // ── Enter coordinates manually ──
        final manualHeader = find.text('Manual Coordinates');
        await tester.ensureVisible(manualHeader);
        await tester.pumpAndSettle();

        final latField = find.widgetWithText(TextFormField, 'Latitude');
        final lngField = find.widgetWithText(TextFormField, 'Longitude');

        expect(latField, findsOneWidget);
        expect(lngField, findsOneWidget);

        await tester.enterText(latField, '40.7128');
        await tester.enterText(lngField, '-74.0060');

        // Tap "Set Mock Location" button
        final setButton =
            find.widgetWithText(ElevatedButton, 'Set Mock Location');
        await tester.ensureVisible(setButton);
        await tester.pumpAndSettle();
        await tester.tap(setButton);
        await tester.pumpAndSettle();

        // Verify coordinates in current location card
        final latText = find.text('Lat: 40.712800');
        await tester.ensureVisible(latText);
        expect(latText, findsOneWidget);
        expect(find.text('Lng: -74.006000'), findsOneWidget);

        // Navigate to Home tab
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();

        // Verify mock indicator
        expect(find.text('MOCK'), findsOneWidget);
        expect(find.textContaining('40.712800'), findsOneWidget);

        // Navigate back and disable
        await tester.tap(find.text('Mock Location'));
        await tester.pumpAndSettle();

        final toggleOff = find.byType(SwitchListTile);
        await tester.ensureVisible(toggleOff);
        await tester.pumpAndSettle();
        await tester.tap(toggleOff);
        await tester.pumpAndSettle();

        // Verify cleared on Home
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.text('MOCK'), findsNothing);
      },
    );
  });
}
