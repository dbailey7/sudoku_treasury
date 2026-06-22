import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_treasury/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuTreasuryApp());
    expect(find.byType(SudokuTreasuryApp), findsOneWidget);
  });
}
