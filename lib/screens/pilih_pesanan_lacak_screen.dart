import 'package:flutter/material.dart';
import '../core/lacak_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import 'lacak_pesanan_screen.dart';
import 'pilih_layanan_screen.dart';

/// Pilih pesanan mana yang mau dilacak. Pesanan baru dari alur Pesan muncul di sini.
class PilihPesananLacakScreen extends StatefulWidget {
  const PilihPesananLacakScreen({super.key});

  @override
  State<PilihPesananLacakScreen> createState() => _PilihPesananLacakScreenState();
}

class _PilihPesananLacakScreenState extends State<PilihPesananLacakScreen> {
  final _store = LacakStore.instance;
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);

  void _buka(TrackOrder o) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LacakPesananScreen(order: o)),
      ).then((_) {
        if (mounted) setState(() {}); // status bisa sudah maju
      });

  Widget _kartu(int i, TrackOrder o) {
    final selesai = o.selesai;
    final warna = selesai ? const Color(0xFF2E9E5B) : AppColors.primary;
    return Positioned(
      key: ValueKey(o.no),
      left: 22.5,
      top: 140 + i * 68.0,
      width: 315,
      height: 55,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 250 + i * 60),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: child),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            hoverColor: Colors.transparent,
            onTap: () => _buka(o),
            child: Ink(
              decoration: cardBox(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 17.5,
                    top: 11.5,
                    width: 32,
                    height: 31,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF1FD),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: ico('trk_truck', 22, 16)),
                    ),
                  ),
                  at(
                    63,
                    21,
                    SizedBox(
                      width: 170,
                      child: Text('${o.no} · ${o.service}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(12, FontWeight.w700, Colors.black)),
                    ),
                  ),
                  at(
                    63,
                    38,
                    SizedBox(
                      width: 170,
                      child: Text('${o.kg} kg · ${o.speed} · ${o.shop}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(10, FontWeight.w600, _hint)),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: warna.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(kStatusPil[o.stage], style: ts(10, FontWeight.w700, warna)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        // hanya pesanan yang masih berjalan (belum selesai)
        final items = _store.items.where((o) => !o.selesai).toList();
        final tinggi = 140 + items.length * 68.0 + 40;
        return SubPage(
          title: 'Lacak pesanan',
          height: tinggi > 800 ? tinggi : 800,
          children: [
            at(22, 118, Text('Pesanan yang sedang diproses', style: ts(14, FontWeight.w600, _grey))),
            for (var i = 0; i < items.length; i++) _kartu(i, items[i]),
            if (items.isEmpty) ...[
              at(
                0,
                260,
                SizedBox(
                  width: 360,
                  child: Center(
                    child: Text('Tidak ada pesanan yang sedang diproses', style: ts(14, FontWeight.w600, _grey)),
                  ),
                ),
              ),
              bigButton(
                'Pesan sekarang',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PilihLayananScreen()),
                ),
                top: 300,
              ),
            ],
          ],
        );
      },
    );
  }
}
