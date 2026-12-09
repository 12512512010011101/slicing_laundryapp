import 'package:flutter/foundation.dart';
import 'pesan_data.dart';

String _bln3(DateTime d) => kBulan[d.month - 1].substring(0, 3);
String _hari3(DateTime d) => hariOf(d).substring(0, 3);

/// "09.30"
String jamWib(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

/// "Jum, 28 Agu - 09.00 WIB"
String waktuStatus(DateTime d) => '${_hari3(d)}, ${d.day} ${_bln3(d)} - ${jamWib(d)} WIB';

/// "26 Agu 2026"
String tglRingkas(DateTime d) => '${d.day} ${_bln3(d)} ${d.year}';

/// "Sen, 31 Agu 2026"
String tglEst(DateTime d) => '${_hari3(d)}, ${d.day} ${_bln3(d)} ${d.year}';

const kLangkah = [
  'Pesanan diterima',
  'Kurir menjemput',
  'Cucian diproses',
  'Siap diantar',
  'Selesai',
];

/// Label di pil status kartu atas.
const kStatusPil = ['Diterima', 'Dijemput', 'Diproses', 'Diantar', 'Selesai'];

/// Satu pesanan yang dilacak. [stage] 0..4 = langkah terakhir yang sudah tercapai.
class TrackOrder {
  final String no, service, speed, tanggal, estimasi;
  final int kg;
  int stage;
  final List<String?> stamps; // waktu tiap langkah (null = belum)
  final String shop, shopAlamat; // laundry yang mengerjakan

  TrackOrder({
    required this.no,
    required this.service,
    required this.kg,
    required this.speed,
    required this.tanggal,
    required this.estimasi,
    required this.stage,
    required this.stamps,
    this.shop = 'Bersih Laundry',
    this.shopAlamat = 'Jl. Kenanga No.5, Kediri',
  });

  /// Contoh seperti di desain: #142, sedang "Cucian diproses".
  factory TrackOrder.sample({String no = '#142'}) => TrackOrder(
        no: no,
        service: 'Cuci & setrika',
        kg: 5,
        speed: 'Regular',
        tanggal: '26 Agu 2026',
        estimasi: 'Sen, 31 Agu 2026',
        stage: 2,
        stamps: ['Jum, 28 Agu - 09.00 WIB', 'Jum, 28 Agu - 11.05 WIB', 'Jum, 28 Agu - 11.30 WIB', null, null],
      );

  /// Pesanan yang baru saja dibuat dari alur Pesan: mulai dari "diterima".
  factory TrackOrder.fromDraft(PesanDraft d) => TrackOrder(
        no: d.orderNo,
        service: d.layanan.name,
        kg: d.kg,
        speed: d.kec.name,
        tanggal: tglRingkas(d.tanggal),
        estimasi: tglEst(d.selesai),
        stage: 0,
        stamps: [waktuStatus(DateTime.now()), null, null, null, null],
        shop: d.laundry.name,
        shopAlamat: d.laundry.alamat,
      );

  bool get selesai => stage >= 4;

  /// Maju satu langkah, mencatat waktunya.
  void maju() {
    if (selesai) return;
    stage++;
    stamps[stage] = waktuStatus(DateTime.now());
  }
}


/// Daftar pesanan yang bisa dilacak: contoh (#142, #138) + pesanan baru dari alur Pesan.
/// Objek [TrackOrder] disimpan di sini supaya progresnya tidak kembali ke awal
/// setiap layar Lacak dibuka lagi. Hilang saat aplikasi dimulai ulang.
class LacakStore extends ChangeNotifier {
  LacakStore._();
  static final instance = LacakStore._();

  final List<TrackOrder> items = [
    TrackOrder.sample(no: '#142'),
    TrackOrder(
      no: '#138',
      service: 'Cuci kering',
      kg: 2,
      speed: 'Express',
      tanggal: '23 Agu 2026',
      estimasi: 'Rab, 26 Agu 2026',
      stage: 1,
      stamps: ['Min, 23 Agu - 08.10 WIB', 'Min, 23 Agu - 10.20 WIB', null, null, null],
    ),
  ];

  TrackOrder? cari(String no) {
    for (final o in items) {
      if (o.no == no) return o;
    }
    return null;
  }

  /// Pesanan baru masuk paling atas, mulai dari "diterima".
  void tambahDari(PesanDraft d) {
    if (cari(d.orderNo) != null) return; // jangan dobel
    items.insert(0, TrackOrder.fromDraft(d));
    notifyListeners();
  }
}
