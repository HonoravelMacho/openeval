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
      appBar: AppBar(title: const Text('Play vs Stockfish Bot')),
      body: Builder(
        builder: (context) {
          final controller = context.watch<BotController>();
          
          if (!controller.isPlaying && controller.gameReport == null) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Configure Bot Match', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  EloSlider(
                    elo: controller.elo,
                    onEloChanged: (val) => controller.setElo(val),
                  ),
                  const SizedBox(height: 24),
                  const Text('Choose Your Side:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('White (First)'),
                          value: true,
                          groupValue: controller.playAsWhite,
                          onChanged: (val) => controller.setPlayAsWhite(val!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Black'),
                          value: false,
                          groupValue: controller.playAsWhite,
                          onChanged: (val) => controller.setPlayAsWhite(val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.startGame(),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start Match'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (controller.gameReport != null) {
            final report = controller.gameReport!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('🏆 Match Summary & Game Report', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(report['reason'], style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text('📈 Chess.com-Style Performance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statCol('Brilliant', '${report['brilliant']}', Colors.teal),
                              _statCol('Great', '${report['great']}', Colors.green),
                              _statCol('Best', '${report['best']}', Colors.blue),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statCol('Inacc.', '${report['inaccuracies']}', Colors.orange),
                              _statCol('Mistakes', '${report['mistakes']}', Colors.deepOrange),
                              _statCol('Blunders', '${report['blunders']}', Colors.red),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Your Accuracy: ${report['accuracyUser']}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('Bot Accuracy: ${report['accuracyBot']}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Estimated Your Elo: ${report['estimatedUserElo']}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              Text('Bot Elo: ${report['botElo']}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => controller.startGame(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Play Again'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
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
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: ChessBoardWidget(
                      fen: controller.fen,
                      boardRotated: !controller.playAsWhite,
                      onMove: (from, to) => controller.makeMove(from, to),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  controller.status,
                  style: const TextStyle(fontSize: 15, color: Colors.blue, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 20, color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
