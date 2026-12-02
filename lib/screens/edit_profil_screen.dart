import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _soft = Color(0xFFAAAAAA);

  final _nama = TextEditingController(text: 'Budi Santo');
  String? _namaErr;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Widget _label(double cy, String t) =>
      at(22, cy, Text(t, style: ts(14, FontWeight.w600, Colors.black)));

  void _simpan() {
    final nama = _nama.text.trim();
    String? err;
    if (nama.isEmpty) {
      err = 'Nama belum diisi';
    } else if (nama.length < 3) {
      err = 'Nama minimal 3 huruf';
    }
    setState(() => _namaErr = err);
    if (err != null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profil disimpan')));
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Edit profil',
      children: [
        Positioned(left: 141, top: 111, child: ico('avatar', 78, 78)),
        Positioned(left: 196, top: 118, child: ico('cam', 21, 17)),
        Positioned(
          left: 0,
          right: 0,
          top: 213,
          child: Center(
            child: InkWell(
              onTap: () {}, // TODO: ganti foto
              child: Text('Ganti foto profil', style: ts(14, FontWeight.w600, AppColors.primary)),
            ),
          ),
        ),
        at(22, 260.5, Text('Informasi Pribadi', style: ts(14, FontWeight.w600, _grey))),
        _label(292.7, 'Nama lengkap'),
        PillField(
          top: 305.5,
          icon: ico('f_user', 17, 19.6),
          iconLeft: 22.5,
          hint: 'Masukkan nama lengkap',
          highlighted: true,
          controller: _nama,
          onChanged: (_) {
            if (_namaErr != null) setState(() => _namaErr = null);
          },
        ),
        if (_namaErr != null)
          at(24, 360, Text(_namaErr!, style: ts(11, FontWeight.w600, AppColors.danger))),
        _label(372, 'Nomor HP'),
        PillField(
          top: 386.5,
          icon: ico('f_phone', 19.5, 20),
          iconLeft: 21,
          initial: '+62 853-0110-0011',
          textColor: _soft,
        ),
        _label(451.5, 'Email'),
        PillField(
          top: 467.5,
          icon: ico('f_mail', 23, 16.5),
          iconLeft: 19.5,
          initial: 'budisanto@gmail.com',
          textColor: _soft,
        ),
        _label(535.4, 'Tanggal lahir'),
        PillField(
          top: 548.5,
          icon: ico('f_cal', 18, 20),
          iconLeft: 22,
          hint: 'Tambah tanggal lahir',
        ),
        bigButton('Simpan', _simpan),
      ],
    );
  }
}
