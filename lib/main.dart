import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyGame());
}

class MyGame extends StatelessWidget {
  const MyGame({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer audioPlayer = AudioPlayer();
  late final AnimationController controller;
  final Stopwatch clock = Stopwatch();
  final Random random = Random();

  double playerY = 0;
  double velocity = 0;
  double speed = 260;
  double score = 200;
  int coins = 0;
  double spawnTimer = 0;
  double lastTime = 0;

  bool gameOver = false;
  bool started = false;
  bool jumpInProgress = false;
  // Animation de chute
bool falling = false;
double fallTimer = 0; 

  final double playerSize = 36;
  final double gravity = 1500;
  final double jumpForce = 620;

  final List<double> holes = [];
  final List<double> signs = [];
  // Mode tir
bool shootingMode = false;
final List<Offset> targets = [];
Offset? crosshairPosition;
int targetsDestroyed = 0;
double shootingTimer = 0;
double nextShootingDelay = 8.0;
double signSpawnTimer = 0;
double nextSignDelay = 3.0;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(days: 1),
    );

    controller.addListener(updateGame);
    controller.repeat();
    clock.start();
  }

  void updateGame() {
  final now = clock.elapsedMicroseconds / 1000000;
  double dt = now - lastTime;
  lastTime = now;

  if (dt > 0.05) dt = 0.05;

  if (!started || gameOver || !mounted) return;
  // Animation de chute
if (falling) {
  setState(() {
    fallTimer += dt;
    playerY += 500 * dt;

    if (fallTimer >= 0.8) {
      fallTimer = 0.8;
      falling = false;
      gameOver = true;
    }
  });
  return;
}

  // Déclenchement du mini-jeu de tir
  if (shootingMode) return;

  if (score >= 150) {
    shootingTimer += dt;

    if (shootingTimer >= nextShootingDelay) {
      shootingMode = true;
      targets.clear();

targets.addAll([
  const Offset(250, 150),
  const Offset(400, 100),
  const Offset(550, 170),
  const Offset(350, 230),
  const Offset(600, 250),
]);
      targetsDestroyed = 0;
      shootingTimer = 0;
    }
  }

    setState(() {
      score += dt * 10;
      speed += dt * 5;

      velocity += gravity * dt;
      playerY += velocity * dt;

      if (playerY > 0) {
  playerY = 0;
  velocity = 0;

  if (jumpInProgress) {
    jumpInProgress = false;
    coins++;
  }
}

      spawnTimer += dt;

      // Apparition des trous
      if (spawnTimer > 1.2 + random.nextDouble() * 2.0) {
        double newHole = 0;
        bool holeNearSign = false;

        for (int attempt = 0; attempt < 30; attempt++) {
          newHole = 850 + random.nextDouble() * 150;

          holeNearSign = signs.any(
            (sign) =>
                newHole < sign + 85 + 50 &&
                newHole + 105 + 50 > sign,
          );

          if (!holeNearSign) break;
        }

        if (!holeNearSign) {
          holes.add(newHole);
        }

        spawnTimer = 0;
      }

      // Apparition des panneaux à partir de 200 points
      if (score >= 200) {
        signSpawnTimer += dt;

        if (signSpawnTimer >= nextSignDelay) {
          double newSign = 0;
          bool signNearHole = false;

          for (int attempt = 0; attempt < 30; attempt++) {
            newSign = 850 + random.nextDouble() * 150;

            signNearHole = holes.any(
              (hole) =>
                  newSign < hole + 105 + 50 &&
                  newSign + 85 + 50 > hole,
            );

            if (!signNearHole) break;
          }

          if (!signNearHole) {
            signs.add(newSign);
          }

          signSpawnTimer = 0;
          nextSignDelay = 2.5 + random.nextDouble() * 2.0;
        }
           }

      // Déplacement des trous
      for (int i = 0; i < holes.length; i++) {
        holes[i] -= speed * dt;
      }
      for (int i = 0; i < signs.length; i++) {
  signs[i] -= speed * dt;
}

signs.removeWhere((x) => x < -150);

      holes.removeWhere((x) => x < -150);

      const playerX = 85.0;
      const holeWidth = 105.0;

      for (final hole in holes) {
        final playerOverHole =
            playerX + playerSize > hole &&
            playerX < hole + holeWidth;

        if (playerOverHole && playerY >= -5 && !falling) {
  falling = true;
  fallTimer = 0;
  velocity = 0;
}
      }
       // Collision avec les panneaux
      for (final sign in signs) {
        final playerOverSign =
            playerX + playerSize > sign &&
            playerX < sign + 85;

        final playerHitsSign =
            playerY < -94 && playerY > -175;

        if (playerOverSign && playerHitsSign) {
          gameOver = true;
        }
      }
    });
  }

