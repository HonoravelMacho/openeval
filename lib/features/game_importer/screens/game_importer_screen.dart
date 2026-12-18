import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_importer_controller.dart';
import '../widgets/url_input_widget.dart';

class GameImporterScreen extends StatelessWidget {
  const GameImporterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameImporterController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Chess.com Game Importer & Analyzer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Online Import & Offline Analysis',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Paste a Chess.com game URL to import online for free, then analyze offline locally at your chosen Stockfish depth with Chess.com-style feedback.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            UrlInputWidget(
              url: controller.url,
              onUrlChanged: controller.setUrl,
              onImport: controller.importGame,
              isLoading: controller.isLoading,
              error: controller.error,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Stockfish Analysis Depth:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text('Depth ${controller.depth}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
                ),
              ],
            ),
            Slider(
              value: controller.depth.toDouble(),
              min: 15,
              max: 40,
              divisions: 25,
              label: '${controller.depth}',
              onChanged: controller.isLoading ? null : (val) => controller.setDepth(val.toInt()),
            ),
            if (controller.isLoading) ...[
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: controller.loadingProgress,
                        minHeight: 12,
                        backgroundColor: Colors.grey.shade200,
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.status,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Calculating depth ${controller.depth} offline...',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (controller.game != null && !controller.isLoading)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              controller.game!.event ?? 'Chess Match',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Chip(
                            label: Text(controller.game!.result ?? '*'),
                            backgroundColor: Colors.green.shade100,
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('White', style: TextStyle(color: Colors.grey)),
                              Text(controller.game!.white ?? 'White', style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (controller.game!.whiteElo != null) Text('(${controller.game!.whiteElo})'),
                            ],
                          ),
                          const Text('vs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Column(
                            children: [
                              const Text('Black', style: TextStyle(color: Colors.grey)),
                              Text(controller.game!.black ?? 'Black', style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (controller.game!.blackElo != null) Text('(${controller.game!.blackElo})'),
                            ],
                          ),
                        ],
                      ),
                      if (controller.analysisStats != null) ...[
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('📊 Chess.com-Style Game Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Depth: ${controller.analysisStats!['depth']}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statBadge('⭐ Brilliant', controller.analysisStats!['brilliant'], Colors.teal),
                            _statBadge('🌟 Great', controller.analysisStats!['great'], Colors.green),
                            _statBadge('✔️ Best', controller.analysisStats!['best'], Colors.blue),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statBadge('⚠️ Inacc.', controller.analysisStats!['inaccuracies'], Colors.orange),
                            _statBadge('❌ Mistake', controller.analysisStats!['mistakes'], Colors.deepOrange),
                            _statBadge('💥 Blunder', controller.analysisStats!['blunders'], Colors.red),
                          ],
                        ),
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: (controller.analysisStats!['accuracyWhite'] as double) / 100,
                          backgroundColor: Colors.grey.shade200,
                          color: Colors.green,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('White Accuracy: ${controller.analysisStats!['accuracyWhite']}%', style: const TextStyle(fontWeight: FontWeight.w500)),
                            Text('Black Accuracy: ${controller.analysisStats!['accuracyBlack']}%', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/analysis'),
                          icon: const Icon(Icons.analytics),
                          label: const Text('Open Deep Analysis & Precision Graph'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statBadge(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text('$count', style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
