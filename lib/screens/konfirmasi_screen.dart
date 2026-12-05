import 'package:flutter/material.dart';
import '../core/alamat_data.dart';
import '../core/pesan_data.dart';
import '../core/riwayat_data.dart';
import '../core/theme/app_colors.dart';
import '../core/wallet_data.dart';
import '../widgets/abs.dart';
import '../widgets/pesan_parts.dart';
import '../widgets/topup_parts.dart';
import 'alamat_screen.dart';
import 'pembayaran_berhasil_screen.dart';

/// Pesan - langkah 3: ringkasan, laundry & alamat, metode pembayaran.
class KonfirmasiScreen extends StatefulWidget {
  final PesanDraft draft;
  const KonfirmasiScreen({super.key, required this.draft});

  @override
  State<KonfirmasiScreen> createState() => _KonfirmasiScreenState();
}

class _KonfirmasiScreenState extends State<KonfirmasiScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFAAAAAA);

  PesanDraft get d => widget.draft;

  /// Indeks alamat yang dipakai untuk pesanan ini (awalnya yang terpilih di AlamatStore).
  late int _alamat = AlamatStore.instance.terpilih;

  Future<void> _gantiAlamat() async {
    final i = await Navigator.push<int>(
        context, MaterialPageRoute(builder: (_) => const AlamatScreen()));
    if (i != null && mounted) setState(() => _alamat = i);
  }
  bool get _kurang => d.metode == 0 && d.total > WalletStore.instance.saldo;

  Widget _tile(Widget icon, {double left = 19.5, double top = 11.5, double w = 32, double h = 31}) => Positioned(
        left: left,
        top: top,
        width: w,
        height: h,
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFEEF1FD), borderRadius: BorderRadius.circular(8)),
          child: Center(child: icon),
        ),
      );

  Widget _infoCard(double top, Widget icon, String title, String sub, {bool spaced = false, VoidCallback? onTap}) => Positioned(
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
              if (onTap != null) at(285, 27.5, ico('chevron', 9, 16), h: 16),
              at(
                75,
                21.3,
                SizedBox(
                  width: 225,
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(14, FontWeight.w700, Colors.black, ls: spaced ? 1.5 : null)),
                ),
              ),
              at(
                75,
                40,
                SizedBox(
                  width: 225,
                  child: Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(10, FontWeight.w600, _hint)),
                ),
              ),
            ],
          ),
          ),
        ),
      );

  Widget _payCard(double top, int i, Widget icon, String title, String? sub) {
    final on = d.metode == i;
    final warn = i == 0 && _kurang;
    return Positioned(
      left: 22.5,
      top: top,
      width: 315,
      height: 55,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: () => setState(() => d.metode = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: warn ? const Color(0xFFE83D40) : (on ? AppColors.primary : const Color(0xFFAAAAAA)),
              width: on ? 1.5 : 1,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _tile(icon, left: 13.5, top: 12.5, w: 32.4, h: 30.8),
              sub == null
                  ? at(64, 27.5, Text(title, style: ts(12, FontWeight.w600, Colors.black)))
                  : at(64, 19, Text(title, style: ts(12, FontWeight.w600, Colors.black))),
              if (sub != null)
                at(64, 36, Text(sub, style: ts(10, FontWeight.w600, warn ? const Color(0xFFE83D40) : _grey))),
              Positioned(left: 272, top: 17.5, child: AppRadio(on)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lbl = ts(12, FontWeight.w600, _grey);
    final val = ts(12, FontWeight.w600, AppColors.primary);
    final store = AlamatStore.instance;
    final alamat = store.items[_alamat.clamp(0, store.items.length - 1).toInt()];
    final ik = const [('house', 22.0, 22.0), ('kos', 20.0, 19.5), ('office', 20.0, 19.0)][alamat.jenis];
    return SubPage(
      title: 'Konfirmasi',
      children: [
        ...stepHeader(2),
        at(23, 174.3, Text('Ringkasan pesanan', style: ts(14, FontWeight.w600, _grey))),
        Positioned(left: 22.5, top: 188.5, width: 315, height: 180, child: DecoratedBox(decoration: cardBox())),
        at(41.8, 223, Text('Layanan', style: lbl)),
        atR(37, 223, Text(d.layanan.name, style: val)),
        at(41.8, 250, Text('Berat', style: lbl)),
        atR(37, 250, Text('${d.kg} kg', style: val)),
        at(41.8, 277, Text('Kecepatan', style: lbl)),
        atR(37, 277, Text(d.kec.name, style: val)),
        at(41.8, 304, Text('Jadwal jemput', style: lbl)),
        atR(37, 304, Text(d.jadwalRingkas, style: val)),
        Positioned(left: 42, top: 323, width: 282, height: 1, child: const ColoredBox(color: Color(0xFFEAEDF5))),
        at(42.4, 342, Text('Total', style: ts(14, FontWeight.w700, Colors.black))),
        atR(37, 342, Text(rp(d.total), style: ts(14, FontWeight.w700, AppColors.primary))),
        at(23, 396.6, Text('Laundry & alamat', style: ts(14, FontWeight.w600, _grey))),
        _infoCard(409.5, ico('washer', 18.7, 21.6), d.laundry.name, d.laundry.alamat),
        _infoCard(474.5, ico(ik.$1, ik.$2, ik.$3), alamat.nama, alamat.jalan, onTap: _gantiAlamat),
        at(23, 557.6, Text('Metode pembayaran', style: ts(14, FontWeight.w600, _grey))),
        _payCard(570.5, 0, ico('wallet_g', 22.5, 24), 'LaundryPay', 'Saldo: ${rp(WalletStore.instance.saldo)}'),
        _payCard(635.5, 1, ico('cash_g', 22.6, 18), 'Bayar di tempat', null),
        if (_kurang)
          at(26, 706, Text('Saldo tidak cukup. Top up dulu atau pilih bayar di tempat.',
              style: ts(10, FontWeight.w600, const Color(0xFFE83D40)))),
        bigButton('Konfirmasi pesanan', () {
          if (_kurang) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Saldo LaundryPay tidak cukup')));
            return;
          }
          if (d.metode == 0) WalletStore.instance.kurangi(d.total);
          RiwayatStore.instance.tambahDari(d); // muncul di tab Riwayat
          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 350),
              pageBuilder: (_, __, ___) => PembayaranBerhasilScreen(draft: d),
              transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
            ),
            (route) => route.isFirst,
          );
        }),
      ],
    );
  }
}
