import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pixipop/main.dart'; // غيرت الاسم عشان يطابق pubspec.yaml

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PixiPopApp());

    // Check if HomeScreen title is found
    expect(find.text('PixiPop'), findsOneWidget);
    
    // Check if the Upload Image button exists
    expect(find.text('Upload Image'), findsOneWidget);

    // Check if the Take Photo button exists
    expect(find.text('Take Photo'), findsOneWidget);
  });
}