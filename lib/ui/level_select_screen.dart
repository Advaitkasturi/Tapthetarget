import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../game/tap_target_game.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen>
    with SingleTickerProviderStateMixin {
  final int totalLevels = 50;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  bool isBoss(int l) => l % 10 == 0;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not logged in')),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data =
            snapshot.data!.data() as Map<String, dynamic>? ?? {};

        int highestClearedLevel = data['highestLevel'] ?? 1;

        if (highestClearedLevel > totalLevels) {
          highestClearedLevel = totalLevels;
        }

        /// ONLY ONE LEVEL UNLOCKED AT A TIME
        bool isUnlocked(int l) => l == 1 || l == highestClearedLevel;
        bool isCleared(int l) => l < highestClearedLevel;
        bool isNext(int l) => l == highestClearedLevel;

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/level_select_bg.png',
                  fit: BoxFit.cover,
                ),
              ),

              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.75),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    const Text(
                      "MISSION BOARD",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        letterSpacing: 4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Expanded(
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: totalLevels,
                        itemBuilder: (context, index) {
                          final level = index + 1;

                          return _missionCard(
                            level: level,
                            unlocked: isUnlocked(level),
                            cleared: isCleared(level),
                            isNext: isNext(level),
                            isBoss: isBoss(level),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _missionCard({
    required int level,
    required bool unlocked,
    required bool cleared,
    required bool isNext,
    required bool isBoss,
  }) {
    Color borderColor() {
      if (!unlocked) return Colors.grey;
      if (isBoss) return Colors.redAccent;
      if (level <= 15) return Colors.greenAccent;
      if (level <= 35) return Colors.orangeAccent;
      return Colors.blueAccent;
    }

    Widget card = Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: unlocked
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor(), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: borderColor().withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                "$level",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBoss
                      ? "BOSS TARGET"
                      : "TARGET PRACTICE",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  cleared
                      ? "COMPLETED"
                      : unlocked
                          ? "READY"
                          : "LOCKED",
                  style: TextStyle(
                    color: cleared
                        ? Colors.greenAccent
                        : unlocked
                            ? Colors.orangeAccent
                            : Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          /// TICK ONLY FOR COMPLETED LEVELS
          if (cleared)
            const Icon(Icons.check,
                color: Colors.greenAccent)
          else if (!unlocked)
            const Icon(Icons.lock, color: Colors.grey),
        ],
      ),
    );

    if (isNext) {
      card = ScaleTransition(
        scale: Tween(begin: 0.97, end: 1.03)
            .animate(_pulseController),
        child: card,
      );
    }

    return GestureDetector(
      onTap: unlocked
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TapTargetGame(level: level),
                ),
              );
            }
          : null,
      child: card,
    );
  }
}