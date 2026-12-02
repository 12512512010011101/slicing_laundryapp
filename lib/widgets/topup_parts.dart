import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/wallet_data.dart';
import 'abs.dart';

/// 100000 -> "Rp 100.000"
String rp(int v) => 'Rp ${dots(v)}';

String dots(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

int parseRp(String t) => int.tryParse(t.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

/// Memformat ketikan menjadi "Rp 100.000".
class RupiahFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 9) digits = digits.substring(0, 9);
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final text = rp(int.parse(digits));
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Teks saldo yang ikut berubah saat saldo bertambah/berkurang.
class SaldoText extends StatelessWidget {
  final TextStyle style;
  const SaldoText({super.key, required this.style});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: WalletStore.instance,
        builder: (context, _) => Text(rp(WalletStore.instance.saldo), style: style),
      );
}

/// Kartu biru "Saldo LaundryPay" (316 x 100).
Widget saldoCard() => Positioned(
      left: 22,
      top: 91,
      width: 316,
      height: 100,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(17)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            at(19.7, 36.3, Text('Saldo LaundryPay', style: ts(14, FontWeight.w600, Colors.white, ls: 2))),
            Positioned(left: 23, top: 52, child: ico('wallet', 23, 25)),
            at(62.2, 71.3, SaldoText(style: ts(24, FontWeight.w700, Colors.white, ls: 2.5)), h: 32),
          ],
        ),
      ),
    );

/// Kotak "Masukkan nominal" + isian nominal.
Widget amountBox(double top, TextEditingController c, ValueChanged<int> onChanged) => Positioned(
      left: 62,
      top: top,
      width: 236,
      height: 73,
      child: DecoratedBox(
        decoration: cardBox(color: const Color(0xFFFEFEFE)),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 15,
              child: Center(
                child: Text('Masukkan nominal', style: ts(16, FontWeight.w600, const Color(0xFFAAAAAA))),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 44,
              height: 24,
              child: TextField(
                controller: c,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahFormatter()],
                cursorColor: AppColors.primary,
                cursorWidth: 3,
                style: ts(16, FontWeight.w700, AppColors.primary, ls: 1.5),
                onChanged: (v) => onChanged(parseRp(v)),
                decoration: InputDecoration(
                  hintText: 'Rp 0',
                  hintStyle: ts(16, FontWeight.w700, const Color(0xFFD5D5D5), ls: 1.5),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isCollapsed: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );

const _amounts = [10000, 20000, 50000, 100000, 200000, 500000];
const _chipLeft = [22.0, 132.5, 242.5];

/// Enam tombol nominal cepat (2 baris x 3).
List<Widget> amountChips(double top, int amount, ValueChanged<int> onPick) => [
      for (var i = 0; i < _amounts.length; i++)
        Positioned(
          left: _chipLeft[i % 3],
          top: top + (i ~/ 3) * 39.5,
          width: 95,
          height: 30,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            hoverColor: Colors.transparent,
            onTap: () => onPick(_amounts[i]),
            child: Ink(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: amount == _amounts[i] ? AppColors.primary : const Color(0xFFEAEDF5),
                ),
              ),
              child: Center(
                child: Text(
                  rp(_amounts[i]),
                  style: ts(12, FontWeight.w600,
                      amount == _amounts[i] ? AppColors.primary : const Color(0xFF5F6368)),
                ),
              ),
            ),
          ),
        ),
    ];
