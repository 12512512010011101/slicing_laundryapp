/// Aturan validasi form. Mengembalikan pesan error, atau null kalau isinya benar.
class Validators {
  static String? wajib(String v, String nama) =>
      v.trim().isEmpty ? '$nama belum diisi' : null;

  static String? email(String v) {
    final t = v.trim();
    if (t.isEmpty) return 'Email belum diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? phone(String v) {
    final t = v.trim();
    if (t.isEmpty) return 'Nomor HP belum diisi';
    if (!RegExp(r'^[+0-9\s-]+$').hasMatch(t)) return 'Nomor HP hanya boleh angka';
    final digit = t.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (digit < 9 || digit > 14) return 'Nomor HP harus 9-14 digit';
    return null;
  }

  static String? password(String v) {
    if (v.isEmpty) return 'Password belum diisi';
    if (v.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? konfirmasi(String v, String asli) {
    if (v.isEmpty) return 'Konfirmasi password belum diisi';
    if (v != asli) return 'Password tidak sama';
    return null;
  }
}
