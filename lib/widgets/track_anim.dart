import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'abs.dart';

/// Dasar animasi yang berulang terus. [builder] menerima progres 0..1.
class _Loop extends StatefulWidget {
  final Duration duration;
  final Widget Function(double t) builder;
  const _Loop({required this.duration, required this.builder});

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) => widget.builder(_c.value),
      );
}

/// Mesin cuci 26x30: isi tabung berputar, badannya bergetar halus.
class WasherSpin extends StatelessWidget {
  const WasherSpin({super.key});

  @override
  Widget build(BuildContext context) => _Loop(
        duration: const Duration(milliseconds: 1200),
        builder: (t) => Transform.rotate(
          angle: math.sin(t * 2 * math.pi * 6) * 0.035, // getaran
          alignment: Alignment.bottomCenter,
          child: CustomPaint(size: const Size(26, 30), painter: _WasherPainter(t)),
        ),
      );
}

class _WasherPainter extends CustomPainter {
  final double t;
  _WasherPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final biru = Paint()..color = AppColors.primary;
    final putih = Paint()..color = Colors.white;

    // badan
    canvas.drawRRect(
      RRect.fromLTRBR(1.5, 1.5, 24.5, 28.5, const Radius.circular(4.3)),
      biru,
    );
    // tombol
    canvas.drawCircle(const Offset(7.3, 7), 1.5, putih);
    canvas.drawCircle(const Offset(11.6, 7), 1.5, putih);
    canvas.drawRRect(RRect.fromLTRBR(14.3, 5.5, 20.2, 8.5, const Radius.circular(1.5)), putih);

    // pintu tabung
    const pusat = Offset(13, 17.6);
    canvas.drawCircle(pusat, 7.2, putih);
    canvas.drawCircle(pusat, 5.1, biru);

    // isi tabung: air bergelombang + gelembung, berputar
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: pusat, radius: 5.2)));
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(t * 2 * math.pi);
    final gelombang = Path()
      ..moveTo(-6, 0)
      ..cubicTo(-2.5, -3, 2.5, 3, 6, 0);
    canvas.drawPath(
      gelombang,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(const Offset(1, -3.2), 0.9, putih);
    canvas.drawCircle(const Offset(-1.5, 3.2), 0.7, putih);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WasherPainter o) => o.t != t;
}

/// Truk kurir 33x24: maju mundur, roda berputar, sedikit berguncang.
class TruckDrive extends StatelessWidget {
  const TruckDrive({super.key});

  @override
  Widget build(BuildContext context) => _Loop(
        duration: const Duration(milliseconds: 1600),
        builder: (t) {
          final maju = math.sin(t * 2 * math.pi); // -1..1
          final guncang = math.sin(t * 2 * math.pi * 8) * 0.5;
          // sudut roda mengikuti jarak tempuh: mundur = berputar terbalik
          final putar = maju * 4 / 3;
          return Transform.translate(
            offset: Offset(maju * 4, 0),
            child: SizedBox(
              width: 33,
              height: 26,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(left: 0, top: guncang, child: ico('trk_truck', 33, 24)),
                  Positioned.fill(child: CustomPaint(painter: _WheelPainter(putar))),
                ],
              ),
            ),
          );
        },
      );
}

class _WheelPainter extends CustomPainter {
  final double angle;
  _WheelPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in const [Offset(13.4, 22.8), Offset(23.7, 22.8)]) {
      canvas.drawCircle(c, 3, Paint()..color = AppColors.primary);
      final jari = Paint()
        ..color = Colors.white
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 2; i++) {
        final a = angle + i * math.pi / 2;
        final d = Offset(math.cos(a), math.sin(a)) * 1.8;
        canvas.drawLine(c - d, c + d, jari);
      }
    }
  }

  @override
  bool shouldRepaint(_WheelPainter o) => o.angle != angle;
}
