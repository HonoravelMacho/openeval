import 'package:flutter/foundation.dart';
import 'package:openeval/data/services/stockfish_service.dart';
import 'package:openeval/engine/stockfish/stockfish_engine.dart';
import 'package:openeval/engine/stockfish/stockfish_config.dart';

class BotController extends ChangeNotifier {
  final StockfishEngine _engine;
  int _elo;
  bool _isPlaying = false;
  String _status = 'Ready';
  String _fen = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

  BotController({StockfishEngine? engine})
      : _elo = StockfishConfig.defaultElo,
        _engine = engine ?? StockfishEngine(StockfishService.instance);

  int get elo => _elo;
  bool get isPlaying => _isPlaying;
  String get status => _status;
  String get fen => _fen;

  void setElo(int elo) {
    _elo = elo;
    notifyListeners();
  }

  Future<void> startGame() async {
    _isPlaying = true;
    _fen = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
    _status = 'Your turn (White)';
    await _engine.initialize();
    await _engine.configure(elo: _elo);
    notifyListeners();
  }

  Future<void> makeMove(String from, String to) async {
    if (!_isPlaying) return;
    _status = 'Thinking...';
    notifyListeners();

    // Simple move representation or updating FEN placeholder/engine
    await Future.delayed(const Duration(milliseconds: 300));
    final bestMove = await _engine.getBestMove(_fen);
    
    _status = 'Bot played $bestMove. Your turn!';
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
