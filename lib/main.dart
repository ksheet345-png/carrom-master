import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const CarromApp());
}

class CarromApp extends StatelessWidget {
  const CarromApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carrom Master',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _difficulty = 'Medium';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4E2A14), Color(0xFF241106)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD2A679),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF8B4513), width: 6),
                        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 15)],
                      ),
                      child: const Icon(Icons.adjust, size: 70, color: Color(0xFFB22222)),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'CARROM MASTER',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFFF5DEB3)),
                    ),
                    const Text('Classic Board Game', style: TextStyle(fontSize: 15, color: Color(0xFFD2B48C))),
                  ],
                ),
                Column(
                  children: [
                    _menuButton(
                      title: 'VS COMPUTER (AI)',
                      subtitle: 'Difficulty: $_difficulty',
                      icon: Icons.smart_toy,
                      color: const Color(0xFFD97706),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(isAiMode: true, difficulty: _difficulty))),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: ['Easy', 'Medium', 'Hard'].map((level) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ChoiceChip(
                            label: Text(level),
                            selected: _difficulty == level,
                            selectedColor: Colors.amber[700],
                            onSelected: (_) => setState(() => _difficulty = level),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    _menuButton(
                      title: '2 PLAYERS',
                      subtitle: 'Pass & Play on same phone',
                      icon: Icons.people,
                      color: const Color(0xFF15803D),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen(isAiMode: false, difficulty: 'Medium'))),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: const Color(0xFF3E200D),
                      title: const Text('Rules', style: TextStyle(color: Color(0xFFF5DEB3))),
                      content: const Text('1. Slide striker left/right.\n2. Drag striker back and release to shoot.\n3. White/Black = 10 pts, Red Queen = 50 pts.'),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK', style: TextStyle(color: Colors.amber)))],
                    ),
                  ),
                  icon: const Icon(Icons.help_outline, color: Color(0xFFF5DEB3)),
                  label: const Text('How to Play', style: TextStyle(color: Color(0xFFF5DEB3), fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuButton({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))]),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.white70)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }
}

enum PieceType { white, black, queen, striker }

class CarromPiece {
  Offset pos;
  Offset vel;
  double radius;
  double mass;
  PieceType type;
  bool isPocketed;

  CarromPiece({required this.pos, required this.radius, required this.mass, required this.type, this.vel = Offset.zero, this.isPocketed = false});
}

class GameScreen extends StatefulWidget {
  final bool isAiMode;
  final String difficulty;
  const GameScreen({super.key, required this.isAiMode, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const double boardSize = 340.0;
  static const double pocketRadius = 18.0;
  static const double coinRadius = 10.5;
  static const double strikerRadius = 14.5;

  List<CarromPiece> pieces = [];
  late CarromPiece striker;
  int player1Score = 0;
  int player2Score = 0;
  int currentTurn = 1;
  double sliderValue = 0.5;
  bool isMoving = false;
  bool pocketedThisTurn = false;
  String statusMessage = 'Player 1 Turn';
  Offset? dragStart;
  Offset? dragCurrent;
  Timer? gameLoopTimer;

  final List<Offset> pockets = [
    const Offset(22, 22),
    const Offset(boardSize - 22, 22),
    const Offset(22, boardSize - 22),
    const Offset(boardSize - 22, boardSize - 22),
  ];

  @override
  void initState() {
    super.initState();
    _initBoard();
    gameLoopTimer = Timer.periodic(const Duration(milliseconds: 16), (_) => _updatePhysics());
  }

  @override
  void dispose() {
    gameLoopTimer?.cancel();
    super.dispose();
  }

  void _initBoard() {
    pieces.clear();
    player1Score = 0;
    player2Score = 0;
    currentTurn = 1;
    sliderValue = 0.5;
    isMoving = false;
    statusMessage = 'Player 1 Turn';
    const center = Offset(boardSize / 2, boardSize / 2);

    pieces.add(CarromPiece(pos: center, radius: coinRadius, mass: 1.0, type: PieceType.queen));
    for (int i = 0; i < 6; i++) {
      double angle = i * pi / 3;
      pieces.add(CarromPiece(pos: center + Offset(cos(angle) * (coinRadius * 2.1), sin(angle) * (coinRadius * 2.1)), radius: coinRadius, mass: 1.0, type: i % 2 == 0 ? PieceType.white : PieceType.black));
    }
    for (int i = 0; i < 12; i++) {
      double angle = i * pi / 6;
      double dist = (i % 2 == 0) ? coinRadius * 4.1 : coinRadius * 3.6;
      pieces.add(CarromPiece(pos: center + Offset(cos(angle) * dist, sin(angle) * dist), radius: coinRadius, mass: 1.0, type: i % 2 == 0 ? PieceType.white : PieceType.black));
    }
    striker = CarromPiece(pos: const Offset(boardSize / 2, boardSize - 52), radius: strikerRadius, mass: 2.2, type: PieceType.striker);
    pieces.add(striker);
    _resetStrikerPosition();
  }

  void _resetStrikerPosition() {
    double x = 65 + (boardSize - 130) * sliderValue;
    double y = (currentTurn == 1) ? boardSize - 52 : 52;
    striker.pos = Offset(x, y);
    striker.vel = Offset.zero;
    striker.isPocketed = false;
  }

  void _updatePhysics() {
    if (!isMoving) return;
    bool anyMoving = false;

    for (var p in pieces) {
      if (p.isPocketed) continue;
      p.pos += p.vel;
      p.vel *= 0.975;
      if (p.vel.distance < 0.15) {
        p.vel = Offset.zero;
      } else {
        anyMoving = true;
      }

      double margin = 14 + p.radius;
      if (p.pos.dx < margin) {
        p.pos = Offset(margin, p.pos.dy);
        p.vel = Offset(-p.vel.dx * 0.82, p.vel.dy);
      } else if (p.pos.dx > boardSize - margin) {
        p.pos = Offset(boardSize - margin, p.pos.dy);
        p.vel = Offset(-p.vel.dx * 0.82, p.vel.dy);
      }
      if (p.pos.dy < margin) {
        p.pos = Offset(p.pos.dx, margin);
        p.vel = Offset(p.vel.dx, -p.vel.dy * 0.82);
      } else if (p.pos.dy > boardSize - margin) {
        p.pos = Offset(p.pos.dx, boardSize - margin);
