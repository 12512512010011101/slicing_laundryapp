import 'package:flutter/material.dart';
import '../core/pesan_data.dart' show kBulan;
import '../core/profil_data.dart';
import '../core/theme/app_colors.dart';
import '../core/validators.dart';
import '../widgets/abs.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);

  final _profil = ProfilStore.instance;
  late final _nama = TextEditingController(text: _profil.nama);
  late final _phone = TextEditingController(text: _profil.phone);
  late final _email = TextEditingController(text: _profil.email);
  late DateTime? _tgl = _profil.tglLahir;
  String? _namaErr, _phoneErr, _emailErr;

  @override
  void dispose() {
    _nama.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Widget _label(double cy, String t) =>
      at(22, cy, Text(t, style: ts(14, FontWeight.w600, Colors.black)));

  Widget _error(double cy, String? msg) =>
      msg == null ? const SizedBox.shrink() : at(24, cy, Text(msg, style: ts(11, FontWeight.w600, AppColors.danger)));

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final t = await showDatePicker(
      context: context,
      initialDate: _tgl ?? DateTime(sekarang.year - 20, 1, 1),
      firstDate: DateTime(1940),
      lastDate: sekarang,
      helpText: 'Pilih tanggal lahir',
    );
    if (t != null) setState(() => _tgl = t);
  }

  void _simpan() {
    final nama = _nama.text.trim();
    String? namaErr;
    if (nama.isEmpty) {
      namaErr = 'Nama belum diisi';
    } else if (nama.length < 3) {
      namaErr = 'Nama minimal 3 huruf';
    }
    // nomor HP boleh kosong (mis. akun Google), tapi kalau diisi harus benar
    final phoneErr = _phone.text.trim().isEmpty ? null : Validators.phone(_phone.text);
    final emailErr = Validators.email(_email.text);
    setState(() {
      _namaErr = namaErr;
      _phoneErr = phoneErr;
      _emailErr = emailErr;
    });
    if (namaErr != null || phoneErr != null || emailErr != null) return;
    _profil.simpan(nama: nama, phone: _phone.text, email: _email.text, tglLahir: _tgl);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profil disimpan')));
    Navigator.maybePop(context);
  }

  /// Kolom tanggal lahir: diketuk membuka kalender.
  Widget _kolomTanggal() => Positioned(
        left: 22,
        top: 548.5,
        width: 316,
        height: 44,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          hoverColor: Colors.transparent,
          onTap: _pilihTanggal,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFD5D5D5)),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(left: 22, child: ico('f_cal', 18, 20)),
                Padding(
                  padding: const EdgeInsets.only(left: 54, right: 12),
                  child: Text(
                    _tgl == null
                        ? 'Pilih tanggal lahir'
                        : '${_tgl!.day} ${kBulan[_tgl!.month - 1]} ${_tgl!.year}',
                    style: ts(14, FontWeight.w600, _tgl == null ? _hint : Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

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
          controller: _nama,
          onChanged: (_) {
            if (_namaErr != null) setState(() => _namaErr = null);
          },
        ),
        _error(360, _namaErr),
        _label(372, 'Nomor HP'),
        PillField(
          top: 386.5,
          icon: ico('f_phone', 19.5, 20),
          iconLeft: 21,
          hint: 'Masukkan nomor HP',
          controller: _phone,
          keyboardType: TextInputType.phone,
          onChanged: (_) {
            if (_phoneErr != null) setState(() => _phoneErr = null);
          },
        ),
        _error(441, _phoneErr),
        _label(451.5, 'Email'),
        PillField(
          top: 467.5,
          icon: ico('f_mail', 23, 16.5),
          iconLeft: 19.5,
          hint: 'Masukkan email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) {
            if (_emailErr != null) setState(() => _emailErr = null);
          },
        ),
        _error(521, _emailErr),
        _label(535.4, 'Tanggal lahir'),
        _kolomTanggal(),
        bigButton('Simpan', _simpan),
      ],
    );
  }
}
