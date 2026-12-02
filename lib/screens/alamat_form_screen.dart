import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/alamat_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';

/// Tambah alamat (index: null) / Edit alamat ke-[index].
class AlamatFormScreen extends StatefulWidget {
  final int? index;
  const AlamatFormScreen({super.key, this.index});
  @override
  State<AlamatFormScreen> createState() => _AlamatFormScreenState();
}

class _AlamatFormScreenState extends State<AlamatFormScreen> {
  final _store = AlamatStore.instance;
  late final Alamat? _lama = widget.index == null ? null : _store.items[widget.index!];
  late int _type = _lama?.jenis ?? 0; // 0 Rumah, 1 Kos, 2 Kantor
  late String _jalan = _lama?.jalan ?? '';
  late String _detail = _lama?.detail ?? '';
  late String _catatan = _lama?.catatan ?? '';

  static const _grey = Color(0xFF5F6368);
  static const _types = [
    ('Rumah', 'house_sm', 19.0, 17.0, 22.5, 39.6),
    ('Kos', 'kos_sm', 16.0, 16.0, 129.5, 146.7),
    ('Kantor', 'office_sm', 17.0, 16.0, 236.5, 256.7),
  ];

  Widget _chip(int i) {
    final t = _types[i];
    final on = i == _type;
    final color = on ? AppColors.primary : const Color(0xFFAAAAAA);
    return Positioned(
      left: t.$5,
      top: 578.5,
      width: 101,
      height: 26,
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => setState(() => _type = i),
        child: Ink(
          decoration: BoxDecoration(
            color: on ? const Color(0xFFEEF1FD) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: on ? AppColors.primary : const Color(0xFFD5D5D5)),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: t.$6 - t.$5 - 0.5,
                child: SvgPicture.asset(
                  'assets/icons/${t.$2}.svg',
                  width: t.$3,
                  height: t.$4,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
              ),
              Positioned(
                left: (i == 0 ? 61.8 : i == 1 ? 175.8 : 285.8) - t.$5 - 0.5,
                child: Text(t.$1, style: ts(12, FontWeight.w600, on ? Colors.black : color)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _simpan() {
    if (_jalan.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Nama jalan belum diisi')));
      return;
    }
    final baru = Alamat(
      jenis: _type,
      jalan: _jalan.trim(),
      detail: _detail.trim(),
      catatan: _catatan.trim(),
    );
    if (widget.index == null) {
      _store.tambah(baru);
    } else {
      _store.ubah(widget.index!, baru);
    }
    Navigator.pop(context);
  }

  void _hapus() {
    // tutup layar dulu supaya form tidak membaca data yang sudah dihapus
    Navigator.pop(context);
    _store.hapus(widget.index!);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.index != null;
    final street = _lama?.jalan ?? '';
    return SubPage(
      title: edit ? 'Edit alamat' : 'Tambah alamat',
      children: [
        at(22, 118.4, Text(edit ? 'Alamat tersimpan' : 'Pilih lokasi di peta', style: ts(14, FontWeight.w600, _grey))),
        // peta
        Positioned(
          left: 22,
          top: 131,
          width: 316,
          height: 160,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                SvgPicture.asset(
                  'assets/icons/${edit ? 'map_edit' : 'map_add'}.svg',
                  width: 316,
                  height: 160,
                  fit: BoxFit.fill,
                ),
                Positioned(
                  left: 54,
                  top: 123,
                  height: 27,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Center(
                        child: Text(
                          edit ? street : 'Geser peta untuk memilih lokasi',
                          style: ts(12, FontWeight.w600, const Color(0xFF111827)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        at(22, 317.2, Text('Nama jalan/lokasi', style: ts(14, FontWeight.w600, _grey))),
        PillField(
          top: 331.5,
          icon: ico('target', 18.5, 18),
          iconLeft: 13.5,
          initial: _lama?.jalan,
          hint: 'Masukkan nama jalan atau lokasi',
          onChanged: (v) => _jalan = v,
          fontSize: 12,
          textLeft: 45,
          highlighted: true,
          height: 43,
        ),
        at(22, 406, Text('Detail (RT/RW, Blok, No. Apartemen)', style: ts(14, FontWeight.w600, _grey))),
        PillField(
          top: 420,
          icon: ico('exclaim', 20, 22),
          iconLeft: 13,
          initial: _lama?.detail,
          onChanged: (v) => _detail = v,
          hint: 'Masukkan detail alamat',
          fontSize: 12,
          textLeft: 47,
          height: 44,
        ),
        at(22, 495, Text('Catatan untuk kurir', style: ts(14, FontWeight.w600, _grey))),
        PillField(
          top: 509,
          icon: ico('note', 20.5, 20),
          iconLeft: 13,
          initial: _lama?.catatan,
          onChanged: (v) => _catatan = v,
          hint: 'Tulis catatan (opsional)',
          fontSize: 12,
          textLeft: 47,
          height: 44,
        ),
        for (var i = 0; i < 3; i++) _chip(i),
        if (edit && _store.items.length > 1)
          Positioned(
            left: 0,
            right: 0,
            top: 672,
            child: Center(
              child: TextButton(
                onPressed: _hapus,
                child: Text('Hapus alamat', style: ts(14, FontWeight.w600, const Color(0xFFE83D40))),
              ),
            ),
          ),
        bigButton(
          edit ? 'Simpan perubahan' : 'Gunakan alamat ini',
          _simpan,
          icon: 'pin_w',
          iw: 15.5,
          ih: 18,
        ),
      ],
    );
  }
}
