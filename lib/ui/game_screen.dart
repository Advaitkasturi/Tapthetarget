import 'package:flutter/material.dart';

import '../game/tap_target_game.dart';

class GameScreen extends StatelessWidget {
  final int level;

  const GameScreen({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final game = TapTargetGame(level: level);

    return Scaffold(
      body: Stack(
        children: [
          /// 🎮 GAME
          game,

          /// 🔙 BACK BUTTON OVERLAY
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}