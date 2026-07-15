// =============================================================
// game_screen.dart
// Wordle 本体（画面・入力・判定）。
//   ・5文字の単語を入力して推測（最大6回）
//   ・各文字を 緑(正解)/黄(含む)/灰(不在) で表示
//   ・物理キーボード入力にも対応（英字・Enter・Backspace）
// 判定計算は logic.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final FocusNode _focusNode = FocusNode();

  late String _answer;
  final List<String> _guesses = []; // 確定した推測
  final List<List<LetterState>> _states = []; // 各推測の判定
  String _input = ''; // 入力中の文字
  bool _finished = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _newGame() {
    _answer = pickAnswer(_random);
    _guesses.clear();
    _states.clear();
    _input = '';
    _finished = false;
    _message = '5文字の英単語を入力してEnter';
    setState(() {});
  }

  // Enter：推測を確定
  void _submit() {
    if (_finished) return;
    if (!isValidGuess(_input, WordleConfig.length)) {
      setState(() => _message = '5文字の英単語を入力してね');
      return;
    }
    final states = judge(_answer, _input);
    _guesses.add(_input);
    _states.add(states);

    if (isWin(states)) {
      _finished = true;
      _message = '🎉 正解！ ${_guesses.length}回で当たり';
    } else if (_guesses.length >= WordleConfig.maxTries) {
      _finished = true;
      _message = '残念！ 答えは「$_answer」';
    } else {
      _message = '';
    }
    _input = '';
    setState(() {});
  }

  // キーボード入力
  void _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || _finished) return;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.enter) {
      _submit();
      return;
    }
    if (k == LogicalKeyboardKey.backspace) {
      if (_input.isNotEmpty) {
        setState(() => _input = _input.substring(0, _input.length - 1));
      }
      return;
    }
    final ch = e.character?.toLowerCase();
    if (ch != null && ch.length == 1 && RegExp(r'[a-z]').hasMatch(ch)) {
      if (_input.length < WordleConfig.length) {
        setState(() => _input += ch);
      }
    }
  }

  // 画面キーボードからの入力
  void _typeChar(String ch) {
    if (_finished || _input.length >= WordleConfig.length) return;
    setState(() => _input += ch);
  }

  void _backspace() {
    if (_input.isNotEmpty) {
      setState(() => _input = _input.substring(0, _input.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121213),
      appBar: AppBar(
        title: const Text('wordle'),
        backgroundColor: const Color(0xFF121213),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _newGame, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(_message, style: const TextStyle(color: Colors.amber, fontSize: 16)),
            const SizedBox(height: 8),
            // 画面が狭くてもグリッドが収まるよう自動縮小
            Expanded(child: Center(child: FittedBox(child: _buildGrid()))),
            _buildKeyboard(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // 6行 × 5マスのグリッド
  Widget _buildGrid() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(WordleConfig.maxTries, (row) {
        // 確定済みの行 / 入力中の行 / 空行 を判定
        final isInputRow = row == _guesses.length && !_finished;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(WordleConfig.length, (col) {
            String letter = '';
            LetterState? state;
            if (row < _guesses.length) {
              letter = _guesses[row][col].toUpperCase();
              state = _states[row][col];
            } else if (isInputRow && col < _input.length) {
              letter = _input[col].toUpperCase();
            }
            return _buildCell(letter, state);
          }),
        );
      }),
    );
  }

  Widget _buildCell(String letter, LetterState? state) {
    Color bg;
    switch (state) {
      case LetterState.correct:
        bg = const Color(0xFF538D4E); // 緑
        break;
      case LetterState.present:
        bg = const Color(0xFFB59F3B); // 黄
        break;
      case LetterState.absent:
        bg = const Color(0xFF3A3A3C); // 灰
        break;
      case null:
        bg = Colors.transparent;
        break;
    }
    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: const Color(0xFF565758), width: 2),
      ),
      child: Text(letter,
          style: const TextStyle(
              color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
    );
  }

  // 画面キーボード（スマホ向け）
  Widget _buildKeyboard() {
    const rows = ['qwertyuiop', 'asdfghjkl', 'zxcvbnm'];
    return Column(
      children: [
        for (final r in rows)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: r.split('').map((ch) => _key(ch)).toList(),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _wideKey('Enter', _submit),
            _wideKey('⌫', _backspace),
          ],
        ),
      ],
    );
  }

  Widget _key(String ch) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: SizedBox(
        width: 30,
        height: 44,
        child: ElevatedButton(
          onPressed: () => _typeChar(ch),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: const Color(0xFF818384),
            foregroundColor: Colors.white,
          ),
          child: Text(ch.toUpperCase(), style: const TextStyle(fontSize: 14)),
        ),
      ),
    );
  }

  Widget _wideKey(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: SizedBox(
        width: 70,
        height: 44,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: const Color(0xFF818384),
            foregroundColor: Colors.white,
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      ),
    );
  }
}
