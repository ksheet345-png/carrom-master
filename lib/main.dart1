import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const CarromApp());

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
  String _diff = 'Medium';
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
                      ),
                      child: const Icon(Icons.adjust, size: 70, color: Color(0xFFB22222)),
                    ),
                    const SizedBox(height: 18),
                    const Text('CARROM MASTER', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFFF5DEB3))),
                    const Text('Classic Board Game', style: TextStyle(fontSize: 15, color: Color(0xFFD2B48C))),
                  ],
                ),
                Column(
                  children: [
                    _btn('VS COMPUTER (AI)', 'Difficulty: $_diff', Icons.smart_toy, const Color(0xFFD97706), () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(isAi: true, diff: _diff)));
                    }),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: ['Easy', 'Medium', 'Hard'].map((l) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(label: Text(l), selected: _diff == l, selectedColor: Colors.amber[700], onSelected: (_) => setState(() => _diff = l)),
                      )).toList(),
                    ),
                    const SizedBox(height: 20),
                    _btn('2 PLAYERS', 'Pass & Play on same phone', Icons.people, const Color(0xFF15803D), () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen(isAi: false, diff: 'Medium')));
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _btn(String t, String s, IconData i, Color c, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(i, color: Colors.white, size: 36),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
              Text(s, style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ]),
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
  final bool isAi;
  final String diff;
  const GameScreen({super.key, required this.isAi, required this.diff});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const double bSize = 340.0;
  static const double pRad = 18.0;
  static const double cRad = 10.5;
  static const double sRad = 14.5;

  List<CarromPiece> pieces = [];
  late CarromPiece striker;
  int p1Score = 0, p2Score = 0, turn = 1;
  double slider = 0.5;
  bool moving = false, pocketed = false;
  String status = 'Player 1 Turn';
  Offset? dragStart, dragNow;
  Timer? timer;

  final List<Offset> pockets = const [Offset(22, 22), Offset(bSize - 22, 22), Offset(22, bSize - 22), Offset(bSize - 22, bSize - 22)];

  @override
  void initState() {
    super.initState();
    _initBoard();
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _initBoard() {
    pieces.clear();
    p1Score = 0; p2Score = 0; turn = 1; slider = 0.5; moving = false; status = 'Player 1 Turn';
    const c = Offset(bSize / 2, bSize / 2);
    pieces.add(CarromPiece(pos: c, radius: cRad, mass: 1.0, type: PieceType.queen));
    for (int i = 0; i < 6; i++) {
      double a = i * pi / 3;
      pieces.add(CarromPiece(pos: c + Offset(cos(a) * cRad * 2.1, sin(a) * cRad * 2.1), radius: cRad, mass: 1.0, type: i % 2 == 0 ? PieceType.white : PieceType.black));
    }
    for (int i = 0; i < 12; i++) {
      double a = i * pi / 6;
      double d = i % 2 == 0 ? cRad * 4.1 : cRad * 3.6;
      pieces.add(CarromPiece(pos: c + Offset(cos(a) * d, sin(a) * d), radius: cRad, mass: 1.0, type: i % 2 == 0 ? PieceType.white : PieceType.black));
    }
    striker = CarromPiece(pos: const Offset(bSize / 2, bSize - 52), radius: sRad, mass: 2.2, type: PieceType.striker);
    pieces.add(striker);
    _resetStriker();
  }

  void _resetStriker() {
    striker.pos = Offset(65 + (bSize - 130) * slider, turn == 1 ? bSize - 52 : 52);
    striker.vel = Offset.zero;
    striker.isPocketed = false;
  }

  void _tick() {
    if (!moving) return;
    bool any = false;
    for (var p in pieces) {
      if (p.isPocketed) continue;
      p.pos += p.vel;
      p.vel *= 0.975;
      if (p.vel.distance < 0.15) { p.vel = Offset.zero; } else { any = true; }
      double m = 14 + p.radius;
      if (p.pos.dx < m) { p.pos = Offset(m, p.pos.dy); p.vel = Offset(-p.vel.dx * 0.82, p.vel.dy); }
      else if (p.pos.dx > bSize - m) { p.pos = Offset(bSize - m, p.pos.dy); p.vel = Offset(-p.vel.dx * 0.82, p.vel.dy); }
      if (p.pos.dy < m) { p.pos = Offset(p.pos.dx, m); p.vel = Offset(p.vel.dx, -p.vel.dy * 0.82); }
      else if (p.pos.dy > bSize - m) { p.pos = Offset(p.pos.dx, bSize - m); p.vel = Offset(p.vel.dx, -p.vel.dy * 0.82); }

      for (var pk in pockets) {
        if ((p.pos - pk).distance < pRad) {
          p.isPocketed = true;
          p.vel = Offset.zero;
          if (p.type == PieceType.striker) {
            pocketed = false;
            if (turn == 1) p1Score = max(0, p1Score - 10); else p2Score = max(0, p2Score - 10);
            status = 'Foul! (-10)';
          } else {
            int pts = p.type == PieceType.queen ? 50 : 10;
            pocketed = true;
            if (turn == 1) p1Score += pts; else p2Score += pts;
          }
          break;
        }
      }
    }

    for (int i = 0; i < pieces.length; i++) {
      for (int j = i + 1; j < pieces.length; j++) {
        var a = pieces[i], b = pieces[j];
        if (a.isPocketed || b.isPocketed) continue;
        Offset diff = b.pos - a.pos;
        double dist = diff.distance, minD = a.radius + b.radius;
        if (dist < minD && dist > 0) {
          Offset n = diff / dist;
          double ov = minD - dist;
          a.pos -= n * (ov * 0.5); b.pos += n * (ov * 0.5);
          Offset rv = b.vel - a.vel;
          double vn = rv.dx * n.dx + rv.dy * n.dy;
          if (vn < 0) {
            double imp = -1.88 * vn / (1 / a.mass + 1 / b.mass);
            a.vel -= (n * imp) / a.mass; b.vel += (n * imp) / b.mass;
          }
        }
      }
    }

    if (!any) {
      moving = false;
      if (!pieces.any((p) => p.type != PieceType.striker && !p.isPocketed)) {
        status = p1Score >= p2Score ? 'Player 1 Wins!' : 'Player 2 Wins!';
      } else {
        if (!pocketed) turn = turn == 1 ? 2 : 1;
        pocketed = false; slider = 0.5; _resetStriker();
        if (turn == 2 && widget.isAi) { status = 'Computer Thinking...'; _aiShot(); }
        else { status = 'Player $turn Turn'; }
      }
    }
    setState(() {});
  }

  void _aiShot() {
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted || turn != 2) return;
      final act = pieces.where((p) => p.type != PieceType.striker && !p.isPocketed).toList();
      if (act.isEmpty) return;
      act.sort((a, b) => a.pos.dy.compareTo(b.pos.dy));
      slider = ((act.first.pos.dx - 65) / (bSize - 130)).clamp(0.1, 0.9);
      _resetStriker();
      double err = widget.diff == 'Hard' ? 0.03 : (widget.diff == 'Medium' ? 0.08 : 0.16);
      Offset dir = act.first.pos - striker.pos;
      double ang = atan2(dir.dy, dir.dx) + (Random().nextDouble() - 0.5) * err;
