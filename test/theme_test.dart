import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_agri_app/core/app_theme.dart';
import 'package:smart_agri_app/widgets/common_widgets.dart';

void main() {
  testWidgets('dark segmented selector keeps selected text readable', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final theme = AppTheme.dark();

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: SegmentedSelector(
              items: const ['Live', 'History'],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    final selectedText = tester.widget<Text>(find.text('Live'));
    expect(selectedText.style?.color, theme.colorScheme.onPrimary);
    expect(selectedText.style?.color, isNot(Colors.white));
  });
}
