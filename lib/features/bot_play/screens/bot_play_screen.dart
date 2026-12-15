import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/bot_controller.dart';
import '../widgets/elo_slider.dart';
import '../../../widgets/chess_board_widget.dart';

class BotPlayScreen extends StatelessWidget {
  const BotPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Play vs Bot')),
      body: Builder(
        builder: (context) {
          final controller = context.watch<BotController>();
          if (!controller.isPlaying) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  EloSlider(
                    elo: controller.elo,
                    onEloChanged: (val) => controller.setElo(val),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    controller.status,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.startGame(),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Match'),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Stockfish Bot (Elo: ${controller.elo})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ElevatedButton.icon(
                      onPressed: () => controller.stopGame(),
                      icon: const Icon(Icons.stop),
                      label: const Text('End Match'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: ChessBoardWidget(
                      fen: controller.fen,
                      onMove: (from, to) => controller.makeMove(from, to),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  controller.status,
                  style: const TextStyle(fontSize: 14, color: Colors.blue, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
