import 'package:flutter/foundation.dart';
import 'pesan_data.dart' show kBulan;

/// Data profil akun yang sedang masuk. Diisi dari Daftar / Masuk / Google,
/// bisa diubah di Edit profil. Hilang saat aplikasi dimulai ulang (data contoh).
class ProfilStore extends ChangeNotifier {
  ProfilStore._();
  static final instance = ProfilStore._();

  String nama = '';
  String email = '';
  String phone = '';
  DateTime? tglLahir;

  String get namaTampil => nama.isEmpty ? 'Pengguna' : nama;
  String get phoneTampil => phone.isEmpty ? 'Nomor HP belum diisi' : phone;

  /// "3 Desember 1999", atau '' kalau belum diisi.
  String get tglLahirText =>
      tglLahir == null ? '' : '${tglLahir!.day} ${kBulan[tglLahir!.month - 1]} ${tglLahir!.year}';

  /// "budi.santo@gmail.com" -> "Budi Santo"
  static String namaDariEmail(String email) {
    final lokal = email.split('@').first;
    final bagian = lokal
        .split(RegExp(r'[._\-\d]+'))
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1).toLowerCase());
    final hasil = bagian.join(' ');
    return hasil.isEmpty ? 'Pengguna' : hasil;
  }

  /// Dari layar Daftar.
  void daftar({required String email, required String phone}) {
    this.email = email.trim();
    this.phone = phone.trim();
    nama = namaDariEmail(this.email);
    tglLahir = null;
    notifyListeners();
  }

  /// Dari layar Masuk. Email yang sama dengan akun yang baru didaftarkan
  /// mempertahankan data profilnya; email lain dianggap akun lain.
  void masuk(String email) {
    final e = email.trim();
    if (e.toLowerCase() == this.email.toLowerCase()) return;
    this.email = e;
    nama = namaDariEmail(e);
    phone = '';
    tglLahir = null;
    notifyListeners();
  }

  /// Dari tombol Google (nama dan email dari akun yang dipilih).
  void masukGoogle(String nama, String email) {
    this.email = email.trim();
    this.nama = nama.trim();
    phone = '';
    tglLahir = null;
    notifyListeners();
  }

  /// Dari Edit profil.
  void simpan({required String nama, required String phone, required String email, DateTime? tglLahir}) {
    this.nama = nama.trim();
    this.phone = phone.trim();
    this.email = email.trim();
    this.tglLahir = tglLahir;
    notifyListeners();
  }
}
