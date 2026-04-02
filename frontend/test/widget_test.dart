import 'package:flutter_test/flutter_test.dart';

import 'package:chat_app/main.dart';

void main() {
  testWidgets('App should render splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ChatApp());
    expect(find.text('ChatApp'), findsOneWidget);
  });
}
