import 'package:flutter/material.dart';

class ChessBoardWidget extends StatefulWidget {
  final bool boardRotated;
  final Color lightSquareColor;
  final Color darkSquareColor;
  final String fen;
  final Function(String from, String to)? onMove;

  const ChessBoardWidget({
    super.key,
    this.boardRotated = false,
    this.lightSquareColor = const Color(0xFFECE4D0),
    this.darkSquareColor = const Color(0xFF769656),
    this.fen = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
    this.onMove,
  });

  @override
  State<ChessBoardWidget> createState() => _ChessBoardWidgetState();
}

class _ChessBoardWidgetState extends State<ChessBoardWidget> {
  String? _selectedSquare;

  List<List<String?>> _parseFen(String fen) {
    final board = List.generate(8, (_) => List<String?>.filled(8, null));
    final parts = fen.split(' ');
    if (parts.isEmpty) return board;
    final ranks = parts[0].split('/');

    for (int r = 0; r < ranks.length && r < 8; r++) {
      int c = 0;
      for (int i = 0; i < ranks[r].length; i++) {
        final char = ranks[r][i];
        if (int.tryParse(char) != null) {
          c += int.parse(char);
        } else {
          if (c < 8) {
            board[r][c] = char;
            c++;
          }
        }
      }
    }
    return board;
  }

  String _getPieceSymbol(String piece) {
    switch (piece) {
      case 'P': return '♙';
      case 'N': return '♘';
      case 'B': return '♗';
      case 'R': return '♖';
      case 'Q': return '♕';
      case 'K': return '♔';
      case 'p': return '♟';
      case 'n': return '♞';
      case 'b': return '♝';
      case 'r': return '♜';
      case 'q': return '♛';
      case 'k': return '♚';
      default: return '';
    }
  }

  String _squareName(int row, int col) {
    final file = String.fromCharCode('a'.codeUnitAt(0) + col);
    final rank = (8 - row).toString();
    return '$file$rank';
  }

  @override
  Widget build(BuildContext context) {
    final board = _parseFen(widget.fen);
    const files = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    const ranks = ['8', '7', '6', '5', '4', '3', '2', '1'];

    return Transform.rotate(
      angle: widget.boardRotated ? 3.14159 : 0,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.brown.shade800, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
            ),
            itemCount: 64,
            itemBuilder: (context, index) {
              int row = index ~/ 8;
              int col = index % 8;
              if (widget.boardRotated) {
                row = 7 - row;
                col = 7 - col;
              }

              final isLight = (row + col) % 2 == 0;
              final piece = board[row][col];
              final squareId = _squareName(row, col);
              final isSelected = _selectedSquare == squareId;

              return GestureDetector(
                onTap: () {
                  if (_selectedSquare == null) {
                    if (piece != null) {
                      setState(() {
                        _selectedSquare = squareId;
                      });
                    }
                  } else {
                    if (_selectedSquare == squareId) {
                      setState(() {
                        _selectedSquare = null;
                      });
                    } else {
                      if (widget.onMove != null) {
                        widget.onMove!(_selectedSquare!, squareId);
                      }
                      setState(() {
                        _selectedSquare = null;
                      });
                    }
                  }
                },
                child: Container(
                  color: isSelected
                      ? Colors.yellow.withOpacity(0.6)
                      : (isLight ? widget.lightSquareColor : widget.darkSquareColor),
                  child: Stack(
                    children: [
                      // Rank / File labels on edges
                      if (col == 0)
                        Positioned(
                          top: 2,
                          left: 2,
                          child: Text(
                            ranks[row],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isLight ? widget.darkSquareColor : widget.lightSquareColor,
                            ),
                          ),
                        ),
                      if (row == 7)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Text(
                            files[col],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isLight ? widget.darkSquareColor : widget.lightSquareColor,
                            ),
                          ),
                        ),
                      // Piece symbol
                      if (piece != null)
                        Center(
                          child: Text(
                            _getPieceSymbol(piece),
                            style: TextStyle(
                              fontSize: 34,
                              color: piece == piece.toUpperCase() ? Colors.white : Colors.black,
                              shadows: [
                                Shadow(
                                  blurRadius: 4.0,
                                  color: piece == piece.toUpperCase() ? Colors.black : Colors.white,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