  void jump() {
    if (gameOver) {
      restart();
      return;
    }

    if (!started) {
  setState(() => started = true);

  audioPlayer.setReleaseMode(ReleaseMode.loop);
  audioPlayer.play(AssetSource('audio/musique.mp3'));
}

    if (playerY == 0) {
  setState(() {
    velocity = -jumpForce;
    jumpInProgress = true;
  });
}
}

  void restart() {
    setState(() {
      playerY = 0;
      falling = false;
fallTimer = 0;
      velocity = 0;
      speed = 260;
      score = 0;
      spawnTimer = 0;
      holes.clear();
      signs.clear();
signSpawnTimer = 0;
nextSignDelay = 3.0;
      gameOver = false;
      started = true;
      lastTime = clock.elapsedMicroseconds / 1000000;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final groundY = constraints.maxHeight * 0.72;

          return MouseRegion(
  onHover: (event) {
    if (shootingMode) {
      setState(() {
        crosshairPosition = event.localPosition;
      });
    }
  },
  child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
  if (shootingMode) {
    final tapPosition = details.localPosition;

    for (int i = targets.length - 1; i >= 0; i--) {
      if ((targets[i] - tapPosition).distance < 30) {
        setState(() {
          targets.removeAt(i);
          targetsDestroyed++;

          if (targets.isEmpty) {
            shootingMode = false;
            nextShootingDelay = 8 + random.nextDouble() * 8;
            shootingTimer = 0;
          }
        });
        break;
      }
    }
  } else {
    jump();
  }
},
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: GamePainter(
                      playerY: playerY,
                      groundY: groundY,
                      holes: holes,
                      signs: signs,
                      score: score,
                      shootingMode: shootingMode,
targets: targets,
fallTimer: fallTimer,
                    ),
                  ),
                ),

                Positioned(
                  top: 55,
                  left: 25,
                  child: Text(
                    'SCORE : ${score.toInt()}',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
  top: 92,
  left: 25,
  child: Text(
    'PIÈCES : $coins',
    style: const TextStyle(
      fontSize: 25,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  ),
),

                if (!started && !gameOver)
                  const Center(
                    child: Text(
                      'TOUCHE POUR JOUER',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                if (gameOver)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'GAME OVER',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Score : ${score.toInt()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: restart,
                            child: const Text('RECOMMENCER'),
                          ),
                        ],
                      ),
                    ),
                  ),

                
                if (started && !gameOver)
                  const Positioned(
                    bottom: 30,
                    left: 0,
                    right: 0,
                    child: Text(
                      'TOUCHE L’ÉCRAN POUR SAUTER',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
}


class GamePainter extends CustomPainter {
  final double playerY;
  final double groundY;
  final List<double> signs;
  final List<double> holes;
  final double score;
  final bool shootingMode;
final List<Offset> targets;
final double fallTimer;

  GamePainter({
    required this.playerY,
    required this.groundY,
    required this.holes,
    required this.signs,  
    required this.score,
required this.shootingMode,
required this.targets,
required this.fallTimer,
});

  @override
  void paint(Canvas canvas, Size size) {
    final bool highway = score >= 200;

    // Arrière-plan
    final background = Paint()
      ..color = highway
          ? const Color(0xFF59636D)
          : const Color(0xFF75C9FF);

    canvas.drawRect(Offset.zero & size, background);

    final sun = Paint()..color = Colors.yellow;
    canvas.drawCircle(Offset(size.width - 65, 100), 35, sun);

    // Sol
    final ground = Paint()
      ..color = highway
          ? const Color(0xFF30343A)
          : const Color(0xFF328C3C);

    final groundLine = Paint()
      ..color = highway ? Colors.white : const Color(0xFF205D2A)
      ..strokeWidth = 5;

    double position = 0;
    final sortedHoles = [...holes]..sort();

    for (final hole in sortedHoles) {
      if (hole > position) {
        canvas.drawRect(
          Rect.fromLTRB(position, groundY, hole, size.height),
          ground,
        );

        canvas.drawLine(
          Offset(position, groundY),
          Offset(hole, groundY),
          groundLine,
        );
      }

      position = max(position, hole + 105);
    }

    if (position < size.width) {
      canvas.drawRect(
        Rect.fromLTRB(position, groundY, size.width, size.height),
        ground,
      );

      canvas.drawLine(
        Offset(position, groundY),
        Offset(size.width, groundY),
        groundLine,
      );
    }

    // Bandes blanches de l'autoroute
    if (highway) {
      final roadMark = Paint()
        ..color = Colors.white
        ..strokeWidth = 5;

      for (double x = 0; x < size.width; x += 65) {
        canvas.drawLine(
          Offset(x, groundY + 45),
          Offset(x + 30, groundY + 45),
          roadMark,
        );
      }
    }
    

        
    // Panneaux suspendus au plafond
    if (highway) {
      final supportPaint = Paint()
        ..color = const Color(0xFFB0B0B0)
        ..strokeWidth = 5;

      final signPaint = Paint()
        ..color = const Color(0xFF087A45);

      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'SORTIE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      for (final sign in signs) {
        final rect = Rect.fromLTWH(
          sign,
          groundY - 175,
          85,
          45,
        );

        // Deux attaches reliées au plafond
        canvas.drawLine(
          Offset(sign + 15, 0),
          Offset(sign + 15, rect.top),
          supportPaint,
        );

        canvas.drawLine(
          Offset(sign + 70, 0),
          Offset(sign + 70, rect.top),
          supportPaint,
        );

        // Panneau vert
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(5),
          ),
          signPaint,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(5),
          ),
          borderPaint,
        );

        textPainter.paint(
          canvas,
          Offset(sign + 10, rect.top + 13),
        );
      }
    }

