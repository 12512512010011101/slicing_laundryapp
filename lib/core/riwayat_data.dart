import 'package:flutter/foundation.dart';
import 'lacak_data.dart';
import 'pesan_data.dart';

/// Satu baris di halaman Riwayat.
class Pesanan {
  final String id, judul, layanan, status; // layanan = kecepatan (Regular/Express/Kilat)
  final int kg, harga;
  final DateTime tanggal;
  const Pesanan(this.id, this.judul, this.kg, this.tanggal, this.layanan, this.harga, this.status);

  /// "26 Agu 2026"
  String get tglText => '${tanggal.day} ${kBulan[tanggal.month - 1].substring(0, 3)} ${tanggal.year}';

  /// "Agustus 2026" (judul kelompok)
  String get bulanText => '${kBulan[tanggal.month - 1]} ${tanggal.year}';
}

/// Daftar riwayat pesanan (data contoh + pesanan baru dari alur Pesan).
/// Hilang saat aplikasi dimulai ulang.
class RiwayatStore extends ChangeNotifier {
  RiwayatStore._();
  static final instance = RiwayatStore._();

  final List<Pesanan> items = [
    Pesanan('#142', 'Cuci & setrika', 5, DateTime(2026, 8, 26), 'Regular', 30000, 'Diproses'),
    Pesanan('#138', 'Cuci kering', 2, DateTime(2026, 8, 23), 'Express', 30000, 'Diproses'),
    Pesanan('#131', 'Setrika saja', 2, DateTime(2026, 8, 20), 'Regular', 8000, 'Selesai'),
    Pesanan('#124', 'Cuci & setrika', 2, DateTime(2026, 7, 20), 'Regular', 8000, 'Dibatalkan'),
  ];

  /// Pesanan baru masuk paling atas dengan status "Diproses".
  void tambahDari(PesanDraft d) {
    if (items.any((p) => p.id == d.orderNo)) return; // jangan dobel
    items.insert(
      0,
      Pesanan(d.orderNo, d.layanan.name, d.kg, DateTime.now(), d.kec.name, d.total, 'Diproses'),
    );
    LacakStore.instance.tambahDari(d); // bisa dilacak dari Beranda
    notifyListeners();
  }
}
