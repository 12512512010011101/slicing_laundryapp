import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'abs.dart';

/// Header 3 langkah (Detail - Jadwal - Konfirmasi). [current]: 0, 1, 2.
List<Widget> stepHeader(int current) {
  const cx = [42.0, 172.0, 302.0];
  const labels = ['Detail', 'Jadwal', 'Konfirmasi'];
  const line = Color(0xFFD9D9D9);
  return [
    const Positioned(left: 0, right: 0, top: 86, height: 1, child: ColoredBox(color: line)),
    const Positioned(left: 0, right: 0, top: 146, height: 1, child: ColoredBox(color: line)),
    for (var i = 0; i < 2; i++)
      Positioned(
        left: cx[i] + 30,
        top: 108,
        width: 70,
        height: 2,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          color: current > i ? AppColors.primary : const Color(0xFFB8BDCC),
        ),
      ),
    for (var i = 0; i < 3; i++) ...[
      Positioned(left: cx[i] - 15, top: 94, width: 30, height: 30, child: _StepDot(i, current)),
      Positioned(
        left: cx[i] - 65,
        width: 130,
        top: 123,
        height: 17,
        child: Center(
          child: Text(
            labels[i],
            style: ts(14, FontWeight.w600, i <= current ? AppColors.primary : const Color(0xFF5F6368)),
          ),
        ),
      ),
    ],
  ];
}

class _StepDot extends StatelessWidget {
  final int i, current;
  const _StepDot(this.i, this.current);

  @override
  Widget build(BuildContext context) {
    final done = i < current;
    final active = i == current;
    final color = (done || active) ? AppColors.primary : const Color(0xFF5F6368);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: done ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
      ),
      child: Center(
        child: done
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : Text('${i + 1}', style: ts(14, FontWeight.w700, color)),
      ),
    );
  }
}

/// Radio bulat 20x20.
class AppRadio extends StatelessWidget {
  final bool on;
  const AppRadio(this.on, {super.key});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: on ? AppColors.primary : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: on ? AppColors.primary : const Color(0xFFAAAAAA), width: 2),
        ),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: on ? 1 : 0,
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 13),
        ),
      );
}

/// Teks rata kanan dengan tepi kanan di [right] dari sisi kanan halaman.
Widget atR(double right, double cy, Widget child, {double h = 24}) => Positioned(
      right: right,
      top: cy - h / 2,
      height: h,
      child: Align(alignment: Alignment.centerRight, child: child),
    );