    // Personnage
    final playerPaint = Paint();

final playerOpacity = fallTimer > 0
    ? (1.0 - fallTimer / 0.8).clamp(0.0, 1.0).toDouble()
    : 1.0;

playerPaint.color = const Color(0xFFFF5722)
    .withValues(alpha: playerOpacity);

    final player = Rect.fromLTWH(
      85,
      groundY - 36 + playerY,
      36,
      36,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        player,
        const Radius.circular(9),
      ),
      playerPaint,
    );

    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(110, player.top + 10),
      5,
      eyePaint,
    );

    final pupilPaint = Paint()..color = Colors.black;
    canvas.drawCircle(
      Offset(112, player.top + 10),
      2,
      pupilPaint,
    );
    // Mini-jeu de tir : affichage des cibles
if (shootingMode) {
  final targetPaint = Paint()
    ..color = Colors.red;

  final centerPaint = Paint()
    ..color = Colors.white;

  for (final target in targets) {
    canvas.drawCircle(target, 22, targetPaint);
    canvas.drawCircle(target, 12, centerPaint);
    canvas.drawCircle(target, 5, targetPaint);
  }
}
// Pistolet du personnage
if (shootingMode) {
  final weaponPaint = Paint()
    ..color = const Color(0xFF424242);

  canvas.drawRect(
    Rect.fromLTWH(112, player.top + 19, 20, 7),
    weaponPaint,
  );

  canvas.drawRect(
    Rect.fromLTWH(117, player.top + 25, 6, 9),
    weaponPaint,
  );
}

    // Trous
    final holePaint = Paint()..color = const Color(0xFF17202A);

    for (final hole in holes) {
      canvas.drawRect(
        Rect.fromLTWH(hole, groundY, 105, size.height - groundY),
        holePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}