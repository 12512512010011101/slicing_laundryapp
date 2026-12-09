import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/theme/app_colors.dart';
import '../core/app_icons.dart';
import '../core/pesan_data.dart';
import '../widgets/topup_parts.dart';
import 'pilih_layanan_screen.dart';
import 'notifikasi_screen.dart';
import 'pilih_pesanan_lacak_screen.dart';
import '../widgets/promo_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  TextStyle _t(double s, FontWeight w, [Color c = Colors.black]) =>
      TextStyle(fontFamily: 'Poppins', fontSize: s, fontWeight: w, color: c);

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  /// Ikon header dengan area ketuk 40x40.
  Widget _headerBtn(Widget icon, VoidCallback onTap) => InkResponse(
        radius: 22,
        onTap: onTap,
        child: SizedBox(width: 40, height: 40, child: Center(child: icon)),
      );

  Widget _header() => Container(
        height: 110,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(22, 56, 14, 0),
        child: Row(
          children: [
            Expanded(
              // FittedBox: kalau tinggi teks melebihi 54 px (mis. saat font belum
              // termuat), teks mengecil sedikit, tidak overflow.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MASLONDRE',
                        style: _t(18, FontWeight.w800, AppColors.primary)),
                    Text('Cucian bersih, hidup lebih ringan',
                        style: _t(11, FontWeight.w400, const Color(0xFF5F6368))),
                  ],
                ),
              ),
            ),
            _headerBtn(
              Stack(
                clipBehavior: Clip.none,
                children: [
                  svgIcon('bell', size: 24),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
              () => _open(const NotifikasiScreen()),
            ),
            // jarak 0: area ketuk 40 px sudah memberi sela 16 px antar ikon
            _headerBtn(svgIcon('cube', size: 24), () => _open(const PilihPesananLacakScreen())),
          ],
        ),
      );

  Widget _serviceCard(int i) {
    final l = kLayanan[i];
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: () => _open(PilihLayananScreen(initialService: i)),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEAEDF5)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 39,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF1FD),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: SvgPicture.asset('assets/icons/${l.icon}.svg'),
                ),
                const SizedBox(height: 6),
                Text(l.name, style: _t(12, FontWeight.w600)),
                Text('${rp(l.price)}/kg',
                    style: _t(12, FontWeight.w600, AppColors.primary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _historyItem(String title, String sub) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(17)),
        child: Row(
          children: [
            svgIcon('hist_shirt', size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _t(13, FontWeight.w600)),
                  Text(sub,
                      style: _t(11, FontWeight.w400, const Color(0xFF5F6368))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F6EC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Selesai',
                  style: _t(10, FontWeight.w600, const Color(0xFF1E9E55))),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _header(),
          const Divider(height: 1, color: Color(0xFFE6E8F0)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
              children: [
                PromoBanner(onOrder: () => _open(const PilihLayananScreen())),
                const SizedBox(height: 14),
                Text('Layanan', style: _t(16, FontWeight.w700)),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 150 / 109,
                  children: [for (var i = 0; i < kLayanan.length; i++) _serviceCard(i)],
                ),
                const SizedBox(height: 20),
                Text('Riwayat', style: _t(16, FontWeight.w700)),
                const SizedBox(height: 12),
                _historyItem('Cuci Kiloan', 'Order #1024 · 3 kg'),
                _historyItem('Setrika', 'Order #1019 · 2 kg'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
