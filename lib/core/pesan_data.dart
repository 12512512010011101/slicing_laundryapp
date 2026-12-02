/// Data & logika alur pesan (pilih layanan -> jadwal -> konfirmasi -> berhasil).
class Layanan {
  final String name, icon;
  final int price; // per kg
  const Layanan(this.name, this.icon, this.price);
}

/// Premium = paket lengkap: cuci + kering + setrika + pewangi (+ kemasan rapi).
const kLayanan = [
  Layanan('Cuci & setrika', 'svc_shirt', 6000),
  Layanan('Setrika saja', 'svc_iron', 4000),
  Layanan('Premium', 'svc_crown', 10000),
  Layanan('Cuci kering', 'svc_cloud', 5000),
];

class Kecepatan {
  final String name, sub;
  final double mult;
  final int days; // lama pengerjaan (hari)
  const Kecepatan(this.name, this.sub, this.mult, this.days);
}

const kKecepatan = [
  Kecepatan('Regular', '2-3 hari', 1.0, 2),
  Kecepatan('Express', 'Hari ini +50%', 1.5, 0),
  Kecepatan('Kilat', '4 jam +100%', 2.0, 0),
];

class Laundry {
  final String name, alamat, jarak;
  final double rating;
  const Laundry(this.name, this.alamat, this.jarak, this.rating);
}

const kLaundry = [
  Laundry('Bersih Laundry', 'Jl. Kenanga No.5, Kediri', '0.4 km', 4.8),
  Laundry('Kilau Laundry', 'Jl. Dhoho No.21, Kediri', '1.1 km', 4.7),
  Laundry('Segar Wangi Laundry', 'Jl. Veteran No.9, Kediri', '1.8 km', 4.6),
  Laundry('Cepat Bersih Express', 'Jl. Brawijaya No.33, Kediri', '2.5 km', 4.5),
  Laundry('Ning Laundry Pusat', 'Jl. Hasanuddin No.7, Kediri', '3.2 km', 4.9),
];

/// Saldo awal LaundryPay (saldo yang berjalan ada di WalletStore).
const kSaldo = 85000;

const kHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const kBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String hariOf(DateTime d) => kHari[d.weekday - 1];
String tglPanjang(DateTime d) => '${hariOf(d)} ${d.day} ${kBulan[d.month - 1]} ${d.year}';
String tglPendek(DateTime d) =>
    '${hariOf(d).substring(0, 3)}, ${d.day} ${kBulan[d.month - 1].substring(0, 3)}';

/// "Kamis 3 Des 2026"
String tglPendekLengkap(DateTime d) =>
    '${hariOf(d)} ${d.day} ${kBulan[d.month - 1].substring(0, 3)} ${d.year}';

/// Isi pesanan yang dibawa dari layar ke layar.
class PesanDraft {
  Layanan layanan = kLayanan[0];
  int kg = 1;
  Kecepatan kec = kKecepatan[0];
  late DateTime tanggal = DateTime.now().add(const Duration(days: 1));
  String jam = '11:00';
  int metode = 0; // 0 LaundryPay, 1 Bayar di tempat
  Laundry laundry = kLaundry[0];
  final String orderNo = '#${100 + DateTime.now().millisecondsSinceEpoch % 900}';

  int get total => (layanan.price * kg * kec.mult).round();
  DateTime get selesai => tanggal.add(Duration(days: kec.days));
  String get jadwalRingkas => '${tglPendek(tanggal)} · ${jam.replaceAll(':', '.')}';
}