// =============================================================
// logic.dart
// Wordle の計算部分（純粋なロジック）。
//   ・答えの単語リスト
//   ・推測の各文字の判定（正解=位置も合う / 含む=位置違い / 不在）
//     ※同じ文字が複数あるときの扱いも正しく行う
//   ・入力チェック・勝敗
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

class WordleConfig {
  static const int length = 5; // 単語の文字数
  static const int maxTries = 6; // 挑戦回数
}

// 各文字の判定結果。
//   correct … 文字も位置も合っている（緑）
//   present … 文字は含まれるが位置が違う（黄）
//   absent  … 含まれない（灰）
enum LetterState { correct, present, absent }

// 出題する5文字の英単語（小文字）。
const List<String> answerWords = [
  'apple', 'brave', 'crane', 'doubt', 'eagle',
  'flame', 'grape', 'house', 'input', 'joker',
  'lemon', 'mango', 'night', 'ocean', 'piano',
  'queen', 'river', 'stone', 'table', 'unity',
];

// 答えをランダムに選ぶ。
String pickAnswer(Random random) => answerWords[random.nextInt(answerWords.length)];

// 推測 guess を答え answer と比べ、各文字の状態を返す。
// 同じ文字が複数ある場合：まず「位置も合う(correct)」を確定し、
// 残った答えの文字の在庫から「含む(present)」を割り当てる（Wordle標準ルール）。
List<LetterState> judge(String answer, String guess) {
  final n = answer.length;
  final result = List<LetterState>.filled(n, LetterState.absent);

  // 答えの各文字の残り個数を数える
  final remaining = <String, int>{};
  for (final ch in answer.split('')) {
    remaining[ch] = (remaining[ch] ?? 0) + 1;
  }

  // 1周目：位置も合う文字（correct）を確定し、在庫を減らす
  for (int i = 0; i < n; i++) {
    if (guess[i] == answer[i]) {
      result[i] = LetterState.correct;
      remaining[guess[i]] = remaining[guess[i]]! - 1;
    }
  }

  // 2周目：在庫が残っていれば present、なければ absent
  for (int i = 0; i < n; i++) {
    if (result[i] == LetterState.correct) continue;
    final ch = guess[i];
    if ((remaining[ch] ?? 0) > 0) {
      result[i] = LetterState.present;
      remaining[ch] = remaining[ch]! - 1;
    }
  }

  return result;
}

// 入力が正しいか（指定文字数・英小文字のみ）。
bool isValidGuess(String guess, int length) {
  if (guess.length != length) return false;
  return RegExp(r'^[a-z]+$').hasMatch(guess);
}

// すべて correct なら正解。
bool isWin(List<LetterState> states) =>
    states.every((s) => s == LetterState.correct);
