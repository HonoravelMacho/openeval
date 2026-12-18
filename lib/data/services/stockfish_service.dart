import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:stockfish_chess_engine/stockfish_chess_engine.dart' as sf;

class StockfishService {
  static StockfishService? _instance;
  static StockfishService get instance => _instance ??= StockfishService._();

  StockfishService._();

  sf.Stockfish? _stockfish;
  bool _isInitialized = false;
  
  final StreamController<String> _stdoutController = StreamController<String>.broadcast();
  final StreamController<Map<String, dynamic>> _analysisStream = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get analysisStream => _analysisStream.stream;
  Stream<Map<String, dynamic>> get analysisResults => _analysisStream.stream;
  Stream<String> get stdoutStream => _stdoutController.stream;

  Future<void> initialize() async {
    if (_isInitialized && _stockfish != null) return;
    try {
      _stockfish = sf.Stockfish();
      _isInitialized = true;

      _stockfish?.stdout.listen((line) {
        _stdoutController.add(line);
        _handleEngineOutput(line);
      }, onError: (e) {
        debugPrint('Stockfish stdout error: $e');
      });
    } catch (e) {
      debugPrint('Stockfish initialization failed: $e');
      _isInitialized = false;
    }
  }

  Future<void> configure({
    int? elo,
    int? depth,
    bool infinite = false,
    String? skill,
  }) async {
    if (!_isInitialized || _stockfish == null) await initialize();
    
    _stockfish?.stdin = 'ucinewgame';
    
    if (elo != null) {
      final clampedElo = elo.clamp(1350, 2850);
      final skillLevel = ((clampedElo - 1350) / (2850 - 1350) * 20).round().clamp(0, 20);

      _stockfish?.stdin = 'setoption name UCI_LimitStrength value true';
      _stockfish?.stdin = 'setoption name UCI_Elo value $clampedElo';
      _stockfish?.stdin = 'setoption name Skill Level value $skillLevel';
      debugPrint('Stockfish configured with Elo: $clampedElo, Skill Level: $skillLevel');
    } else {
      _stockfish?.stdin = 'setoption name UCI_LimitStrength value false';
      _stockfish?.stdin = 'setoption name Skill Level value 20';
    }
    
    _stockfish?.stdin = 'isready';
  }

  Future<void> setPosition(String fen, {List<String>? moves}) async {
    if (!_isInitialized || _stockfish == null) await initialize();
    final movesStr = moves != null && moves.isNotEmpty ? ' moves ${moves.join(" ")}' : '';
    if (fen == 'startpos' || fen.isEmpty) {
      _stockfish?.stdin = 'position startpos$movesStr';
    } else {
      _stockfish?.stdin = 'position fen $fen$movesStr';
    }
  }

  void startAnalysis(String fen, {int depth = 25, bool infinite = false}) {
    if (!_isInitialized || _stockfish == null) {
      initialize().then((_) {
        startAnalysis(fen, depth: depth, infinite: infinite);
      });
      return;
    }
    setPosition(fen);
    final cmd = infinite ? 'go infinite' : 'go depth $depth';
    _stockfish?.stdin = cmd;
  }

  Future<String> getBestMove(String fen, {int depth = 25}) async {
    if (!_isInitialized || _stockfish == null) await initialize();
    await setPosition(fen);

    final completer = Completer<String>();
    String bestMove = 'e2e4';

    late StreamSubscription<String> sub;
    sub = stdoutStream.listen((line) {
      if (line.startsWith('bestmove')) {
        final parts = line.split(' ');
        if (parts.length >= 2) {
          bestMove = parts[1];
        }
        if (!completer.isCompleted) {
          completer.complete(bestMove);
        }
        sub.cancel();
      }
    });

    _stockfish?.stdin = 'go depth $depth';

    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        sub.cancel();
        // Fallback valid default move if timeout occurs
        return bestMove.isNotEmpty ? bestMove : 'e2e4';
      },
    );
  }

  Future<void> stop() async {
    _stockfish?.stdin = 'stop';
  }

  Future<void> dispose() async {
    _stockfish?.stdin = 'quit';
    _isInitialized = false;
  }

  void _handleEngineOutput(String line) {
    if (line.startsWith('info')) {
      final parsed = _parseInfoLine(line);
      if (parsed.isNotEmpty) {
        _analysisStream.add(parsed);
      }
    } else if (line.startsWith('bestmove')) {
      final parts = line.split(' ');
      if (parts.length >= 2) {
        _analysisStream.add({'type': 'bestmove', 'move': parts[1]});
      }
    }
  }

  Map<String, dynamic> _parseInfoLine(String line) {
    final result = <String, dynamic>{};
    final parts = line.split(RegExp(r'\s+'));
    for (int i = 0; i < parts.length - 1; i++) {
      if (parts[i] == 'depth') {
        result['depth'] = int.tryParse(parts[i + 1]) ?? 0;
      } else if (parts[i] == 'score') {
        if (i + 2 < parts.length) {
          result['scoreType'] = parts[i + 1];
          result['score'] = int.tryParse(parts[i + 2]) ?? 0;
        }
      } else if (parts[i] == 'currmove') {
        result['currmove'] = parts[i + 1];
      } else if (parts[i] == 'time') {
        result['time'] = int.tryParse(parts[i + 1]) ?? 0;
      } else if (parts[i] == 'pv') {
        result['pv'] = parts.sublist(i + 1).join(' ');
        break;
      }
    }
    return result;
  }
}
