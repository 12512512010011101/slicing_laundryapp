import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/pesan_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart';
import '../widgets/topup_parts.dart';

/// Pembayaran berhasil, dengan animasi: lingkaran muncul, centang tergambar,
/// percikan, lalu teks, struk, dan tombol masuk satu per satu.
class PembayaranBerhasilScreen extends StatefulWidget {
  final PesanDraft draft;
  const PembayaranBerhasilScreen({super.key, required this.draft});

  @override
  State<PembayaranBerhasilScreen> createState() => _PembayaranBerhasilScreenState();
}

class _PembayaranBerhasilScreenState extends State<PembayaranBerhasilScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));

  PesanDraft get d => widget.draft;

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

  Widget _in(double a, double b, Widget child, {double dy = 18}) {
    final v = _iv(a, b);
    return Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    const grey = Color(0xFF5F6368);
    final lbl = ts(12, FontWeight.w600, grey);
    final val = ts(12, FontWeight.w600, AppColors.primary);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final total = (d.total * _iv(0.55, 0.9, Curves.easeOut)).round();
            return AbsPage(
              height: 800,
              children: [
                // percikan di belakang lingkaran
                Positioned(
                  left: 0,
                  top: 0,
                  width: 360,
                  height: 300,
                  child: CustomPaint(painter: _BurstPainter(_iv(0.12, 0.7, Curves.easeOut))),
                ),
                // lingkaran biru + centang
                Positioned(
                  left: 120,
                  top: 90,
                  width: 120,
                  height: 120,
                  child: Transform.scale(
                    scale: _iv(0, 0.28, Curves.easeOutBack),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x553D6FE8), blurRadius: 24, offset: Offset(0, 8))],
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
                Positioned(
                  left: 0,
                  right: 0,
                  top: 232,
                  child: _in(0.45, 0.65,
                      Center(child: Text('Pembayaran berhasil', style: ts(20, FontWeight.w700, Colors.black)))),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 258,
                  child: _in(
                    0.5,
                    0.7,
                    Text(
                      'Pesananmu sudah dikonfirmasi.\nKurir akan menjemput sesuai jadwal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0x73000000),
                      ),
                    ),
                  ),
                ),
                // struk
                Positioned(
                  left: 22.5,
                  top: 302.5,
                  width: 315,
                  height: 253,
                  child: _in(
                    0.58,
                    0.8,
                    DecoratedBox(
                      decoration: cardBox(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          at(19, 21.4, Text('No. Pesanan', style: ts(12, FontWeight.w700, Colors.black, ls: 2))),
                          atR(19, 21.4, Text(d.orderNo, style: ts(12, FontWeight.w700, Colors.black))),
                          at(19, 72, Text('Layanan', style: lbl)),
                          atR(28, 72, Text(d.layanan.name, style: val)),
                          at(19, 99, Text('Berat', style: lbl)),
                          atR(28, 99, Text('${d.kg} kg', style: val)),
                          at(19, 126, Text('Kecepatan', style: lbl)),
                          atR(28, 126, Text(d.kec.name, style: val)),
                          at(19, 153, Text('Jadwal jemput', style: lbl)),
                          atR(28, 153, Text(d.jadwalRingkas, style: val)),
                          const Positioned(left: 0, right: 0, top: 194, height: 1, child: CustomPaint(painter: _DashPainter())),
                          at(19, 225, Text('Total', style: ts(14, FontWeight.w600, grey))),
                          atR(28, 225, Text(rp(total), style: ts(14, FontWeight.w700, AppColors.primary))),
                        ],
                      ),
                    ),
                    dy: 28,
                  ),
                ),
                // estimasi selesai
                Positioned(
                  left: 22.5,
                  top: 572.5,
                  width: 315,
                  height: 39,
                  child: _in(
                    0.7,
                    0.9,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.primary),
                      ),
                                            child: Row(
                        children: [
                          const SizedBox(width: 18),
                          ico('clock_l', 22, 22.5),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Estimasi selesai : ',
                                    style: ts(12, FontWeight.w700, AppColors.primary),
                                  ),
                                  TextSpan(
                                    text: tglPendekLengkap(d.selesai),
                                    style: ts(12, FontWeight.w600, grey),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                  ),
                ),
                // tombol
                Positioned(
                  left: 22,
                  top: 659,
                  width: 316,
                  height: 44,
                  child: _in(0.8, 1.0, _btn('Lacak Pesanan', () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(content: Text('Layar lacak pesanan belum dibuat')));
                  })),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 711,
                  child: _in(
                    0.84,
                    1.0,
                    Row(
                      children: [
                        const SizedBox(width: 49),
                        const Expanded(child: Divider(height: 1, color: Color(0xFFAAAAAA))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('atau', style: ts(14, FontWeight.w600, const Color(0xFFAAAAAA))),
                        ),
                        const Expanded(child: Divider(height: 1, color: Color(0xFFAAAAAA))),
                        const SizedBox(width: 44),
                      ],
                    ),
                    dy: 8,
                  ),
                ),
                Positioned(
                  left: 22,
                  top: 730,
                  width: 316,
                  height: 44,
                  child: _in(0.88, 1.0, _btn('Ke beranda', () {
                    Navigator.popUntil(context, (r) => r.isFirst);
                  }), dy: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap) => ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        ),
        child: Text(label, style: ts(14, FontWeight.w600, Colors.white)),
      );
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

/// Percikan titik + gelombang yang memudar di sekeliling lingkaran.
class _BurstPainter extends CustomPainter {
  final double t; // 0..1
  _BurstPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    const center = Offset(180, 150);
    final fade = 1 - t;
    // gelombang
    canvas.drawCircle(
      center,
      60 + 55 * t,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.primary.withOpacity(0.35 * fade),
    );
    // titik-titik
    const n = 14;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n + 0.25;
      final dist = 70 + (i.isEven ? 48 : 30) * t;
      final pos = center + Offset(math.cos(a), math.sin(a)) * dist;
      canvas.drawCircle(
        pos,
        (i.isEven ? 4.5 : 3) * fade + 0.5,
        Paint()..color = (i % 3 == 0 ? const Color(0xFF9DB8F5) : AppColors.primary).withOpacity(fade),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter o) => o.t != t;
}

/// Garis putus-putus.
class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = 1;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0.5), Offset(math.min(x + 7, size.width), 0.5), p);
      x += 12;
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) => false;
}
