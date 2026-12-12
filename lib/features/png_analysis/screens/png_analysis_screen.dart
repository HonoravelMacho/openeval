import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/png_analysis_controller.dart';

class PngAnalysisScreen extends StatelessWidget {
  const PngAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PngAnalysisController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Offline PNG Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Analyze Chess Board PNG',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a PNG screenshot or photo of a chess board. OpenEval will process it entirely offline and analyze the position and moves using Stockfish.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.isLoading
                  ? null
                  : () => controller.analyzePngImage('sample_board.png'),
              icon: const Icon(Icons.image),
              label: const Text('Select PNG Image & Analyze Offline'),
            ),
            const SizedBox(height: 24),
            if (controller.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              Text('Status: ${controller.status}', style: const TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),
              if (controller.evaluationResult.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Analysis Result', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text(controller.evaluationResult),
                        const SizedBox(height: 16),
                        const Text('Extracted Moves:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: controller.extractedMoves
                              .map((m) => Chip(label: Text(m)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
