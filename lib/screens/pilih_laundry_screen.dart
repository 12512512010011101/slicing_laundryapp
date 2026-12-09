import 'package:flutter/material.dart';
import '../core/pesan_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';

/// Pilih laundry. Hasilnya dikirim balik lewat Navigator.pop(context, laundry).
class PilihLaundryScreen extends StatefulWidget {
  final Laundry selected;
  const PilihLaundryScreen({super.key, required this.selected});

  @override
  State<PilihLaundryScreen> createState() => _PilihLaundryScreenState();
}

class _PilihLaundryScreenState extends State<PilihLaundryScreen> {
  static const _hint = Color(0xFFAAAAAA);
  String _cari = '';

  List<Laundry> get _hasil {
    final q = _cari.trim().toLowerCase();
    if (q.isEmpty) return kLaundry;
    return kLaundry
        .where((l) => l.name.toLowerCase().contains(q) || l.alamat.toLowerCase().contains(q))
        .toList();
  }

  Widget _kartu(int i, Laundry l) {
    final on = l.name == widget.selected.name;
    return Positioned(
      key: ValueKey('${l.name}-$_cari'),
      left: 22.5,
      top: 172 + i * 68.0,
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
            onTap: () => Navigator.pop(context, l),
            child: Ink(
              decoration: BoxDecoration(
                color: on ? const Color(0xFFEEF1FD) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: on ? AppColors.primary : const Color(0xFFEAEDF5)),
              ),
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
                        color: on ? Colors.white : const Color(0xFFEEF1FD),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: ico('washer', 17.1, 20)),
                    ),
                  ),
                  at(
                    63,
                    21,
                    SizedBox(
                      width: 170,
                      child: Text(l.name,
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
                      child: Text(l.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(10, FontWeight.w600, _hint)),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 0,
                    bottom: 0,
                    width: 62,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(l.jarak, style: ts(12, FontWeight.w600, AppColors.primary)),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: AppColors.accent),
                            const SizedBox(width: 2),
                            Text('${l.rating}', style: ts(10, FontWeight.w600, const Color(0xFF5F6368))),
                          ],
                        ),
                      ],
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
    final hasil = _hasil;
    final tinggi = 172 + hasil.length * 68.0 + 40;
    return SubPage(
      title: 'Pilih laundry',
      height: tinggi > 800 ? tinggi : 800,
      children: [
        // kolom cari
        Positioned(
          left: 24.5,
          top: 105.5,
          width: 311,
          height: 35,
          child: DecoratedBox(
            decoration: cardBox(),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(left: 15.5, child: ico('search', 14, 14)),
                Padding(
                  padding: const EdgeInsets.only(left: 38, right: 12),
                  child: TextField(
                    onChanged: (v) => setState(() => _cari = v),
                    style: ts(14, FontWeight.w600, Colors.black),
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isCollapsed: true,
                      hintText: 'Cari nama laundry',
                      hintStyle: ts(14, FontWeight.w600, _hint),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        at(22, 154, Text('Laundry terdekat', style: ts(14, FontWeight.w600, const Color(0xFF5F6368)))),
        for (var i = 0; i < hasil.length; i++) _kartu(i, hasil[i]),
        if (hasil.isEmpty)
          at(
            0,
            230,
            SizedBox(
              width: 360,
              child: Center(
                child: Text('Laundry tidak ditemukan', style: ts(14, FontWeight.w600, const Color(0xFF5F6368))),
              ),
            ),
          ),
      ],
    );
  }
}
