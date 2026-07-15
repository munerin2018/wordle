// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:wordle/main.dart';

void main() {
  testWidgets('キーボードと案内が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const WordleApp());
    await tester.pump();

    expect(find.text('wordle'), findsOneWidget);
    expect(find.text('Enter'), findsOneWidget);
    expect(find.text('Q'), findsOneWidget); // 画面キーボード
  });
}
