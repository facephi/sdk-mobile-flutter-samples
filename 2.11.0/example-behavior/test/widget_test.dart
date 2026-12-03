import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('widget_behavior');
  const okResponse = <String, dynamic>{
    'finishStatus': 1,
    'finishStatusDescription': 'STATUS_OK',
    'errorType': 'NO_ERROR',
    'errorMessage': '',
  };

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return okResponse;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('Login page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    await tester.pump();
    await tester.pump();

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Behavior 360 sample'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
