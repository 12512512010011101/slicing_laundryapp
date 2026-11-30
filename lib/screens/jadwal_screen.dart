import 'package:flutter/material.dart';
import '../core/pesan_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart';
import 'konfirmasi_screen.dart';

/// Pesan - langkah 2: tanggal & jam jemput.
class JadwalScreen extends StatefulWidget {
  final PesanDraft draft;
  const JadwalScreen({super.key, required this.draft});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);
  static const _days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  static const _slots = [
    ('08:00', false),
    ('09:00', false),
    ('10:00', true),
    ('11:00', true),
    ('12:00', true),
    ('13:00', true),
  ];

  late final DateTime _today = _only(DateTime.now());
  late DateTime _month = DateTime(widget.draft.tanggal.year, widget.draft.tanggal.month);

  PesanDraft get d => widget.draft;

  DateTime _only(DateTime x) => DateTime(x.year, x.month, x.day);
  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _canPrev => DateTime(_month.year, _month.month) .isAfter(DateTime(_today.year, _today.month));

  void _shift(int n) => setState(() => _month = DateTime(_month.year, _month.month + n));

  Widget _cell(DateTime date, int r, int c) {
    final inMonth = date.month == _month.month;
    final past = date.isBefore(_today);
    final selected = _same(date, d.tanggal);
    final isToday = _same(date, _today);
    final cx = 53 + c * 42.33;
    final cy = 255.5 + r * 33;
    Color color;
    if (!inMonth) {
      color = const Color(0x45AAAAAA);
    } else if (past) {
      color = _hint;
    } else if (isToday) {
      color = AppColors.primary;
    } else {
      color = Colors.black;
    }
    return Positioned(
      left: cx - 20,
      top: cy - 16,
      width: 40,
      height: 32,
      child: GestureDetector(
        onTap: (past || !inMonth) ? null : () => setState(() => d.tanggal = _only(date)),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('${date.day}',
                  style: ts(12, FontWeight.w600, selected ? Colors.white : color)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _slot(int i) {
    final s = _slots[i];
    final on = s.$2 && d.jam == s.$1;
    return Positioned(
      left: [22.5, 139.0, 255.5][i % 3],
      top: i < 3 ? 483.5 : 548.5,
      width: 82,
      height: 54,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.transparent,
        onTap: s.$2 ? () => setState(() => d.jam = s.$1) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFEEF1FD) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? AppColors.primary : const Color(0xFFEAEDF5)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s.$1,
                  style: ts(12, FontWeight.w600, !s.$2 ? _hint : (on ? AppColors.primary : Colors.black))),
              const SizedBox(height: 2),
              Text(s.$2 ? 'Tersedia' : 'Penuh', style: ts(10, FontWeight.w600, s.$2 ? _grey : _hint)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month, 1);
    final start = first.subtract(Duration(days: first.weekday % 7));
    final blue = ts(12, FontWeight.w700, AppColors.primary);
    final lbl = ts(12, FontWeight.w600, _grey);
    return SubPage(
      title: 'Jadwal',
      children: [
        ...stepHeader(1),
        at(23, 174.4, Text('Pilih tanggal jemput', style: ts(14, FontWeight.w600, _grey))),
        Positioned(left: 22.5, top: 186.5, width: 315, height: 255, child: DecoratedBox(decoration: cardBox())),
        at(42.3, 206, Text('${kBulan[_month.month - 1]} ${_month.year}', style: ts(14, FontWeight.w600, Colors.black))),
        Positioned(
          left: 255,
          top: 189,
          width: 30,
          height: 25,
          child: InkWell(
            onTap: _canPrev ? () => _shift(-1) : null,
            child: Icon(Icons.chevron_left_rounded, size: 22, color: _canPrev ? Colors.black : _hint),
          ),
        ),
        Positioned(
          left: 290,
          top: 189,
          width: 30,
          height: 25,
          child: InkWell(onTap: () => _shift(1), child: const Icon(Icons.chevron_right_rounded, size: 22)),
        ),
        for (var c = 0; c < 7; c++)
          Positioned(
            left: 53 + c * 42.33 - 20,
            top: 214,
            width: 40,
            height: 24,
            child: Center(child: Text(_days[c], style: ts(12, FontWeight.w600, _grey))),
          ),
        for (var r = 0; r < 6; r++)
          for (var c = 0; c < 7; c++) _cell(start.add(Duration(days: r * 7 + c)), r, c),
        at(23, 468.4, Text('Pilih jam jemput', style: ts(14, FontWeight.w600, _grey))),
        for (var i = 0; i < _slots.length; i++) _slot(i),
        at(23, 628.4, Text('Ringkasan jadwal', style: ts(14, FontWeight.w600, _grey))),
        Positioned(
          left: 22.5,
          top: 641.5,
          width: 315,
          height: 82,
          child: DecoratedBox(decoration: cardBox(color: const Color(0xFFF5F6FA))),
        ),
        at(39.4, 660, Text('Tanggal jemput', style: lbl)),
        atR(43, 660, Text(tglPanjang(d.tanggal), style: blue)),
        at(39.4, 685, Text('Jam jemput', style: lbl)),
        atR(43, 685, Text('${d.jam.replaceAll(':', '.')} WIB', style: blue)),
        at(39.4, 709, Text('Estimasi selesai', style: lbl)),
        atR(43, 709, Text(tglPanjang(d.selesai), style: blue)),
        bigButton('Lanjut ke konfirmasi', () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => KonfirmasiScreen(draft: d)));
        }),
      ],
    );
  }
}
