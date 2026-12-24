import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cargo_track/core/router/app_router.dart';

void main() {
  testWidgets('CargoTrack loading screen test', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteLoadingScreen(),
      ),
    );

    expect(
      find.byType(CircularProgressIndicator),
      findsOneWidget,
    );
  });
}