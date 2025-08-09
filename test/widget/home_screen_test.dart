import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:slimpic/providers/image_selection_provider.dart';
import 'package:slimpic/providers/compression_provider.dart';
import 'package:slimpic/providers/settings_provider.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/screens/home_screen.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('should display image selector card', (WidgetTester tester) async {
      final repository = ImageRepositoryImpl();
      
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => ImageSelectionProvider(repository)),
              ChangeNotifierProvider(create: (_) => CompressionProvider(repository)),
              ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ],
            child: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('이미지 선택'), findsOneWidget);
      expect(find.text('단일 선택'), findsOneWidget);
      expect(find.text('다중 선택 (5개)'), findsOneWidget);
    });

    testWidgets('should display app header', (WidgetTester tester) async {
      final repository = ImageRepositoryImpl();
      
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => ImageSelectionProvider(repository)),
              ChangeNotifierProvider(create: (_) => CompressionProvider(repository)),
              ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ],
            child: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('이미지 압축'), findsOneWidget);
    });
  });
}