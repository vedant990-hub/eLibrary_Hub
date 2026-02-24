// Basic Flutter widget test for eLibrary Hub.

import 'package:flutter_test/flutter_test.dart';
import 'package:elib/main.dart';

void main() {
  testWidgets('App loads and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ELibraryApp());

    expect(find.text('eLibrary Hub'), findsOneWidget);
    expect(find.text('Discover Books'), findsOneWidget);
  });
}
