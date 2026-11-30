import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/topup_parts.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  static const _grey = Color(0xFF5F6368);
  static const _contacts = [('ER', 'Eri'), ('UN', 'Udin'), ('TN', 'Tono'), ('ZI', 'Ziji')];

  int _amount = 100000;
  int _contact = -1;
  late final TextEditingController _c = TextEditingController(text: rp(_amount));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(int v) {
    setState(() => _amount = v);
    _c.value = TextEditingValue(
      text: rp(v),
      selection: TextSelection.collapsed(offset: rp(v).length),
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
          hint: '+62 853-0110-0011',
          highlighted: true,
        ),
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
              onTap: () => setState(() => _contact = i),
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
        amountBox(435.5, _c, (v) => setState(() => _amount = v)),
        at(22, 535, Text('Pilih', style: ts(14, FontWeight.w600, _grey))),
        ...amountChips(548.5, _amount, _pick),
        bigButton(
          _amount > 0 ? 'Transfer ${rp(_amount)}' : 'Transfer',
          () {
            // TODO: proses transfer
            Navigator.maybePop(context);
          },
          icon: 'transfer_btn',
          iw: 22,
          ih: 24,
        ),
      ],
    );
  }
}
