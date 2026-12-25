import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video/app/video_app.dart';

void main() {
  testWidgets('empty username shows a validation message', (tester) async {
    await tester.pumpWidget(const VideoApp(isLoggedIn: false));

    final button = find.byType(ElevatedButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Ulanyjy adyňyz girizilmeli!'), findsOneWidget);
  });
}
