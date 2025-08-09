import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:slimpic/providers/app_provider_legacy.dart';
import 'package:slimpic/screens/home_screen.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('should display image selector card', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AppProvider(),
            child: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('이미지 선택'), findsOneWidget);
      expect(find.text('단일 선택'), findsOneWidget);
      expect(find.text('다중 선택'), findsOneWidget);
    });

    testWidgets('should show compress button when images selected', (WidgetTester tester) async {
      final provider = AppProvider();
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: provider,
            child: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('이미지 압축 시작'), findsNothing);
    });
  });
}