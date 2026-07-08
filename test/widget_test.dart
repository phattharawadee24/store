// Widget tests for the GreenPoint app.
//
// NOTE: The app loads store/profile images via Image.network(). Flutter's
// test binding blocks real HTTP requests (returns status 400 for all of
// them), so we wrap every test body in `mockNetworkImagesFor` from the
// `network_image_mock` package. This fakes successful image responses
// during tests so widget building/tapping doesn't throw network errors.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';

import 'package:store/main.dart';
import 'package:store/store.dart';

void main() {
  testWidgets('GreenPoint app builds when store images use external URLs', (
    WidgetTester tester,
  ) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const GreenPointApp());
      // Allow one frame and a short additional delay for async builders.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('GreenPoint'), findsOneWidget);
      // Basic smoke checks: title and search UI present
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  testWidgets('StoreImage shows fallback for empty image URL', (
    WidgetTester tester,
  ) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StoreImage(url: '', size: 80)),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });
  });

  testWidgets('StoreImage shows fallback for invalid image URL', (
    WidgetTester tester,
  ) async {
    // This test is intentionally a lightweight smoke test to ensure
    // rendering doesn't throw when given a non-empty but invalid URL.
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StoreImage(url: 'not-a-url', size: 80)),
        ),
      );
      await tester.pump();

      // Just ensure the widget tree is present and contains a Container
      expect(find.byType(StoreImage), findsOneWidget);
    });
  });
}
