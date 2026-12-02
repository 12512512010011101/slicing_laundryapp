import 'package:flutter/foundation.dart';

/// Jenis alamat: urutannya sama dengan chip di form (0 Rumah, 1 Kos, 2 Kantor).
const kJenisAlamat = ['Rumah', 'Kos', 'Kantor'];

class Alamat {
  final int jenis;
  final String jalan, detail, catatan;
  const Alamat({required this.jenis, required this.jalan, this.detail = '', this.catatan = ''});

  String get nama => kJenisAlamat[jenis];
}

/// Daftar alamat tersimpan (data dummy, hilang saat aplikasi dimulai ulang).
class AlamatStore extends ChangeNotifier {
  AlamatStore._();
  static final instance = AlamatStore._();

  final List<Alamat> items = [
    const Alamat(jenis: 0, jalan: 'Jl. Merdeka No.12, Kediri'),
    const Alamat(
      jenis: 2,
      jalan: 'Jl. Sudirman No.45, Kediri',
      detail: 'Lantai 2, Ruang 201',
      catatan: 'Masuk dari pintu samping kanan',
    ),
    const Alamat(jenis: 1, jalan: 'Jl. Kenanga No.8, Kediri'),
  ];

  int terpilih = 0;

  void pilih(int i) {
    terpilih = i;
    notifyListeners();
  }

  /// Alamat baru masuk paling bawah dan langsung terpilih.
  void tambah(Alamat a) {
    items.add(a);
    terpilih = items.length - 1;
    notifyListeners();
  }

  void ubah(int i, Alamat a) {
    items[i] = a;
    notifyListeners();
  }

  /// Alamat terakhir tidak boleh dihapus.
  void hapus(int i) {
    if (items.length <= 1) return;
    items.removeAt(i);
    if (terpilih > i || terpilih >= items.length) terpilih--;
    notifyListeners();
  }
}
