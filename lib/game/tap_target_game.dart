import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TapTargetGame extends StatefulWidget {
  final int level;

  const TapTargetGame({super.key, required this.level});

  @override
  State<TapTargetGame> createState() => _TapTargetGameState();
}

class _TapTargetGameState extends State<TapTargetGame>
    with SingleTickerProviderStateMixin {

  Random random = Random();

  double targetX = 100;
  double targetY = 200;

  /// FAKE TARGET (BLACK)
  double fakeX = 200;
  double fakeY = 250;
  bool showFake = false;

  /// HEART BONUS TARGET (DURING RUSH MODE)
  double heartX = 150;
  double heartY = 400;
  bool showHeart = false;
  bool heartTappedInRushMode = false;

  /// GOLDEN BONUS TARGET
  double goldenX = 200;
  double goldenY = 300;
  bool showGolden = false;

  double targetSize = 80;
  double heartSize = 70;
  double goldenSize = 65;
  double fakeSize = 75;

  int score = 0;
  int lives = 2;

  int visibilityTime = 1800;

  Timer? spawnTimer;
  Timer? difficultyTimer;
  Timer? fakeTimer;
  Timer? rushModeTimer;
  Timer? rushModeBlinkTimer;
  Timer? rushModeSpawnTimer;
  Timer? rushModeFakeTimer;
  Timer? rushModeHeartTimer;
  Timer? goldenTargetTimer;
  Timer? countdownTimer;

  late AnimationController _pulseController;

  int elapsedSeconds = 0;
  int adWatchCount = 0;
  bool firstRushModeActivated = false;

  /// RUSH MODE VARIABLES
  bool isRushMode = false;
  bool showRedEdgeLeft = false;
  bool showRedEdgeRight = false;

  /// PAUSE VARIABLES
  bool isPaused = false;

  /// COUNTDOWN TIMER VARIABLES
  int countdownSeconds = 3;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      /// CHECK IF PLAYER HAS SEEN TUTORIAL BEFORE
      _checkFirstTimePlay();
    });
  }

  /// CHECK FIRST TIME PLAY AND SHOW TUTORIAL
  Future<void> _checkFirstTimePlay() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenTutorial = prefs.getBool('hasSeenTutorial') ?? false;

    if (!hasSeenTutorial) {
      /// FIRST TIME - SHOW TUTORIAL
      showTutorialDialog();
      /// SAVE THAT TUTORIAL HAS BEEN SEEN
      await prefs.setBool('hasSeenTutorial', true);
    } else {
      /// NOT FIRST TIME - START GAME DIRECTLY
      startGame();
    }
  }

  /// START GAME
  void startGame() {
    spawnTarget();
    startDifficultyTimer();
    continuousFakeTargetSpawn();
    startGoldenTargetSpawn();
    startRushMode();
  }

  /// TUTORIAL DIALOG
  void showTutorialDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.symmetric(
                  vertical: 28, horizontal: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: Colors.black.withOpacity(0.95),
                border: Border.all(
                  color: const Color(0xFFFF6A00).withOpacity(0.7),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.9),
                    blurRadius: 40,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: const Color(0xFFFF6A00).withOpacity(0.3),
                    blurRadius: 50,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// HEADER
                    const Text(
                      "GAME RULES",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        decoration: TextDecoration.none,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// RULE 1 - RED TARGET
                    _tutorialRule(
                      emoji: "🔴",
                      title: "Red Target",
                      description: "Tap it to gain +1 point",
                    ),

                    const SizedBox(height: 16),

                    /// RULE 2 - FAKE TARGET
                    _tutorialRule(
                      emoji: "⚠️",
                      title: "Fake Target",
                      description: "Tapping it will cost -1 life",
                    ),

                    const SizedBox(height: 16),

                    /// RULE 3 - GOLDEN TARGET
                    _tutorialRule(
                      emoji: "✨",
                      title: "Golden Target",
                      description: "Tap it to gain +5 bonus points",
                    ),

                    const SizedBox(height: 16),

                    /// RULE 4 - HEART
                    _tutorialRule(
                      emoji: "❤️",
                      title: "Heart Bonus",
                      description: "Appears in Rush Mode, gives +1 life",
                    ),

                    const SizedBox(height: 16),

                    /// RULE 5 - RUSH MODE
                    _tutorialRule(
                      emoji: "⚡",
                      title: "Rush Mode",
                      description: "Intense 7 second challenge with fast targets",
                    ),

                    const SizedBox(height: 28),

                    /// START BUTTON
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        startGame();
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFF8A00),
                              Color(0xFFFF6A00),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF6A00)
                                  .withOpacity(0.6),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "START GAME",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// TUTORIAL RULE WIDGET
  Widget _tutorialRule({
    required String emoji,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 28, decoration: TextDecoration.none),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7),
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// PAUSE / RESUME GAME
  void togglePause() {
    setState(() {
      isPaused = !isPaused;
    });

    if (isPaused) {
      // Pause all timers
      spawnTimer?.cancel();
      difficultyTimer?.cancel();
      fakeTimer?.cancel();
      rushModeTimer?.cancel();
      rushModeBlinkTimer?.cancel();
      rushModeSpawnTimer?.cancel();
      rushModeFakeTimer?.cancel();
      rushModeHeartTimer?.cancel();
      goldenTargetTimer?.cancel();
      _pulseController.stop();
    } else {
      // Resume all timers
      if (!isRushMode) {
        spawnTarget();
        continuousFakeTargetSpawn();
      }
      startDifficultyTimer();
      startGoldenTargetSpawn();
      _pulseController.forward();
    }
  }

  /// CONTINUOUS FAKE TARGET SPAWN - RUNS ALL THE TIME IN NORMAL MODE
  void continuousFakeTargetSpawn() {

    fakeTimer?.cancel();

    fakeTimer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) {

        if (!mounted) {
          timer.cancel();
          return;
        }

        // Only spawn in normal mode
        if (!isRushMode && mounted && !isPaused) {
          final screen = MediaQuery.of(context).size;

          setState(() {
            fakeX = random.nextDouble() * (screen.width - fakeSize);
            fakeY =
                220 + random.nextDouble() * (screen.height - fakeSize - 220);
            showFake = true;
          });

          // Hide after 2 seconds
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted && !isRushMode && !isPaused) {
              setState(() {
                showFake = false;
              });
            }
          });
        }
      },
    );
  }

  /// GOLDEN TARGET SPAWN - SPAWNS EVERY 15 SECONDS
  void startGoldenTargetSpawn() {

    goldenTargetTimer?.cancel();

    goldenTargetTimer = Timer.periodic(
      const Duration(seconds: 15),
      (timer) {

        if (!mounted) {
          timer.cancel();
          return;
        }

        if (!isPaused) {
          spawnGoldenTarget();
        }
      },
    );
  }

  void spawnGoldenTarget() {

    if (!mounted || isPaused) return;

    final screen = MediaQuery.of(context).size;

    setState(() {
      goldenX = random.nextDouble() * (screen.width - goldenSize);
      goldenY =
          220 + random.nextDouble() * (screen.height - goldenSize - 220);
      showGolden = true;
    });

    // Golden target disappears after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && !isPaused) {
        setState(() {
          showGolden = false;
        });
      }
    });
  }

  /// DIFFICULTY INCREASES WITH TIME
  void startDifficultyTimer() {

    difficultyTimer?.cancel();

    difficultyTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {

        if (!mounted) {
          timer.cancel();
          return;
        }

        if (!isPaused) {
          elapsedSeconds += 5;

          if (visibilityTime > 350) {
            visibilityTime -= 100;
          }
        }
      },
    );
  }

  /// RUSH MODE STARTS - FIRST TIME AFTER 10 SECS, THEN EVERY 20/25 SECS
  void startRushMode() {

    rushModeTimer?.cancel();

    rushModeTimer = Timer(const Duration(seconds: 10), () {
      if (mounted && !isPaused) {
        activateRushMode();

        rushModeTimer = Timer.periodic(
          Duration(seconds: firstRushModeActivated ? 25 : 20),
          (timer) {
            if (mounted && !isRushMode && !isPaused) {
              activateRushMode();
            }
          },
        );
      }
    });
  }

  /// ACTIVATE RUSH MODE
  void activateRushMode() {

    if (!mounted || isRushMode || isPaused) return;

    /// RESET HEART TAPPED FLAG FOR NEW RUSH MODE
    heartTappedInRushMode = false;

    /// Mark that first rush mode has been activated
    firstRushModeActivated = true;

    startRushModeBlinking();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted && !isRushMode && !isPaused) {
        setState(() {
          isRushMode = true;
          fakeTimer?.cancel();
        });

        startRushModeSpawning();
        startRushModeFakeTargets();
        startRushModeHearts();

        Future.delayed(const Duration(seconds: 7), () {
          if (mounted && isRushMode && !isPaused) {
            setState(() {
              isRushMode = false;
              showRedEdgeLeft = false;
              showRedEdgeRight = false;
              showFake = false;
              showHeart = false;
              showGolden = false;
            });
            rushModeBlinkTimer?.cancel();
            rushModeSpawnTimer?.cancel();
            rushModeFakeTimer?.cancel();
            rushModeHeartTimer?.cancel();

            spawnTarget();
            continuousFakeTargetSpawn();
          }
        });
      }
    });
  }

  /// RED BLINKING EFFECT FOR RUSH MODE (5 BLINKS)
  void startRushModeBlinking() {

    rushModeBlinkTimer?.cancel();

    int blinkCount = 0;

    rushModeBlinkTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {

        if (!mounted) {
          timer.cancel();
          return;
        }

        if (blinkCount < 10) {
          setState(() {
            showRedEdgeLeft = !showRedEdgeLeft;
            showRedEdgeRight = !showRedEdgeRight;
          });
          blinkCount++;
        } else {
          setState(() {
            showRedEdgeLeft = true;
            showRedEdgeRight = true;
          });
          timer.cancel();
        }
      },
    );
  }

  /// SPAWN TARGETS DURING RUSH MODE - 1 SECOND WITH RESET ON TAP
  void startRushModeSpawning() {

    rushModeSpawnTimer?.cancel();

    spawnNextRushTarget();
  }

  void spawnNextRushTarget() {

    if (!isRushMode || !mounted || isPaused) return;

    final screen = MediaQuery.of(context).size;

    setState(() {
      targetX = random.nextDouble() * (screen.width - targetSize);
      targetY =
          220 + random.nextDouble() * (screen.height - targetSize - 220);
    });

    rushModeSpawnTimer = Timer(const Duration(seconds: 1), () {
      if (isRushMode && mounted && !isPaused) {
        setState(() {
          lives--;
        });

        if (lives <= 0) {
          lives = 0;
          rushModeSpawnTimer?.cancel();
          difficultyTimer?.cancel();
          fakeTimer?.cancel();
          rushModeTimer?.cancel();
          rushModeBlinkTimer?.cancel();
          rushModeFakeTimer?.cancel();
          rushModeHeartTimer?.cancel();
          goldenTargetTimer?.cancel();
          setState(() {
            isRushMode = false;
            showRedEdgeLeft = false;
            showRedEdgeRight = false;
            showFake = false;
            showHeart = false;
            showGolden = false;
          });
          showGameOver();
        } else {
          spawnNextRushTarget();
        }
      }
    });
  }

  /// SPAWN FAKE TARGETS EVERY 2 SECONDS DURING RUSH MODE - RESET ON TAP/DISAPPEAR
  void startRushModeFakeTargets() {

    rushModeFakeTimer?.cancel();

    spawnNextRushModeFake();
  }

  void spawnNextRushModeFake() {

    rushModeFakeTimer?.cancel();

    if (!isRushMode || !mounted || isPaused) return;

    final screen = MediaQuery.of(context).size;

    setState(() {
      fakeX = random.nextDouble() * (screen.width - fakeSize);
      fakeY =
          220 + random.nextDouble() * (screen.height - fakeSize - 220);
      showFake = true;
    });

    rushModeFakeTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && isRushMode && !isPaused) {
        setState(() {
          showFake = false;
        });

        // Respawn after 2 seconds
        spawnNextRushModeFake();
      }
    });
  }

  /// SPAWN HEART BONUS TARGETS DURING RUSH MODE - ONLY ONCE PER RUSH
  void startRushModeHearts() {

    rushModeHeartTimer?.cancel();

    spawnNextHeart();
  }

  void spawnNextHeart() {

    rushModeHeartTimer?.cancel();

    if (!isRushMode || !mounted || heartTappedInRushMode || isPaused) return;

    final screen = MediaQuery.of(context).size;

    setState(() {
      heartX = random.nextDouble() * (screen.width - heartSize);
      heartY =
          220 + random.nextDouble() * (screen.height - heartSize - 220);
      showHeart = true;
    });

    // Heart disappears after 3 seconds if not tapped
    rushModeHeartTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && isRushMode && !heartTappedInRushMode && !isPaused) {
        setState(() {
          showHeart = false;
        });

        // Do NOT respawn if heart was not tapped
      }
    });
  }

  void spawnTarget() {

    spawnTimer?.cancel();

    spawnTimer = Timer.periodic(
      Duration(milliseconds: visibilityTime),
      (timer) {

        if (!mounted) {
          timer.cancel();
          return;
        }

        if (isRushMode || isPaused) {
          return;
        }

        final screen = MediaQuery.of(context).size;

        setState(() {

          targetX = random.nextDouble() * (screen.width - targetSize);

          targetY =
              220 + random.nextDouble() * (screen.height - targetSize - 220);

          lives--;

          if (lives <= 0) {
            lives = 0;
            timer.cancel();
            difficultyTimer?.cancel();
            fakeTimer?.cancel();
            rushModeTimer?.cancel();
            rushModeBlinkTimer?.cancel();
            rushModeSpawnTimer?.cancel();
            rushModeFakeTimer?.cancel();
            rushModeHeartTimer?.cancel();
            goldenTargetTimer?.cancel();
            showGameOver();
          }
        });
      },
    );
  }

  void hitTarget() {

    if (isPaused) return;

    final screen = MediaQuery.of(context).size;

    setState(() {

      score++;

      targetX = random.nextDouble() * (screen.width - targetSize);

      targetY =
          220 + random.nextDouble() * (screen.height - targetSize - 220);

      if (!isRushMode) {
        spawnTarget();
      } else {
        // Reset rush mode target timer on tap
        rushModeSpawnTimer?.cancel();
        spawnNextRushTarget();
      }
    });
  }

  /// FAKE TARGET HIT
  void hitFakeTarget() {

    if (isPaused) return;

    setState(() {
      lives--;
      showFake = false;
    });

    // Reset fake target timer
    if (isRushMode) {
      spawnNextRushModeFake();
    }

    if (lives <= 0) {
      lives = 0;
      spawnTimer?.cancel();
      difficultyTimer?.cancel();
      fakeTimer?.cancel();
      rushModeTimer?.cancel();
      rushModeBlinkTimer?.cancel();
      rushModeSpawnTimer?.cancel();
      rushModeFakeTimer?.cancel();
      rushModeHeartTimer?.cancel();
      goldenTargetTimer?.cancel();
      showGameOver();
    }
  }

  /// HEART BONUS HIT - DISAPPEARS FOR REST OF RUSH MODE
  void hitHeart() {

    if (isPaused) return;

    setState(() {
      lives++;
      showHeart = false;
      heartTappedInRushMode = true;
    });

    // Heart does NOT respawn in this rush mode
    rushModeHeartTimer?.cancel();
  }

  /// GOLDEN TARGET HIT - +5 POINTS
  void hitGolden() {

    if (isPaused) return;

    setState(() {
      score += 5;
      showGolden = false;
    });
  }

  /// SAVE HIGHEST SCORE
  Future<void> saveHighScore() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc =
        FirebaseFirestore.instance.collection("users").doc(user.uid);

    final snap = await doc.get();

    int best = snap.data()?["highScore"] ?? 0;

    if (score > best) {
      await doc.set(
        {"highScore": score},
        SetOptions(merge: true),
      );
    }
  }

  void showGameOver() async {

    await saveHighScore();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) {

        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Center(
            child: Container(
              width: 300,
              padding: const EdgeInsets.symmetric(
                  vertical: 28, horizontal: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.black,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 30,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text(
                    "GAME OVER",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      decoration: TextDecoration.none,
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    "Score : $score",
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white70,
                      decoration: TextDecoration.none,
                    ),
                  ),

                  const SizedBox(height: 26),

                  Column(
                    children: [

                      /// WATCH AD BUTTON - ONLY SHOW IF LESS THAN 2 TIMES USED
                      if (adWatchCount < 2)
                        _gameButton(
                          text: "WATCH AD +1 LIFE",
                          color: Colors.green,
                          onTap: () {
                            Navigator.pop(context);
                            adWatchCount++;
                            showAdCountdown();
                          },
                        ),

                      if (adWatchCount < 2)
                        const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [

                          _gameButton(
                            text: "Exit",
                            color: Colors.grey.shade800,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                          ),

                          _gameButton(
                            text: "Retry",
                            color: const Color(0xFFFF6A00),
                            onTap: () {

                              Navigator.pop(context);

                              setState(() {
                                score = 0;
                                lives = 2;
                                visibilityTime = 1800;
                                elapsedSeconds = 0;
                                showFake = false;
                                showHeart = false;
                                showGolden = false;
                                heartTappedInRushMode = false;
                                showRedEdgeLeft = false;
                                showRedEdgeRight = false;
                                isRushMode = false;
                                isPaused = false;
                                targetX = 100;
                                targetY = 200;
                                adWatchCount = 0;
                                firstRushModeActivated = false;
                              });

                              spawnTimer?.cancel();
                              difficultyTimer?.cancel();
                              fakeTimer?.cancel();
                              rushModeTimer?.cancel();
                              rushModeBlinkTimer?.cancel();
                              rushModeSpawnTimer?.cancel();
                              rushModeFakeTimer?.cancel();
                              rushModeHeartTimer?.cancel();
                              goldenTargetTimer?.cancel();
                              countdownTimer?.cancel();

                              spawnTarget();
                              startDifficultyTimer();
                              continuousFakeTargetSpawn();
                              startGoldenTargetSpawn();
                              startRushMode();
                            },
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// SHOW AD COUNTDOWN (3-2-1) - FIXED TO AVOID BLACK SCREEN
  void showAdCountdown() {

    countdownSeconds = 3;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: StatefulBuilder(
              builder: (context, setCountdownState) {
                // Start countdown timer inside StatefulBuilder
                if (countdownTimer == null || !countdownTimer!.isActive) {
                  countdownTimer = Timer.periodic(
                    const Duration(seconds: 1),
                    (timer) {
                      if (mounted) {
                        if (countdownSeconds > 0) {
                          setCountdownState(() {
                            countdownSeconds--;
                          });
                        } else {
                          timer.cancel();
                          if (mounted) {
                            Navigator.pop(context);
                          }
                          resumeGameFromAd();
                        }
                      }
                    },
                  );
                }

                return Center(
                  child: Container(
                    width: 320,
                    padding: const EdgeInsets.symmetric(
                        vertical: 60, horizontal: 30),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      color: Colors.black.withOpacity(0.95),
                      border: Border.all(
                        color: const Color(0xFFFF6A00).withOpacity(0.6),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.9),
                          blurRadius: 40,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: const Color(0xFFFF6A00).withOpacity(0.3),
                          blurRadius: 50,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        /// HEADER TEXT
                        const Text(
                          "AD COMPLETE",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            decoration: TextDecoration.none,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// SUBTITLE
                        Text(
                          "Game resumes in",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            decoration: TextDecoration.none,
                            letterSpacing: 1,
                          ),
                        ),

                        const SizedBox(height: 32),

                        /// COUNTDOWN NUMBER WITH ANIMATION
                        AnimatedScale(
                          scale: 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF8A00),
                                  Color(0xFFFF6A00),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF6A00)
                                      .withOpacity(0.6),
                                  blurRadius: 30,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                "$countdownSeconds",
                                style: const TextStyle(
                                  fontSize: 90,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        /// PROGRESS INDICATOR
                        Container(
                          height: 4,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: Colors.white.withOpacity(0.1),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: (3 - countdownSeconds) / 3,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                const Color(0xFFFF6A00).withOpacity(0.8),
                              ),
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
        );
      },
    );
  }

  /// RESUME GAME FROM AD WITH SAME SCORE AND NORMAL MODE
  void resumeGameFromAd() {

    if (!mounted) return;

    setState(() {
      lives = 1;
      showFake = false;
      showHeart = false;
      showGolden = false;
      heartTappedInRushMode = false;
      showRedEdgeLeft = false;
      showRedEdgeRight = false;
      isRushMode = false;
      isPaused = false;
      /// SCORE REMAINS THE SAME - NOT RESET!
    });

    spawnTimer?.cancel();
    difficultyTimer?.cancel();
    fakeTimer?.cancel();
    rushModeTimer?.cancel();
    rushModeBlinkTimer?.cancel();
    rushModeSpawnTimer?.cancel();
    rushModeFakeTimer?.cancel();
    rushModeHeartTimer?.cancel();
    goldenTargetTimer?.cancel();
    countdownTimer?.cancel();

    spawnTarget();
    startDifficultyTimer();
    continuousFakeTargetSpawn();
    startGoldenTargetSpawn();
    startRushMode();
  }

  Widget _gameButton({
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: color,
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget hudBox(String label, Color color) {

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 20,
          color: color,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget buildHeart() {
    return Transform.scale(
      scale: 1.2,
      child: const Icon(
        Icons.favorite,
        color: Colors.red,
        size: 70,
        shadows: [
          Shadow(
            blurRadius: 10,
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget buildGoldenTarget() {
    return Container(
      width: goldenSize,
      height: goldenSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFD700),
        border: Border.all(
          color: Colors.white,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.8),
            blurRadius: 20,
            spreadRadius: 5,
          ),
          BoxShadow(
            color: Colors.yellow.withOpacity(0.5),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Center(
        child: Text(
          '✨',
          style: TextStyle(
            fontSize: 40,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  /// BUILD FAKE TARGET - RED WITH BLACK DOT CENTER
  Widget buildFakeTarget() {
    return Container(
      width: fakeSize,
      height: fakeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.red,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.6),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    spawnTimer?.cancel();
    difficultyTimer?.cancel();
    fakeTimer?.cancel();
    rushModeTimer?.cancel();
    rushModeBlinkTimer?.cancel();
    rushModeSpawnTimer?.cancel();
    rushModeFakeTimer?.cancel();
    rushModeHeartTimer?.cancel();
    goldenTargetTimer?.cancel();
    countdownTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
        children: [

          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: Image.asset(
                      "assets/images/game_bg.png",
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),

          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.25),
            ),
          ),

          /// RED EDGE LIGHT LEFT
          if (showRedEdgeLeft)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.8),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          /// RED EDGE LIGHT RIGHT
          if (showRedEdgeRight)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 20,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.8),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          /// SCORE - TOP RIGHT
          Positioned(
            top: 35,
            right: 20,
            child: hudBox("Score : $score", Colors.white),
          ),

          /// LIVES - BELOW SCORE, SAME SIZE
          Positioned(
            top: 90,
            right: 20,
            child: hudBox("Lives : $lives", Colors.redAccent),
          ),

          /// PAUSE BUTTON - TOP RIGHT CORNER (BELOW LIVES)
          Positioned(
            top: 145,
            right: 20,
            child: GestureDetector(
              onTap: togglePause,
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.85),
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    isPaused ? Icons.play_arrow : Icons.pause,
                    color: const Color(0xFFFF6A00),
                    size: 32,
                  ),
                ),
              ),
            ),
          ),

          /// RUSH MODE TEXT ANNOUNCEMENT
          if (isRushMode)
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.7),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Text(
                    "⚡ RUSH MODE ⚡",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),

          /// REAL TARGET (RED) - ALWAYS SHOW IN RUSH MODE
          Positioned(
            left: targetX,
            top: targetY,
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.1)
                  .animate(_pulseController),
              child: GestureDetector(
                onTap: hitTarget,
                child: buildTarget(Colors.red),
              ),
            ),
          ),

          /// FAKE TARGET (RED WITH BLACK DOT CENTER)
          if (showFake)
            Positioned(
              left: fakeX,
              top: fakeY,
              child: ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.1)
                    .animate(_pulseController),
                child: GestureDetector(
                  onTap: hitFakeTarget,
                  child: buildFakeTarget(),
                ),
              ),
            ),

          /// GOLDEN TARGET - BONUS +5 POINTS
          if (showGolden)
            Positioned(
              left: goldenX,
              top: goldenY,
              child: ScaleTransition(
                scale: Tween(begin: 0.8, end: 1.2)
                    .animate(_pulseController),
                child: GestureDetector(
                  onTap: hitGolden,
                  child: buildGoldenTarget(),
                ),
              ),
            ),

          /// HEART BONUS TARGET (DURING RUSH MODE) - APPEARS ONCE PER RUSH
          if (showHeart && isRushMode && !heartTappedInRushMode)
            Positioned(
              left: heartX,
              top: heartY,
              child: ScaleTransition(
                scale: Tween(begin: 0.85, end: 1.15)
                    .animate(_pulseController),
                child: GestureDetector(
                  onTap: hitHeart,
                  child: buildHeart(),
                ),
              ),
            ),

          /// PAUSE OVERLAY
          if (isPaused)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "PAUSED",
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 40),
                      GestureDetector(
                        onTap: togglePause,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.orange.withOpacity(0.9),
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.8),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildTarget(Color color) {
    return Container(
      width: targetSize,
      height: targetSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
      ),
    );
  }
}