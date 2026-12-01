import 'dart:async';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'abs.dart';

class _Promo {
  final String badge, title, sub;
  final double titleY, badgeX, badgeY, subY, buttonY;
  const _Promo(this.badge, this.title, this.sub,
      {this.titleY = 69, this.badgeX = 33, this.badgeY = 27, this.subY = 113.5, this.buttonY = 132.5});
}

const _promos = [
  _Promo('Promo Special', 'Diskon 50% Cuci\n& Setrika', 'Berlaku s/d 31 Agustus 2026'),
  _Promo('Member Reward', 'Poin 2x Lipat\nSetiap Sabtu', 'Tukar poin jadi diskon laundry'),
  _Promo('Layanan antar', 'Gratis Ongkir\nMin. 3 kg', 'Area Kediri & sekitarnya',
      titleY: 61, badgeX: 37, badgeY: 31, subY: 114.5, buttonY: 138.5),
];

/// Banner promo 3 slide: bisa digeser (jari atau mouse), berganti otomatis,
/// dan titik indikatornya bisa diketuk.
class PromoBanner extends StatefulWidget {
  final VoidCallback onOrder;
  const PromoBanner({super.key, required this.onOrder});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final PageController _c = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _goTo((_page + 1) % _promos.length));
  }

  void _goTo(int i) {
    if (!_c.hasClients) return;
    _c.animateToPage(i, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  Widget _slide(int i) {
    final p = _promos[i];
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      // digambar di ukuran Figma 316x163, lalu diskalakan mengikuti lebar
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: 316,
          height: 163,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset('assets/images/banner_${i + 1}.jpg',
                    fit: BoxFit.fill, filterQuality: FilterQuality.medium),
              ),
              at(p.badgeX, p.badgeY, Text(p.badge, style: ts(8, FontWeight.w700, Colors.white))),
              at(15, p.titleY + 15, // titleY = tengah baris pertama
                  Text(p.title, style: ts(20, FontWeight.w700, Colors.white).copyWith(height: 1.5)),
                  h: 62),
              at(15, p.subY, Text(p.sub, style: ts(10, FontWeight.w600, Colors.white))),
              at(24, p.buttonY, Text('Pesan sekarang', style: ts(10, FontWeight.w700, Colors.white))),
              // area ketuk tombol "Pesan sekarang"
              Positioned(
                left: 15,
                top: p.buttonY - 12,
                width: 97,
                height: 24,
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onOrder),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(int i) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _goTo(i),
        child: SizedBox(
          width: 20,
          height: 20,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == _page ? AppColors.primary : const Color(0xFFAAAAAA),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 316 / 163,
          // di Chrome, geser pakai mouse harus diizinkan dulu
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: PageView.builder(
              controller: _c,
              itemCount: _promos.length,
              onPageChanged: (i) {
                setState(() => _page = i);
                _restartTimer(); // hitung ulang 4 detik setiap ganti slide
              },
              itemBuilder: (_, i) => _slide(i),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (var i = 0; i < _promos.length; i++) _dot(i)],
        ),
      ],
    );
  }
}
