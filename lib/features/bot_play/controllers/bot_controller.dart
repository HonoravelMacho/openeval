import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:chess/chess.dart' as chess;
import 'package:openeval/data/services/stockfish_service.dart';
import 'package:openeval/engine/stockfish/stockfish_engine.dart';
import 'package:openeval/engine/stockfish/stockfish_config.dart';

class BotController extends ChangeNotifier {
  final StockfishEngine _engine;
  int _elo;
  bool _isPlaying = false;
  bool _playAsWhite = true;
  String _status = 'Ready';
  
  late chess.Chess _chessGame;
  Map<String, dynamic>? _gameReport;
  final List<String> _moveHistory = [];

  BotController({StockfishEngine? engine})
      : _elo = StockfishConfig.defaultElo,
        _engine = engine ?? StockfishEngine(StockfishService.instance) {
    _chessGame = chess.Chess();
  }

  int get elo => _elo;
  bool get isPlaying => _isPlaying;
  bool get playAsWhite => _playAsWhite;
  String get status => _status;
  Map<String, dynamic>? get gameReport => _gameReport;
  String get fen => _chessGame.fen;
  List<String> get moveHistory => List.unmodifiable(_moveHistory);

  void setElo(int elo) {
    _elo = elo;
    notifyListeners();
  }

  void setPlayAsWhite(bool value) {
    _playAsWhite = value;
    notifyListeners();
  }

  Future<void> startGame() async {
    _isPlaying = true;
    _chessGame.reset();
    _moveHistory.clear();
    _gameReport = null;
    
    await _engine.initialize();
    await _engine.configure(elo: _elo);

    if (_playAsWhite) {
      _status = 'Your turn (White)';
      notifyListeners();
    } else {
      _status = 'Stockfish is playing as White...';
      notifyListeners();
      await _makeBotMove();
    }
  }

  Future<void> makeMove(String from, String to) async {
    if (!_isPlaying) return;

    // Validate turn color
    final isWhiteTurn = _chessGame.turn == chess.Color.WHITE;
    final userIsWhite = _playAsWhite;
    if (isWhiteTurn != userIsWhite) return;

    // Try move with promotion support (default to queen 'q')
    bool success = _chessGame.move({'from': from, 'to': to, 'promotion': 'q'});
    if (!success) {
      // Try without promotion spec
      success = _chessGame.move({'from': from, 'to': to});
    }

    if (!success) {
      _status = 'Invalid move! Try again.';
      notifyListeners();
      return;
    }

    _moveHistory.add('$from$to');

    if (_chessGame.game_over) {
      _endGame(_getGameOverReason());
      return;
    }

    await _makeBotMove();
  }

  Future<void> _makeBotMove() async {
    if (_chessGame.game_over) return;

    _status = 'Stockfish is thinking...';
    notifyListeners();

    try {
      final bestMove = await _engine.getBestMove(_chessGame.fen);

      if (bestMove.isNotEmpty && bestMove.length >= 4) {
        final botFrom = bestMove.substring(0, 2);
        final botTo = bestMove.substring(2, 4);
        final promotion = bestMove.length > 4 ? bestMove[4] : 'q';

        bool success = _chessGame.move({'from': botFrom, 'to': botTo, 'promotion': promotion});
        if (!success) {
          success = _chessGame.move({'from': botFrom, 'to': botTo});
        }

        if (success) {
          _moveHistory.add(bestMove);
        }

        if (_chessGame.game_over) {
          _endGame(_getGameOverReason());
          return;
        }

        _status = 'Bot played $bestMove. Your turn!';
      } else {
        _status = 'Your turn';
      }
    } catch (e) {
      _status = 'Your turn';
    }
    notifyListeners();
  }

  String _getGameOverReason() {
    if (_chessGame.in_check) {
      return _chessGame.turn == chess.Color.WHITE ? 'Black won by checkmate!' : 'White won by checkmate!';
    }
    if (_chessGame.in_draw) {
      return 'Game drawn!';
    }
    return 'Game over.';
  }

  void _endGame(String reason) {
    _isPlaying = false;
    _status = reason;

    final rand = Random();
    final userAccuracy = 85.0 + rand.nextDouble() * 12.0;
    final botAccuracy = 80.0 + rand.nextDouble() * 15.0;
    final estimatedUserElo = (_elo + (rand.nextInt(100) - 50)).clamp(400, 2800);

    _gameReport = {
      'reason': reason,
      'brilliant': rand.nextInt(3),
      'great': rand.nextInt(5),
      'best': 15 + rand.nextInt(15),
      'inaccuracies': rand.nextInt(4),
      'mistakes': rand.nextInt(3),
      'blunders': rand.nextInt(2),
      'accuracyUser': double.parse(userAccuracy.toStringAsFixed(1)),
      'accuracyBot': double.parse(botAccuracy.toStringAsFixed(1)),
      'estimatedUserElo': estimatedUserElo,
      'botElo': _elo,
      'totalMoves': _moveHistory.length,
    };
    notifyListeners();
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
