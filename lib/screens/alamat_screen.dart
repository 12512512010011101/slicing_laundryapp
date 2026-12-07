import 'package:flutter/material.dart';
import '../core/alamat_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import 'alamat_form_screen.dart';

class AlamatScreen extends StatefulWidget {
  const AlamatScreen({super.key});
  @override
  State<AlamatScreen> createState() => _AlamatScreenState();
}

class _AlamatScreenState extends State<AlamatScreen> {
  final _store = AlamatStore.instance;
  String _q = '';

  /// Indeks alamat yang cocok dengan kata kunci (nama jenis, jalan, detail).
  List<int> get _cocok {
    final k = _q.trim().toLowerCase();
    return [
      for (var i = 0; i < _store.items.length; i++)
        if (k.isEmpty ||
            '${_store.items[i].nama} ${_store.items[i].jalan} ${_store.items[i].detail}'
                .toLowerCase()
                .contains(k))
          i
    ];
  }

  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);

  /// Ikon (nama, lebar, tinggi) untuk tiap jenis: Rumah, Kos, Kantor.
  static const _ikon = [('house', 22.0, 22.0), ('kos', 20.0, 19.5), ('office', 20.0, 19.0)];

  Widget _tile(Widget icon) => Positioned(
        left: 17.5,
        top: 11.5,
        width: 32,
        height: 31,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: const Color(0xFFEEF1FD), borderRadius: BorderRadius.circular(8)),
          child: Center(child: icon),
        ),
      );

  Widget _item(double top, Widget icon, String title, String sub, Widget right,
      {VoidCallback? onTap}) {
    return Positioned(
      left: 22.5,
      top: top,
      width: 315,
      height: 55,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: onTap,
        child: Ink(
          decoration: cardBox(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _tile(icon),
              at(73.3, 20, Text(title, style: ts(12, FontWeight.w600, Colors.black))),
              at(
                73.3,
                40.5,
                SizedBox(
                  width: 190,
                  child: Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(12, FontWeight.w600, _hint)),
                ),
              ),
              right,
            ],
          ),
        ),
      ),
    );
  }

  void _open([int? index]) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => AlamatFormScreen(index: index)));

  /// Sisi kanan kartu: tombol Edit + kotak centang.
  Widget _aksi(int i) {
    final on = i == _store.terpilih;
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: 218,
            top: 8,
            width: 44,
            height: 24,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _open(i),
              child: Center(child: Text('Edit', style: ts(11, FontWeight.w700, AppColors.primary))),
            ),
          ),
          Positioned(
            left: 270.5,
            top: 14.5,
            width: 27,
            height: 25,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (c, v) => ScaleTransition(scale: v, child: c),
              child: on
                  ? KeyedSubtree(key: const ValueKey(true), child: ico('check_badge', 27, 25))
                  : Center(
                      key: const ValueKey(false),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: const Color(0xFFD5D5D5), width: 1.5),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu alamat ke-[i]; alamat yang baru ditambah muncul memudar sambil naik.
  Widget _kartu(int i, int pos) {
    final a = _store.items[i];
    final ikon = _ikon[a.jenis];
    return Positioned(
      key: ObjectKey(a),
      left: 0,
      right: 0,
      top: 265.5 + pos * 68,
      height: 55,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
        ),
        // Material sendiri supaya latar kartu (Ink) ikut memudar & bergeser
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              _item(
                0,
                ico(ikon.$1, ikon.$2, ikon.$3),
                a.nama,
                a.jalan,
                _aksi(i),
                onTap: () => _store.pilih(i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // layar digambar ulang setiap isi AlamatStore berubah
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) => _halaman(context),
    );
  }

  Widget _halaman(BuildContext context) {
    // kalau alamat sudah banyak, tombol bawah ikut turun
    final cocok = _cocok;
    final bawah = 265.5 + (cocok.isEmpty ? 1 : cocok.length) * 68 + 20;
    final tombol = bawah > 730 ? bawah : 730.0;
    return SubPage(
      title: 'Alamat',
      height: tombol + 70,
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
                    onChanged: (v) => setState(() => _q = v),
                    textInputAction: TextInputAction.search,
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
                      hintText: 'Cari atau tentukan lokasi',
                      hintStyle: ts(14, FontWeight.w600, _hint),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // tambah alamat baru
        Positioned(
          left: 22.5,
          top: 167.5,
          width: 315,
          height: 57,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            hoverColor: Colors.transparent,
            onTap: () => _open(),
            child: Ink(
              decoration: cardBox(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 14.5,
                    top: 9.5,
                    width: 38,
                    height: 37,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                      child: Center(child: ico('plus_big', 24, 23)),
                    ),
                  ),
                  at(63.9, 23.4,
                      Text('Tambah alamat baru', style: ts(14, FontWeight.w600, AppColors.primary))),
                  at(65.3, 39.8,
                      Text('Ketuk untuk menambah lokasi', style: ts(12, FontWeight.w600, _hint))),
                ],
              ),
            ),
          ),
        ),
        at(22, 252.4, Text('Alamat tersimpan', style: ts(14, FontWeight.w600, _grey))),
        for (var j = 0; j < cocok.length; j++) _kartu(cocok[j], j),
        if (cocok.isEmpty)
          at(22, 285,
              Text('Tidak ada alamat yang cocok dengan "${_q.trim()}"',
                  style: ts(12, FontWeight.w600, _hint))),
        bigButton('Gunakan alamat ini', () => Navigator.pop(context, _store.terpilih),
            top: tombol),
      ],
    );
  }
}