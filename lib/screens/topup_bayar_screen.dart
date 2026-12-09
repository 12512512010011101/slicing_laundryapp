import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/wallet_data.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart' show AppRadio;
import '../widgets/topup_parts.dart';
import 'account_created_screen.dart';

/// Top up - langkah 2: instruksi pembayaran sesuai metode, lalu "Saya sudah bayar".
/// Belum terhubung ke bank/e-wallet sungguhan: nomor dan QR hanya contoh.
class TopUpBayarScreen extends StatefulWidget {
  final int amount;
  final int method; // 0 Transfer Bank, 1 QRIS, 2 E-Wallet
  const TopUpBayarScreen({super.key, required this.amount, required this.method});

  @override
  State<TopUpBayarScreen> createState() => _TopUpBayarScreenState();
}

class _TopUpBayarScreenState extends State<TopUpBayarScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);
  static const _banks = ['BCA', 'Mandiri', 'BRI', 'BNI'];
  static const _wallets = ['DANA', 'GoPay', 'OVO', 'ShopeePay'];

  /// Logo e-wallet (assets/images). ShopeePay belum punya logo, jadi ditulis teks.
  static const _logo = {
    'DANA': 'assets/images/pay_dana.png',
    'GoPay': 'assets/images/pay_gopay.png',
    'OVO': 'assets/images/pay_ovo.png',
  };

  int _pilih = 0;
  bool _loading = false;

  bool get _qris => widget.method == 1;
  List<String> get _opsi => widget.method == 0 ? _banks : _wallets;

  /// Nomor virtual account contoh, berubah mengikuti bank dan nominal.
  String get _va {
    final angka = ((widget.amount * 7919 + (_pilih + 1) * 104729) % 100000000000)
        .toString()
        .padLeft(11, '0');
    final penuh = '88$angka';
    return RegExp(r'.{1,4}').allMatches(penuh).map((m) => m[0]).join(' ');
  }

  List<String> get _langkah {
    if (_qris) {
      return [
        'Buka aplikasi pembayaran apa pun yang mendukung QRIS.',
        'Pilih Scan, lalu arahkan kamera ke kode QR di atas.',
        'Cek nominal ${rp(widget.amount)}, lalu konfirmasi pembayaran.',
      ];
    }
    if (widget.method == 0) {
      return [
        'Buka aplikasi mobile banking ${_opsi[_pilih]}.',
        'Pilih Transfer, lalu Virtual Account.',
        'Masukkan nomor di atas dan bayar ${rp(widget.amount)}.',
      ];
    }
    return [
      'Buka aplikasi ${_opsi[_pilih]} di HP kamu.',
      'Cari tagihan dari Maslondre.',
      'Cek nominal ${rp(widget.amount)}, lalu konfirmasi.',
    ];
  }

  Future<void> _bayar() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1500)); // simulasi verifikasi
    if (!mounted) return;
    WalletStore.instance.tambah(widget.amount);
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => AccountCreatedScreen(
          title: 'Top up berhasil!',
          message: 'Saldo LaundryPay bertambah\n${rp(widget.amount)}.',
          buttonLabel: 'Kembali',
          onDone: (ctx) => Navigator.popUntil(ctx, (r) => r.isFirst),
        ),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
      (route) => route.isFirst,
    );
  }

  Widget _chip(int i) {
    final on = i == _pilih;
    return Positioned(
      left: 22 + i * 81.0,
      top: 228,
      width: 73,
      height: 32,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.transparent,
        onTap: () => setState(() => _pilih = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFEEF1FD) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? AppColors.primary : const Color(0xFFEAEDF5)),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(_opsi[i],
                  style: ts(12, FontWeight.w600, on ? AppColors.primary : _grey)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuVa() => Positioned(
        left: 22,
        top: 280,
        width: 316,
        height: 96,
        child: DecoratedBox(
          decoration: cardBox(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              at(19, 22, Text('Nomor virtual account', style: ts(12, FontWeight.w600, _grey))),
              at(
                19,
                52,
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(_va,
                      key: ValueKey(_va),
                      style: ts(18, FontWeight.w700, AppColors.primary, ls: 1.2)),
                ),
                h: 28,
              ),
              Positioned(
                right: 12,
                top: 38,
                width: 56,
                height: 28,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _va.replaceAll(' ', '')));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(content: Text('Nomor disalin')));
                  },
                  child: Center(child: Text('Salin', style: ts(12, FontWeight.w700, AppColors.primary))),
                ),
              ),
              at(19, 80, Text('Contoh: belum terhubung ke bank sungguhan', style: ts(10, FontWeight.w600, _hint))),
            ],
          ),
        ),
      );

  /// Kartu e-wallet ke-[i]; disusun ke bawah, satu kartu per baris.
  Widget _kartuWallet(int i) {
    final nama = _wallets[i];
    final on = i == _pilih;
    final logo = _logo[nama];
    return Positioned(
      left: 22,
      top: 220 + i * 63.0,
      width: 316,
      height: 55,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: () => setState(() => _pilih = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: on ? AppColors.primary : const Color(0xFFEAEDF5),
              width: on ? 1.5 : 1,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                width: 110,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: logo != null
                      ? Image.asset(logo, height: 24, fit: BoxFit.contain)
                      : Text(nama, style: ts(16, FontWeight.w800, const Color(0xFFEE4D2D))),
                ),
              ),
              Positioned(left: 272, top: 17.5, child: AppRadio(on)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuQr() => Positioned(
        left: 22,
        top: 228,
        width: 316,
        height: 262,
        child: DecoratedBox(
          decoration: cardBox(),
          child: Stack(
            children: [
              Positioned(
                left: 48,
                top: 18,
                width: 220,
                height: 220,
                child: CustomPaint(painter: _QrPainter(widget.amount)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 242,
                child: Center(
                  child: Text('Contoh QR, belum terhubung ke QRIS sungguhan',
                      style: ts(10, FontWeight.w600, _hint)),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final langkahTop = _qris ? 530.0 : (widget.method == 0 ? 410.0 : 512.0);
    return SubPage(
      title: 'Pembayaran',
      children: [
        // total
        Positioned(
          left: 22,
          top: 100,
          width: 316,
          height: 84,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(17)),
            child: Stack(
              children: [
                at(20, 26, Text('Total pembayaran', style: ts(12, FontWeight.w600, Colors.white))),
                at(20, 56, Text(rp(widget.amount), style: ts(24, FontWeight.w700, Colors.white, ls: 1.5)), h: 32),
              ],
            ),
          ),
        ),
        if (_qris) ...[
          at(22, 207, Text('Scan kode QR', style: ts(14, FontWeight.w600, _grey))),
          _kartuQr(),
        ] else ...[
          at(22, 207, Text(widget.method == 0 ? 'Pilih bank' : 'Pilih e-wallet', style: ts(14, FontWeight.w600, _grey))),
          if (widget.method == 0) ...[
            for (var i = 0; i < _opsi.length; i++) _chip(i),
            _kartuVa(),
          ] else ...[
            for (var i = 0; i < _wallets.length; i++) _kartuWallet(i),
            at(22, 484, Text('Contoh: belum terhubung ke e-wallet sungguhan',
                style: ts(10, FontWeight.w600, _hint))),
          ],
        ],
        at(22, langkahTop, Text('Cara bayar', style: ts(14, FontWeight.w600, _grey))),
        // satu kolom: jarak antar langkah tetap 12 px, berapa pun baris teksnya
        Positioned(
          left: 22,
          top: langkahTop + 18,
          width: 316,
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == 2 ? 0 : 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: const BoxDecoration(
                            color: Color(0xFFEEF1FD), shape: BoxShape.circle),
                        child: Center(
                            child: Text('${i + 1}',
                                style: ts(11, FontWeight.w700, AppColors.primary))),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Text(_langkah[i],
                              style: ts(12, FontWeight.w600, _grey).copyWith(height: 1.35)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        bigButton(_loading ? 'Memproses...' : 'Saya sudah bayar', _bayar),
      ],
    );
  }
}

/// Kode QR contoh (acak tapi tetap untuk nominal yang sama).
class _QrPainter extends CustomPainter {
  final int seed;
  _QrPainter(this.seed);

  static const _n = 29;

  bool _finder(int r, int c) =>
      (r < 8 && c < 8) || (r < 8 && c >= _n - 8) || (r >= _n - 8 && c < 8);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _n;
    final hitam = Paint()..color = const Color(0xFF111827);
    final putih = Paint()..color = Colors.white;
    final acak = math.Random(seed);
    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        final isi = acak.nextBool();
        if (!_finder(r, c) && isi) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.4, cell + 0.4), hitam);
        }
      }
    }
    void pojok(int r, int c) {
      canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, 7 * cell, 7 * cell), hitam);
      canvas.drawRect(Rect.fromLTWH((c + 1) * cell, (r + 1) * cell, 5 * cell, 5 * cell), putih);
      canvas.drawRect(Rect.fromLTWH((c + 2) * cell, (r + 2) * cell, 3 * cell, 3 * cell), hitam);
    }

    pojok(0, 0);
    pojok(0, _n - 7);
    pojok(_n - 7, 0);
  }

  @override
  bool shouldRepaint(_QrPainter o) => o.seed != seed;
}
