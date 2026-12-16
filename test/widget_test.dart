// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:parklink/main.dart';
import 'package:parklink/data/services/storage_service.dart';

void main() {
  testWidgets('ParkLink app builds', (WidgetTester tester) async {
    await tester.pumpWidget(ParkLinkApp(storage: StorageService()));
    await tester.pump();

    expect(find.byType(ParkLinkApp), findsOneWidget);
  });
}
