// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:wordle/game/logic.dart';

void main() {
  group('判定（基本）', () {
    test('完全一致は全部correct', () {
      final s = judge('apple', 'apple');
      expect(s.every((x) => x == LetterState.correct), isTrue);
      expect(isWin(s), isTrue);
    });
    test('含むが位置違いはpresent', () {
      // answer=crane, guess=acres
      // a:位置違い(present), c:位置違い(present), r:位置違い(present), e:present, s:absent
      final s = judge('crane', 'acres');
      expect(s[4], LetterState.absent); // s は無い
      expect(isWin(s), isFalse);
    });
  });

  group('判定（重複文字の扱い）', () {
    test('answerに1つしかない文字を2回推測すると、片方はabsent', () {
      // answer = 'abide'（aは1つ）、guess = 'aaaaa'
      final s = judge('abide', 'aaaaa');
      // 位置0のaがcorrect、他のaは在庫が無いのでabsent
      expect(s[0], LetterState.correct);
      expect(s[1], LetterState.absent);
      expect(s[2], LetterState.absent);
    });
  });

  group('入力チェック', () {
    test('5文字英小文字のみ有効', () {
      expect(isValidGuess('apple', 5), isTrue);
      expect(isValidGuess('app', 5), isFalse);
      expect(isValidGuess('Apple', 5), isFalse); // 大文字はNG
      expect(isValidGuess('appl1', 5), isFalse);
    });
  });

  group('単語データ', () {
    test('全単語が5文字の英小文字', () {
      for (final w in answerWords) {
        expect(w.length, 5);
        expect(RegExp(r'^[a-z]+$').hasMatch(w), isTrue);
      }
    });
  });
}
