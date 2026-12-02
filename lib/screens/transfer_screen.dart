import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/validators.dart';
import '../core/wallet_data.dart';
import '../widgets/abs.dart';
import '../widgets/topup_parts.dart';
import 'account_created_screen.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _min = 10000;
  // (inisial, nama, nomor) - kontak contoh
  static const _contacts = [
    ('ER', 'Eri', '0812 3456 7801'),
    ('UN', 'Udin', '0813 2345 6702'),
    ('TN', 'Tono', '0857 1234 5603'),
    ('ZI', 'Ziji', '0821 9876 5404'),
  ];

  int _amount = 0;
  int _contact = -1;
  String? _phoneErr, _amountErr;
  final _phone = TextEditingController();
  final _c = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _c.dispose();
    super.dispose();
  }

  void _pick(int v) {
    setState(() {
      _amount = v;
      _amountErr = null;
    });
    _c.value = TextEditingValue(
      text: rp(v),
      selection: TextSelection.collapsed(offset: rp(v).length),
    );
  }

  void _pilihKontak(int i) {
    setState(() {
      _contact = i;
      _phoneErr = null;
    });
    _phone.text = _contacts[i].$3;
  }

  Future<void> _transfer() async {
    final pe = Validators.phone(_phone.text);
    String? ae;
    if (_amount < _min) {
      ae = 'Minimal transfer ${rp(_min)}';
    } else if (_amount > WalletStore.instance.saldo) {
      ae = 'Saldo tidak cukup';
    }
    setState(() {
      _phoneErr = pe;
      _amountErr = ae;
    });
    if (pe != null || ae != null) return;

    final tujuan = _phone.text.trim();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        title: Text('Kirim ${rp(_amount)}?', style: ts(16, FontWeight.w700, Colors.black)),
        content: Text('Ke nomor $tujuan', style: ts(12, FontWeight.w400, _grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text('Batal', style: ts(14, FontWeight.w600, _grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text('Transfer', style: ts(14, FontWeight.w600, AppColors.primary)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final jumlah = _amount;
    WalletStore.instance.kurangi(jumlah);
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => AccountCreatedScreen(
          title: 'Transfer berhasil!',
          message: '${rp(jumlah)} terkirim ke\n$tujuan.',
          buttonLabel: 'Kembali',
          onDone: (ctx) => Navigator.popUntil(ctx, (r) => r.isFirst),
        ),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Transfer',
      children: [
        saldoCard(),
        at(22, 241.4, Text('Nomor HP penerima', style: ts(14, FontWeight.w600, _grey))),
        PillField(
          top: 253.5,
          icon: ico('phone_f', 18, 18),
          iconLeft: 16,
          textLeft: 48,
          hint: 'Masukkan nomor HP penerima',
          highlighted: true,
          controller: _phone,
          keyboardType: TextInputType.phone,
          onChanged: (_) {
            if (_contact != -1 || _phoneErr != null) {
              setState(() {
                _contact = -1;
                _phoneErr = null;
              });
            }
          },
        ),
        if (_phoneErr != null)
          at(24, 308, Text(_phoneErr!, style: ts(11, FontWeight.w600, AppColors.danger))),
        at(22, 321.5, Text('Kontak terakhir', style: ts(14, FontWeight.w600, _grey))),
        for (var i = 0; i < _contacts.length; i++) ...[
          Positioned(
            left: 27.0 + i * 62,
            top: 336,
            width: 42,
            height: 42,
            child: InkWell(
              customBorder: const CircleBorder(),
              hoverColor: Colors.transparent,
              onTap: () => _pilihKontak(i),
              child: Ink(
                decoration: BoxDecoration(
                  color: _contact == i ? AppColors.primary : const Color(0xFFEEF1FD),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _contacts[i].$1,
                    style: ts(16, FontWeight.w700, _contact == i ? Colors.white : AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 27.0 + i * 62 - 10,
            width: 62,
            top: 380,
            child: Center(child: Text(_contacts[i].$2, style: ts(12, FontWeight.w600, Colors.black))),
          ),
        ],
        at(22, 420.6, Text('Jumlah transfer', style: ts(14, FontWeight.w600, _grey))),
        amountBox(435.5, _c, (v) => setState(() {
              _amount = v;
              _amountErr = null;
            })),
        if (_amountErr != null)
          at(24, 521, Text(_amountErr!, style: ts(11, FontWeight.w600, AppColors.danger))),
        at(22, 535, Text('Pilih', style: ts(14, FontWeight.w600, _grey))),
        ...amountChips(548.5, _amount, _pick),
        bigButton(
          _amount > 0 ? 'Transfer ${rp(_amount)}' : 'Transfer',
          _transfer,
          icon: 'transfer_btn',
          iw: 22,
          ih: 24,
        ),
      ],
    );
  }
}
