import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:location_app/providers/location_provider.dart';
import 'package:location_app/features/mock_location/mock_location_screen.dart';
import 'package:location_app/features/mock_location/widgets/mock_toggle.dart';
import 'package:location_app/features/mock_location/widgets/coordinate_input.dart';
import 'package:location_app/features/mock_location/widgets/map_picker.dart';

void main() {
  group('MockLocationScreen', () {
    Widget createTestWidget() {
      return ChangeNotifierProvider(
        create: (_) => LocationProvider(useMock: true),
        child: const MaterialApp(
          home: MockLocationScreen(),
        ),
      );
    }

    testWidgets('renders mock toggle', (tester) async {
      await tester.pumpWidget(createTestWidget());
      expect(find.text('Mock Location Mode'), findsOneWidget);
    });

    testWidgets('shows coordinate input when mock mode is on', (tester) async {
      await tester.pumpWidget(createTestWidget());
      expect(find.text('Manual Coordinates'), findsOneWidget);
      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('Longitude'), findsOneWidget);
    });

    testWidgets('shows map picker when mock mode is on', (tester) async {
      await tester.pumpWidget(createTestWidget());
      expect(find.text('Tap Map to Set Location'), findsOneWidget);
      expect(find.byType(MapPicker), findsOneWidget);
    });

    testWidgets('shows preset locations when mock mode is on', (tester) async {
      await tester.pumpWidget(createTestWidget());
      expect(find.text('Preset Locations'), findsOneWidget);
      expect(find.text('ATS Bouquet'), findsOneWidget);
      expect(find.text('New York'), findsOneWidget);
      expect(find.text('Tokyo'), findsOneWidget);
    });

    testWidgets('shows route simulation card', (tester) async {
      await tester.pumpWidget(createTestWidget());
      expect(find.text('Route Simulation'), findsOneWidget);
      expect(find.text('Start Demo Route'), findsOneWidget);
    });
  });

  group('MockToggle', () {
    testWidgets('shows mock mode enabled state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MockToggle(
              isMockMode: true,
              onToggle: () {},
            ),
          ),
        ),
      );
      expect(find.text('Using fake location data'), findsOneWidget);
    });

    testWidgets('shows real GPS state when not mocked', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MockToggle(
              isMockMode: false,
              onToggle: () {},
            ),
          ),
        ),
      );
      expect(find.text('Using real GPS location'), findsOneWidget);
    });

    testWidgets('calls onToggle when tapped', (tester) async {
      bool toggled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MockToggle(
              isMockMode: false,
              onToggle: () => toggled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Switch));
      expect(toggled, true);
    });
  });

  group('MapPicker', () {
    testWidgets('renders with initial coordinates', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapPicker(
              initialLatitude: 40.7128,
              initialLongitude: -74.0060,
              onLocationPicked: (_, __) {},
            ),
          ),
        ),
      );

      expect(find.text('Tap Map to Set Location'), findsOneWidget);
      // Should show selected text since initial coords provided
      expect(find.textContaining('Selected:'), findsOneWidget);
    });

    testWidgets('renders without initial coordinates', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapPicker(
              onLocationPicked: (_, __) {},
            ),
          ),
        ),
      );

      expect(find.text('Tap Map to Set Location'), findsOneWidget);
      // No selected text since no coords
      expect(find.textContaining('Selected:'), findsNothing);
    });
  });

  group('CoordinateInput validation', () {
    testWidgets('validates latitude range', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoordinateInput(
              onSubmit: (_, __) {},
            ),
          ),
        ),
      );

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Latitude'), '100');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Longitude'), '50');
      await tester.tap(find.text('Set Mock Location'));
      await tester.pump();

      expect(find.text('Must be between -90 and 90'), findsOneWidget);
    });

    testWidgets('validates longitude range', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoordinateInput(
              onSubmit: (_, __) {},
            ),
          ),
        ),
      );

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Latitude'), '50');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Longitude'), '200');
      await tester.tap(find.text('Set Mock Location'));
      await tester.pump();

      expect(find.text('Must be between -180 and 180'), findsOneWidget);
    });

    testWidgets('calls onSubmit with valid coordinates', (tester) async {
      double? receivedLat;
      double? receivedLng;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoordinateInput(
              onSubmit: (lat, lng) {
                receivedLat = lat;
                receivedLng = lng;
              },
            ),
          ),
        ),
      );

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Latitude'), '40.7128');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Longitude'), '-74.006');
      await tester.tap(find.text('Set Mock Location'));
      await tester.pump();

      expect(receivedLat, 40.7128);
      expect(receivedLng, -74.006);
    });
  });
}
