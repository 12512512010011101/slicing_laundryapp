import 'package:flutter/material.dart';
import '../core/profil_data.dart';
import '../core/validators.dart';
import '../widgets/abs.dart';

class KeamananScreen extends StatefulWidget {
  const KeamananScreen({super.key});
  @override
  State<KeamananScreen> createState() => _KeamananScreenState();
}

class _KeamananScreenState extends State<KeamananScreen> {
  bool _fingerprint = true;
  bool _face = true;
  bool _twoStep = true;

  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);


  void _info(String t) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t)));

  Future<void> _sheet(String judul, List<Widget> isi) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(
            22, 20, 22, MediaQuery.of(c).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: ts(16, FontWeight.w700, Colors.black)),
            const SizedBox(height: 14),
            ...isi,
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint,
      {bool obscure = false, String? err, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        style: ts(14, FontWeight.w600, Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          errorText: err,
          hintStyle: ts(14, FontWeight.w600, _hint),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  void _gantiPassword() {
    final lama = TextEditingController(),
        baru = TextEditingController(),
        konf = TextEditingController();
    String? e1, e2, e3;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              22, 20, 22, MediaQuery.of(c).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ganti password', style: ts(16, FontWeight.w700, Colors.black)),
              const SizedBox(height: 14),
              _field(lama, 'Password lama', obscure: true, err: e1),
              _field(baru, 'Password baru', obscure: true, err: e2),
              _field(konf, 'Ulangi password baru', obscure: true, err: e3),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    set(() {
                      e1 = lama.text.isEmpty ? 'Password lama wajib diisi' : null;
                      e2 = Validators.password(baru.text);
                      e3 = Validators.konfirmasi(konf.text, baru.text);
                    });
                    if (e1 == null && e2 == null && e3 == null) {
                      Navigator.pop(c);
                      _info('Password berhasil diubah');
                    }
                  },
                  child: const Text('Simpan password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _gantiHp() {
    final hp = TextEditingController(text: ProfilStore.instance.phone);
    String? err;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              22, 20, 22, MediaQuery.of(c).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ganti nomor HP', style: ts(16, FontWeight.w700, Colors.black)),
              const SizedBox(height: 14),
              _field(hp, 'Masukkan nomor HP baru',
                  err: err, type: TextInputType.phone),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    final v = hp.text.trim();
                    if (v.length < 9 || int.tryParse(v.replaceAll(RegExp(r'[+\s-]'), '')) == null) {
                      set(() => err = 'Nomor HP tidak valid');
                      return;
                    }
                    final p = ProfilStore.instance;
                    p.simpan(
                        nama: p.nama, phone: v, email: p.email, tglLahir: p.tglLahir);
                    Navigator.pop(c);
                    setState(() {});
                    _info('Nomor HP berhasil diubah');
                  },
                  child: const Text('Simpan nomor'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String a, String b, {Widget? trailing}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a, style: ts(12, FontWeight.w600, Colors.black)),
              Text(b, style: ts(10, FontWeight.w600, _hint)),
            ]),
          ),
          if (trailing != null) trailing,
        ]),
      );

  void _perangkat() => _sheet('Perangkat yang login', [
        _baris('Samsung SM-A125F', 'Perangkat ini · Kediri'),
        _baris('Chrome di Windows', 'Aktif 2 jam lalu · Kediri'),
        const SizedBox(height: 8),
      ]);

  void _riwayatLogin() => _sheet('Riwayat login', [
        _baris('Hari ini, 09.12', 'Samsung SM-A125F · Kediri'),
        _baris('Kemarin, 19.40', 'Chrome di Windows · Kediri'),
        _baris('2 hari lalu, 07.55', 'Samsung SM-A125F · Kediri'),
        const SizedBox(height: 8),
      ]);

  Widget _row(
    double top,
    Widget icon,
    double iw,
    double ih,
    String title,
    String sub, {
    bool? toggle,
    ValueChanged<bool>? onToggle,
    VoidCallback? onTap,
  }) {
    return Positioned(
      left: 22,
      top: top,
      width: 316,
      height: 56,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: toggle == null ? (onTap ?? () {}) : null,
        child: Ink(
          decoration: cardBox(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 30 - iw / 2,
                top: 28 - ih / 2,
                child: icon,
              ),
              at(58, 21, Text(title, style: ts(12, FontWeight.w600, Colors.black))),
              at(58, 40, Text(sub, style: ts(10, FontWeight.w600, _hint))),
              if (toggle != null)
                Positioned(
                  left: 252,
                  top: 18,
                  child: Toggle(value: toggle, onChanged: onToggle!),
                )
              else
                at(292, 28, ico('chevron', 9, 16), h: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Keamanan',
      children: [
        at(
          22,
          126,
          Text('Informasi Pribadi', style: ts(14, FontWeight.w600, _grey)),
        ),
        _row(
          141,
          ico('fingerprint', 18.5, 21.5),
          18.5,
          21.5,
          'Sidik jari',
          'Login pakai fingerprint',
          toggle: _fingerprint,
          onToggle: (v) => setState(() => _fingerprint = v),
        ),
        _row(
          209,
          ico('faceid', 19.5, 21.5),
          19.5,
          21.5,
          'Pengenalan wajah',
          'Login pakai Face ID',
          toggle: _face,
          onToggle: (v) => setState(() => _face = v),
        ),
        at(22, 285, Text('Password', style: ts(14, FontWeight.w600, _grey))),
        _row(
          300,
          ico('lock_b', 17, 18),
          17,
          18,
          'Ganti password',
          'Terakhir diubah 3 bulan lalu',
          onTap: _gantiPassword,
        ),
        _row(
          368,
          ico('phone_dev', 18.5, 21.5),
          18.5,
          21.5,
          'Ganti nomor HP',
          ProfilStore.instance.phoneTampil,
          onTap: _gantiHp,
        ),
        at(22, 445, Text('Aktivitas', style: ts(14, FontWeight.w600, _grey))),
        _row(
          460,
          ico('phone_dev', 18.5, 21.5),
          18.5,
          21.5,
          'Perangkat yang login',
          '2 perangkat aktif',
          onTap: _perangkat,
        ),
        _row(
          528,
          ico('shield_chk', 15.5, 15.8),
          15.5,
          15.8,
          'Verifikasi dua langkah',
          'Kode OTP saat masuk',
          toggle: _twoStep,
          onToggle: (v) => setState(() => _twoStep = v),
        ),
        _row(
          596,
          ico('clock', 16, 16),
          16,
          16,
          'Riwayat login',
          'Terakhir masuk hari ini, 09.12',
          onTap: _riwayatLogin,
        ),
        bigButton('Simpan', () => Navigator.maybePop(context), top: 690),
      ],
    );
  }
}
