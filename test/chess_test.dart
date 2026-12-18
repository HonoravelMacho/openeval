import 'package:flutter_test/flutter_test.dart';
import 'package:chess/chess.dart' as chess;

void main() {
  test('chess package basics', () {
    final game = chess.Chess();
    expect(game.fen, 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
    final moved = game.move({'from': 'e2', 'to': 'e4'});
    expect(moved, true);
    expect(game.turn, chess.Color.BLACK);
    expect(game.in_check, false);
  });
}
