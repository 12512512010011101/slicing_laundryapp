import 'package:flutter/material.dart';
import '../core/pesan_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart';
import '../widgets/topup_parts.dart';
import 'jadwal_screen.dart';
import 'pilih_laundry_screen.dart';

/// Pesan - langkah 1: pilih layanan, berat, kecepatan, laundry.
class PilihLayananScreen extends StatefulWidget {
  /// Layanan yang sudah terpilih (mis. dari kartu layanan di Home). Null = belum ada yang terpilih.
  final int? initialService;
  const PilihLayananScreen({super.key, this.initialService});

  @override
  State<PilihLayananScreen> createState() => _PilihLayananScreenState();
}

class _PilihLayananScreenState extends State<PilihLayananScreen> {
  final PesanDraft d = PesanDraft();
  bool _dipilih = false; // layanan baru dianggap terpilih setelah diketuk

  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);

  @override
  void initState() {
    super.initState();
    final i = widget.initialService;
    if (i != null) {
      d.layanan = kLayanan[i.clamp(0, kLayanan.length - 1).toInt()];
      _dipilih = true;
    }
  }

  Widget _svcCard(int i) {
    final l = kLayanan[i];
    final on = _dipilih && identical(d.layanan, l);
    return Positioned(
      left: i % 2 == 0 ? 22.5 : 187.5,
      top: i < 2 ? 187.5 : 304.5,
      width: 150,
      height: 109,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: () => setState(() {
          d.layanan = l;
          _dipilih = true;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFEEF1FD) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? AppColors.primary : const Color(0xFFEAEDF5)),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: 55, top: 13, child: ico(l.icon, 40, 39)),
              Positioned(
                left: 0,
                right: 0,
                top: 59,
                child: Center(child: Text(l.name, style: ts(12, FontWeight.w600, Colors.black))),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 77,
                child: Center(
                  child: Text('${rp(l.price)}/kg', style: ts(12, FontWeight.w600, AppColors.primary)),
                ),
              ),
              if (l.name == 'Premium')
                Positioned(
                  left: 9,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                    child: Text('Lengkap', style: ts(8, FontWeight.w700, Colors.white)),
                  ),
                ),
              Positioned(
                left: 120.5,
                top: 9.5,
                child: AnimatedScale(
                  scale: on ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBtn(double left, IconData icon, VoidCallback? onTap) => Positioned(
        left: left,
        top: 484,
        width: 36,
        height: 36,
        child: InkWell(
          customBorder: const CircleBorder(),
          hoverColor: Colors.transparent,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEAEDF5)),
            ),
            child: Icon(icon, size: 20, color: onTap == null ? _hint : AppColors.primary),
          ),
        ),
      );

  Widget _speedChip(int i) {
    final k = kKecepatan[i];
    final on = identical(d.kec, k);
    return Positioned(
      left: [22.5, 135.5, 248.5][i],
      top: 572.5,
      width: 89,
      height: 45,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.transparent,
        onTap: () => setState(() => d.kec = k),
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
              Text(k.name, style: ts(12, FontWeight.w600, Colors.black)),
              const SizedBox(height: 3),
              Text(k.sub, style: ts(10, FontWeight.w600, on ? AppColors.primary : _hint)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Pesan',
      children: [
        ...stepHeader(0),
        at(23, 174.3, Text('Pilih layanan', style: ts(14, FontWeight.w600, _grey))),
        for (var i = 0; i < kLayanan.length; i++) _svcCard(i),
        at(23, 439.5, Text('Sesuaikan berat', style: ts(14, FontWeight.w600, _grey))),
        _stepBtn(86, Icons.remove_rounded, _dipilih && d.kg > 1 ? () => setState(() => d.kg--) : null),
        Positioned(
          left: 139,
          top: 464.5,
          width: 82,
          height: 75,
          child: DecoratedBox(
            decoration: cardBox(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Harga', style: ts(14, FontWeight.w600, Colors.black)),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: Text('${d.kg} kg', key: ValueKey(d.kg), style: ts(14, FontWeight.w600, _grey)),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: Text(_dipilih ? rp(d.total) : '-', key: ValueKey(_dipilih ? d.total : -1), style: ts(12, FontWeight.w600, _grey)),
                ),
              ],
            ),
          ),
        ),
        _stepBtn(238, Icons.add_rounded, _dipilih && d.kg < 30 ? () => setState(() => d.kg++) : null),
        at(23, 560, Text('Kecepatan', style: ts(14, FontWeight.w600, _grey))),
        for (var i = 0; i < kKecepatan.length; i++) _speedChip(i),
        at(23, 645, Text('Pilih laundry', style: ts(14, FontWeight.w600, _grey))),
        Positioned(
          left: 22.5,
          top: 658.5,
          width: 315,
          height: 55,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            hoverColor: Colors.transparent,
            onTap: () async {
              final l = await Navigator.push<Laundry>(
                context,
                MaterialPageRoute(builder: (_) => PilihLaundryScreen(selected: d.laundry)),
              );
              if (l != null && mounted) setState(() => d.laundry = l);
            },
            child: Ink(
              decoration: cardBox(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 19.5,
                    top: 11.5,
                    width: 32,
                    height: 31,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: const Color(0xFFEEF1FD), borderRadius: BorderRadius.circular(8)),
                      child: Center(child: ico('washer', 18.7, 21.6)),
                    ),
                  ),
                  at(
                    75,
                    21.3,
                    SizedBox(
                      width: 190,
                      child: Text(d.laundry.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(14, FontWeight.w700, Colors.black)),
                    ),
                  ),
                  at(
                    75,
                    40,
                    SizedBox(
                      width: 190,
                      child: Text(d.laundry.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(10, FontWeight.w600, _hint)),
                    ),
                  ),
                  at(278.5, 27.5, ico('chevron', 9, 16), h: 16),
                ],
              ),
            ),
          ),
        ),
        bigButton('Lanjut ke jadwal', () {
          if (!_dipilih) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Pilih layanan dulu')));
            return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (_) => JadwalScreen(draft: d)));
        }),
      ],
    );
  }
}