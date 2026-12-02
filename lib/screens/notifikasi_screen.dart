import 'package:flutter/material.dart';
import '../core/lacak_data.dart';
import '../core/notif_data.dart';
import '../widgets/abs.dart';
import '../widgets/track_parts.dart';
import 'lacak_pesanan_screen.dart';
import 'pilih_layanan_screen.dart';

/// Notifikasi: dikelompokkan per hari. Ketuk kartu = tandai dibaca (garis & titik
/// berwarna memudar), lalu buka layar yang terkait (lacak pesanan / pesan baru).
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final List<NotifGroup> _groups = buatNotifikasi();

  static const _grey = Color(0xFF5F6368);

  void _buka(NotifItem n) {
    setState(() => n.unread = false);
    switch (n.target) {
      case NotifTarget.lacak:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LacakPesananScreen(order: TrackOrder.sample(no: n.orderNo ?? '#142')),
          ),
        );
        break;
      case NotifTarget.pesan:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const PilihLayananScreen()));
        break;
      case NotifTarget.tagihan:
      case NotifTarget.none:
        break;
    }
  }

  /// Kartu satu notifikasi di [top]; mengembalikan tinggi kartu lewat [h].
  Widget _kartu(NotifItem n, double top, double h, int bodyLines) {
    final bodyTop = top + 31.5;
    final bodyBottom = bodyTop + bodyLines * 15.0;
    double? amountCy;
    double timeCy;
    if (n.amount != null) {
      amountCy = bodyBottom + 10;
      timeCy = amountCy + 11.3;
    } else {
      timeCy = bodyBottom + 5.8;
    }
    final unread = n.unread;
    final bar = unread ? n.accent : Colors.transparent;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // garis warna di kiri (terlihat dari balik kartu putih yang bergeser 5 px)
        Positioned(
          left: 22,
          top: top,
          width: 310.6,
          height: h,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(7)),
          ),
        ),
        tapCard(
          left: unread ? 27 : 22,
          top: top,
          w: unread ? 311 : 316,
          h: h,
          border: null,
          onTap: () => _buka(n),
          children: [
            iconTile(
              unread ? 12 : 17,
              13,
              38,
              35,
              n.tile,
              ico(n.icon, n.iw, n.ih),
              shadow: true,
            ),
          ],
        ),
        // isi teks (di atas kartu; tidak ikut bergeser)
        IgnorePointer(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              line(85.4, top + 22.2, n.title, ts(12, FontWeight.w600, Colors.black)),
              Positioned(
                left: 85.4,
                top: bodyTop,
                width: 236,
                height: bodyLines * 15.0,
                child: Text(
                  n.body,
                  maxLines: bodyLines,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: n.accent == const Color(0xFFE83D40) ? const Color(0x73000000) : _grey,
                  ),
                ),
              ),
              if (n.amount != null)
                line(85.8, amountCy!, n.amount!, ts(10, FontWeight.w700, n.amountColor ?? _grey), h: 14),
              line(85.4, timeCy, n.time, ts(8, FontWeight.w600, _grey), h: 12),
              Positioned(
                left: 318,
                top: top + 13,
                width: 10,
                height: 10,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 350),
                  opacity: unread ? 1 : 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: n.accent, shape: BoxShape.circle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final out = <Widget>[];
    var bottom = 740.0;
    for (final g in _groups) {
      out.add(at(23.5, g.labelCy, Text(g.label, style: ts(14, FontWeight.w600, _grey))));
      var top = g.firstTop;
      for (final n in g.items) {
        // jumlah baris isi (perkiraan dari panjang teks) -> tinggi kartu
        final lines = n.body.length > 36 ? 2 : 1;
        final h = n.amount != null && lines == 2 ? 95.0 : 81.0;
        out.add(_kartu(n, top, h, lines));
        top += h + 10;
        bottom = top;
      }
    }
    return SubPage(title: 'Notifikasi', height: bottom + 40 > 800 ? bottom + 40 : 800, children: out);
  }
}
