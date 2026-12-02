import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primary_button.dart';
import 'main_shell.dart';

/// Akun berhasil dibuat, dengan animasi: lingkaran muncul, centang tergambar,
/// gelombang + konfeti, lalu teks dan tombol masuk satu per satu.
class AccountCreatedScreen extends StatefulWidget {
  final String title, message, buttonLabel;
  /// Aksi tombol. Kosong = masuk ke beranda (MainShell).
  final void Function(BuildContext context)? onDone;
  const AccountCreatedScreen({
    super.key,
    this.title = 'Akun berhasil dibuat!',
    this.message = 'Selamat datang di Ning Laundry,\nyuk mulai pesan laundry\npertamamu.',
    this.buttonLabel = 'Ke beranda',
    this.onDone,
  });

  @override
  State<AccountCreatedScreen> createState() => _AccountCreatedScreenState();
}

class _AccountCreatedScreenState extends State<AccountCreatedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));

  @override
  void initState() {
    super.initState();
    _c.forward();
    Future.delayed(const Duration(milliseconds: 450), HapticFeedback.mediumImpact);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progres 0..1 untuk rentang [a, b] dari total animasi.
  double _iv(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  /// Muncul memudar sambil naik.
  Widget _in(double a, double b, Widget child, {double dy = 18}) {
    final v = _iv(a, b);
    return Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: child),
    );
  }

  Widget _badge() => SizedBox(
        width: 120,
        height: 120,
        child: CustomPaint(
          painter: _BurstPainter(_iv(0.14, 0.62, Curves.easeOut)),
          foregroundPainter: _ConfettiPainter(_iv(0.25, 1.0, Curves.linear)),
          child: Transform.scale(
            scale: _iv(0, 0.28, Curves.easeOutBack),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x553D6FE8), blurRadius: 24, offset: Offset(0, 8)),
                ],
              ),
              child: CustomPaint(
                painter: _CheckPainter(
                  ring: _iv(0.2, 0.45, Curves.easeInOut),
                  tick: _iv(0.42, 0.62, Curves.easeOut),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
                  child: Column(
                    children: [
                      const SizedBox(height: 170),
                      _badge(),
                      const SizedBox(height: 65),
                      _in(
                        0.45,
                        0.65,
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      _in(
                        0.55,
                        0.75,
                        Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: Color(0x73000000),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _in(
                        0.72,
                        0.92,
                        SizedBox(
                          width: double.infinity,
                          child: PrimaryButton(
                            label: widget.buttonLabel,
                            onPressed: () {
                              final selesai = widget.onDone;
                              if (selesai != null) {
                                selesai(context);
                              } else {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MainShell()),
                                  (route) => false,
                                );
                              }
                            },
                          ),
                        ),
                        dy: 24,
                      ),
                      const SizedBox(height: 26),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cincin + centang yang "digambar" bertahap.
class _CheckPainter extends CustomPainter {
  final double ring, tick;
  _CheckPainter({required this.ring, required this.tick});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final c = size.center(Offset.zero);
    final r = size.width * 0.21;
    if (ring > 0) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), -0.35, 5.0 * ring, false, p);
    }
    if (tick > 0) {
      final path = Path()
        ..moveTo(c.dx - r * 0.45, c.dy + r * 0.05)
        ..lineTo(c.dx - r * 0.1, c.dy + r * 0.42)
        ..lineTo(c.dx + r * 0.95, c.dy - r * 0.75);
      for (final m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * tick), p);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckPainter o) => o.ring != ring || o.tick != tick;
}

/// Gelombang yang melebar dan memudar di sekeliling lingkaran.
class _BurstPainter extends CustomPainter {
  final double t; // 0..1
  _BurstPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      60 + 55 * t,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.primary.withValues(alpha: 0.35 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_BurstPainter o) => o.t != t;
}

/// Konfeti yang menyembur dari tengah, lalu jatuh sambil berputar.
class _ConfettiPainter extends CustomPainter {
  final double t; // 0..1
  _ConfettiPainter(this.t);

  static const _colors = [
    AppColors.primary,
    AppColors.accent,
    Color(0xFF9DB8F5),
    Color(0xFF1E9E55),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final acak = math.Random(7); // seed tetap supaya lintasannya konsisten
    final fade = t < 0.7 ? 1.0 : (1 - t) / 0.3;
    final sebar = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 36; i++) {
      final sudut = acak.nextDouble() * 2 * math.pi;
      final jarak = 75 + acak.nextDouble() * 85;
      final putar = (acak.nextDouble() - 0.5) * 14;
      final arah = Offset(math.cos(sudut), math.sin(sudut));
      // mulai di tepi lingkaran supaya tidak menutupi centang
      final pos = center + arah * (62 + (jarak - 62) * sebar) + Offset(0, 90 * t * t);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(putar * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 8, height: i.isEven ? 4 : 8),
          const Radius.circular(2),
        ),
        Paint()..color = _colors[i % _colors.length].withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}