import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiit_quest/screens/community_page.dart';

void main() {
  testWidgets('CommunityPage UI Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MaterialApp(
      home: CommunityPage(),
    ));

    // Verify that the title is rendered.
    expect(find.text('Community Feed'), findsOneWidget);
  });
}
