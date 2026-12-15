import 'package:flutter/foundation.dart';
import 'package:openeval/data/services/stockfish_service.dart';
import 'package:openeval/engine/stockfish/stockfish_engine.dart';
import 'package:openeval/engine/stockfish/stockfish_config.dart';

class BotController extends ChangeNotifier {
  final StockfishEngine _engine;
  int _elo;
  bool _isPlaying = false;
  String _status = 'Ready';
  
  // 8x8 board representation
  List<List<String?>> _board = [];
  final List<String> _moveHistory = [];

  BotController({StockfishEngine? engine})
      : _elo = StockfishConfig.defaultElo,
        _engine = engine ?? StockfishEngine(StockfishService.instance) {
    _initBoard('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
  }

  int get elo => _elo;
  bool get isPlaying => _isPlaying;
  String get status => _status;
  
  String get fen {
    // Generate FEN from board
    final fenRanks = <String>[];
    for (int r = 0; r < 8; r++) {
      int emptyCount = 0;
      final rankStr = StringBuffer();
      for (int c = 0; c < 8; c++) {
        final piece = _board[r][c];
        if (piece == null) {
          emptyCount++;
        } else {
          if (emptyCount > 0) {
            rankStr.write(emptyCount);
            emptyCount = 0;
          }
          rankStr.write(piece);
        }
      }
      if (emptyCount > 0) {
        rankStr.write(emptyCount);
      }
      fenRanks.add(rankStr.toString());
    }
    return '${fenRanks.join('/')} w KQkq - 0 1';
  }

  void _initBoard(String fen) {
    _board = List.generate(8, (_) => List<String?>.filled(8, null));
    final parts = fen.split(' ');
    if (parts.isEmpty) return;
    final ranks = parts[0].split('/');

    for (int r = 0; r < ranks.length && r < 8; r++) {
      int c = 0;
      for (int i = 0; i < ranks[r].length; i++) {
        final char = ranks[r][i];
        if (int.tryParse(char) != null) {
          c += int.parse(char);
        } else {
          if (c < 8) {
            _board[r][c] = char;
            c++;
          }
        }
      }
    }
  }

  void setElo(int elo) {
    _elo = elo;
    notifyListeners();
  }

  Future<void> startGame() async {
    _isPlaying = true;
    _initBoard('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
    _moveHistory.clear();
    _status = 'Your turn (White)';
    await _engine.initialize();
    await _engine.configure(elo: _elo);
    notifyListeners();
  }

  Future<void> makeMove(String from, String to) async {
    if (!_isPlaying) return;

    // Apply user move
    if (!_applyUciMove(from, to)) return;
    _moveHistory.add('$from$to');
    
    _status = 'Stockfish is thinking...';
    notifyListeners();

    try {
      // Get bot move from Stockfish engine
      await _engine.setPosition('startpos', moves: _moveHistory);
      final bestMove = await _engine.getBestMove(fen);

      if (bestMove.isNotEmpty && bestMove.length >= 4) {
        final botFrom = bestMove.substring(0, 2);
        final botTo = bestMove.substring(2, 4);
        _applyUciMove(botFrom, botTo);
        _moveHistory.add(bestMove);
        _status = 'Bot played $bestMove. Your turn!';
      } else {
        _status = 'Your turn (White)';
      }
    } catch (e) {
      _status = 'Your turn (White)';
    }
    notifyListeners();
  }

  bool _applyUciMove(String from, String to) {
    try {
      final fromCol = from.codeUnitAt(0) - 'a'.codeUnitAt(0);
      final fromRow = 8 - int.parse(from[1]);
      final toCol = to.codeUnitAt(0) - 'a'.codeUnitAt(0);
      final toRow = 8 - int.parse(to[1]);

      if (fromRow < 0 || fromRow > 7 || fromCol < 0 || fromCol > 7 ||
          toRow < 0 || toRow > 7 || toCol < 0 || toCol > 7) {
        return false;
      }

      final piece = _board[fromRow][fromCol];
      if (piece == null) return false;

      _board[fromRow][fromCol] = null;
      _board[toRow][toCol] = piece;
      return true;
    } catch (_) {
      return false;
    }
  }

  void stopGame() {
    _isPlaying = false;
    _status = 'Stopped';
    notifyListeners();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
