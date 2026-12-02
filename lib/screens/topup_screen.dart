import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/topup_parts.dart';
import 'topup_bayar_screen.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _hint = Color(0xFFCFCFCF);
  static const _min = 10000;
  static const _max = 5000000;

  int _amount = 0;
  int _method = 0; // 0 Transfer Bank, 1 QRIS, 2 E-Wallet
  String? _error;
  final TextEditingController _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(int v) {
    setState(() {
      _amount = v;
      _error = null;
    });
    _c.value = TextEditingValue(
      text: rp(v),
      selection: TextSelection.collapsed(offset: rp(v).length),
    );
  }

  void _lanjut() {
    String? err;
    if (_amount < _min) {
      err = 'Minimal top up ${rp(_min)}';
    } else if (_amount > _max) {
      err = 'Maksimal top up ${rp(_max)}';
    }
    setState(() => _error = err);
    if (err != null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TopUpBayarScreen(amount: _amount, method: _method)),
    );
  }

  Widget _radio(bool on) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 39,
        height: 18,
        padding: const EdgeInsets.all(2),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: on ? AppColors.primary : const Color(0xFFEEF1FD),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      );

  Widget _methodCard(double top, int i, Widget icon, double il, double it, String title, String sub) {
    return Positioned(
      left: 22.5,
      top: top,
      width: 315,
      height: 55,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.transparent,
        onTap: () => setState(() => _method = i),
        child: Ink(
          decoration: cardBox(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: il, top: it, child: icon),
              at(61.6, 20.9, Text(title, style: ts(12, FontWeight.w600, Colors.black))),
              at(61.6, 34.5, Text(sub, style: ts(10, FontWeight.w600, _hint))),
              Positioned(left: 250.5, top: 20.5, child: _radio(_method == i)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Top Up',
      children: [
        saldoCard(),
        at(22, 217.7, Text('Jumlah Top Up', style: ts(14, FontWeight.w600, _grey))),
        amountBox(236.5, _c, (v) => setState(() {
              _amount = v;
              _error = null;
            })),
        if (_error != null)
          at(24, 322, Text(_error!, style: ts(11, FontWeight.w600, AppColors.danger))),
        at(22, 336, Text('Pilih', style: ts(14, FontWeight.w600, _grey))),
        ...amountChips(349, _amount, _pick),
        at(22, 446.6, Text('Metode Pembayaran', style: ts(14, FontWeight.w600, _grey))),
        _methodCard(459.5, 0, ico('bank', 21, 23), 21, 16.5, 'Transfer Bank', 'BCA, Mandiri, BRI, BNI'),
        _methodCard(523.5, 1, ico('qris', 19, 20), 22, 18, 'QRIS', 'Scan dari semua aplikasi'),
        _methodCard(587.5, 2, ico('wallet_g', 22.5, 24), 19, 15.5, 'E-Wallet', 'GoPay, OVO, DANA, ShopeePay'),
        bigButton(
          _amount > 0 ? 'Top Up ${rp(_amount)}' : 'Top Up',
          _lanjut,
          icon: 'plus_btn',
          iw: 21.5,
          ih: 21,
        ),
      ],
    );
  }
}
