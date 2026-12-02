import 'package:flutter/foundation.dart';
import 'pesan_data.dart';

/// Saldo LaundryPay (data dummy, kembali ke awal saat aplikasi dimulai ulang).
/// Top up menambah, transfer dan bayar pesanan mengurangi.
class WalletStore extends ChangeNotifier {
  WalletStore._();
  static final instance = WalletStore._();

  int saldo = kSaldo;

  void tambah(int v) {
    saldo += v;
    notifyListeners();
  }

  /// false kalau saldo tidak cukup (saldo tidak berubah).
  bool kurangi(int v) {
    if (v > saldo) return false;
    saldo -= v;
    notifyListeners();
    return true;
  }
}
