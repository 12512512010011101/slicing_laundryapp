import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart';

class _Order {
  final String id, title, kg, date, service, price, status;
  const _Order(this.id, this.title, this.kg, this.date, this.service, this.price, this.status);
}

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});
  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _tab = 0;

  static const _grey = Color(0xFF5F6368);
  static const _tabs = [
    ('Semua', 56.0, 67.0),
    ('Aktif', 141.0, 68.0),
    ('Selesai', 224.0, 84.0),
    ('Batal', 313.0, 72.0),
  ];

  static const _agustus = [
    _Order('#142', 'Cuci & setrika', '5kg', '26 Agu 2026', 'Regular', 'Rp 30.000', 'Diproses'),
    _Order('#138', 'Cuci kering', '2kg', '23 Agu 2026', 'Express', 'Rp 30.000', 'Diproses'),
    _Order('#131', 'Setrika saja', '2kg', '20 Agu 2026', 'Regular', 'Rp 8.000', 'Selesai'),
  ];
  static const _juli = [
    _Order('#124', 'Cuci & setrika', '2kg', '20 Agu 2026', 'Regular', 'Rp 8.000', 'Dibatalkan'),
  ];

  /// Status yang ditampilkan tiap tab (urutan sama dengan [_tabs]; null = semua).
  static const _filter = [null, 'Diproses', 'Selesai', 'Dibatalkan'];

  List<_Order> _saring(List<_Order> daftar) {
    final status = _filter[_tab];
    return status == null ? daftar : daftar.where((o) => o.status == status).toList();
  }

  Widget _badge(String status) {
    if (status == 'Dibatalkan') {
      return Positioned(
        left: 209,
        top: 28,
        width: 84,
        height: 23,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x66E83D40),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(status, style: ts(12, FontWeight.w600, const Color(0xFFE83D40)))),
        ),
      );
    }
    final selesai = status == 'Selesai'; // hijau, sama dengan lencana di Beranda
    return Positioned(
      left: 218.5,
      top: 28.5,
      width: 75,
      height: 22,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selesai ? const Color(0xFFE6F6EC) : Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: selesai ? null : Border.all(color: const Color(0xFFE7E1E1)),
        ),
        child: Center(
            child: Text(status,
                style: ts(12, FontWeight.w600, selesai ? const Color(0xFF1E9E55) : AppColors.primary)),
          ),
      ),
    );
  }

  Widget _card(double top, _Order o, int urutan) {
    final info = ts(12, FontWeight.w600, _grey);
    return Positioned(
      // key per tab supaya animasi diputar ulang setiap ganti kategori
      key: ValueKey('kartu-$_tab-$urutan'),
      left: 22,
      top: top,
      width: 316,
      height: 123,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 280 + urutan * 80),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
        ),
        child: DecoratedBox(
        decoration: cardBox(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            at(20, 18.5, Text(o.id, style: ts(12, FontWeight.w600, Colors.black))),
            at(20, 46.4, Text(o.title, style: ts(12, FontWeight.w600, Colors.black))),
            _badge(o.status),
            at(19, 72, ico('bag_s', 12, 12)),
            at(36.7, 75, Text(o.kg, style: info)),
            at(91, 72, ico('cal_s', 12, 12)),
            at(107.8, 75, Text(o.date, style: info)),
            at(220, 72, ico('clock_s', 13, 13)),
            at(238.3, 75, Text(o.service, style: info)),
            const Positioned(
              left: 0,
              right: 0,
              top: 90,
              child: Divider(height: 1, thickness: 1, color: Color(0xFFEAEDF5)),
            ),
            at(20.7, 108, Text('Total', style: ts(12, FontWeight.w600, _grey))),
            atR(20, 108, Text(o.price, style: ts(12, FontWeight.w700, AppColors.primary))),
          ],
        ),
      ),
      ),
    );
  }

  /// Judul bulan + kartu, posisinya dihitung dari hasil saringan.
  (List<Widget>, double) _daftar() {
    final isi = <Widget>[];
    var y = 153.0; // titik tengah judul bulan
    var urutan = 0;
    for (final (bulan, semua) in const [('Agustus 2026', _agustus), ('Juli 2026', _juli)]) {
      final orders = _saring(semua);
      if (orders.isEmpty) continue; // bulan kosong tidak ditampilkan
      isi.add(at(22.4, y, Text(bulan, style: ts(14, FontWeight.w600, _grey))));
      var top = y + 18;
      for (final o in orders) {
        isi.add(_card(top, o, urutan++));
        top += 132;
      }
      y = top + 17;
    }
    if (isi.isEmpty) {
      isi.add(at(0, 300, SizedBox(
        width: 360,
        child: Center(child: Text('Belum ada pesanan', style: ts(14, FontWeight.w600, _grey))),
      )));
    }
    return (isi, y);
  }

  @override
  Widget build(BuildContext context) {
    final (daftar, bawah) = _daftar();
    return AbsPage(
      height: bawah > 770 ? bawah : 770,
      children: [
        pageTitle('Riwayat pesanan'),
        // latar biru yang meluncur ke tab terpilih
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          left: _tabs[_tab].$2 - _tabs[_tab].$3 / 2,
          top: 103.5,
          width: _tabs[_tab].$3,
          height: 21,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(11)),
          ),
        ),
        // tab filter
        for (var i = 0; i < _tabs.length; i++)
          Positioned(
            left: _tabs[i].$2 - _tabs[i].$3 / 2,
            top: 103.5,
            width: _tabs[i].$3,
            height: 21,
            child: InkWell(
              borderRadius: BorderRadius.circular(11),
              hoverColor: Colors.transparent,
              onTap: () => setState(() => _tab = i),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: ts(14, FontWeight.w600, i == _tab ? Colors.white : const Color(0x80000000)),
                  child: Text(_tabs[i].$1),
                ),
              ),
            ),
          ),
        ...daftar,
      ],
    );
  }
}