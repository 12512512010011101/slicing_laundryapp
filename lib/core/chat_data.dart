import 'package:flutter/foundation.dart';
import 'lacak_data.dart';

class ChatMsg {
  final String text;
  final bool mine;
  final String time;
  final double? width; // lebar gelembung tetap (khusus data contoh); null = menyesuaikan teks
  bool read;
  ChatMsg(this.text, {required this.mine, required this.time, this.read = false, this.width});
}

class ChatThread {
  final String shop, orderNo, service;
  final String paket; // "Paket M" (opsional, tampil di strip pesanan)
  final String dateLabel; // judul tanggal di ruang chat
  final List<ChatMsg> msgs;
  String time;
  bool unread;
  String? previewOverride;

  ChatThread({
    required this.shop,
    required this.orderNo,
    required this.service,
    this.paket = '',
    this.dateLabel = 'Jum, 28 Agu 2026',
    required this.msgs,
    required this.time,
    this.unread = false,
    this.previewOverride,
  });

  /// "#145 Cuci & setrika"
  String get chip => '$orderNo $service';

  /// "#145 Cuci & setrika Paket M"
  String get strip => paket.isEmpty ? chip : '$chip $paket';

  String get preview =>
      previewOverride ?? (msgs.isEmpty ? '' : msgs.last.text.replaceAll('\n', ' '));
}

/// Penyimpanan chat di memori (hilang saat aplikasi ditutup). Ganti dengan API nanti.
class ChatStore extends ChangeNotifier {
  ChatStore._();
  static final ChatStore instance = ChatStore._();

  final List<ChatThread> threads = [
    ChatThread(
      shop: 'Bersih Laundry',
      orderNo: '#145',
      service: 'Cuci & setrika',
      paket: 'Paket M',
      time: '11.00',
      unread: true,
      previewOverride: 'Pesanan #145 sudah selesai dicuci!',
      msgs: [
        ChatMsg('Halo! Pesanan #145\nsudah kami terima ya \u{1F44D}', mine: false, time: '11.05', width: 180),
        ChatMsg('Oke kak, ditunggu yah', mine: true, time: '11.05', read: true, width: 180),
        ChatMsg('Estimasi selesai jam\n14.00 WIB dan langsung\ndiantar \u{1F60A}', mine: false, time: '11.05', width: 161),
        ChatMsg('Pesanan #145 sudah\nselesai dicuci! Sedang\ndalam perjalanan ke rumah\nkamu \u{1F31F}', mine: false, time: '11.05', width: 180),
        ChatMsg('Oke makasih! Kira-kira\nselesai jam berapa?', mine: true, time: '11.05', read: true, width: 180),
      ],
    ),
    ChatThread(
      shop: 'Kilat Laundry',
      orderNo: '#138',
      service: 'Cuci & setrika',
      time: 'Kemarin',
      msgs: [
        ChatMsg('Pesananmu sudah diantar ya kak', mine: false, time: '14.20'),
        ChatMsg('Terima kasih sudah mengunjungi Kilat Laundry!', mine: false, time: '14.21'),
      ],
    ),
    ChatThread(
      shop: 'Bersih Laundry',
      orderNo: '#131',
      service: 'Cuci kering',
      time: '28 Agu',
      msgs: [
        ChatMsg('Pesanan #131 sudah selesai dicuci! Terima kasih ya', mine: false, time: '16.40'),
      ],
    ),
  ];

  /// Cari chat untuk satu pesanan; kalau belum ada, buat baru dengan sapaan.
  ChatThread threadFor(String orderNo, String service, {String shop = 'Bersih Laundry'}) {
    for (final t in threads) {
      if (t.orderNo == orderNo) return t;
    }
    final now = jamWib(DateTime.now());
    final t = ChatThread(
      shop: shop,
      orderNo: orderNo,
      service: service,
      time: now,
      dateLabel: tglEst(DateTime.now()),
      msgs: [ChatMsg('Halo! Pesanan $orderNo sudah kami terima ya \u{1F44D}', mine: false, time: now)],
    );
    threads.insert(0, t);
    notifyListeners();
    return t;
  }

  void markRead(ChatThread t) {
    if (!t.unread) return;
    t.unread = false;
    notifyListeners();
  }

  /// Kirim pesan dari pengguna; thread naik ke paling atas.
  ChatMsg send(ChatThread t, String text) {
    final now = jamWib(DateTime.now());
    final m = ChatMsg(text, mine: true, time: now);
    t.msgs.add(m);
    t.time = now;
    t.previewOverride = null;
    threads
      ..remove(t)
      ..insert(0, t);
    notifyListeners();
    return m;
  }

  /// Pesan masuk dari laundry; semua pesan pengguna jadi "dibaca".
  void receive(ChatThread t, String text) {
    final now = jamWib(DateTime.now());
    for (final m in t.msgs) {
      m.read = true;
    }
    t.msgs.add(ChatMsg(text, mine: false, time: now));
    t.time = now;
    t.previewOverride = null;
    notifyListeners();
  }

  /// Balasan otomatis sederhana (simulasi). Ganti dengan backend sungguhan nanti.
  static String balasan(String pesan, ChatThread t) {
    final s = pesan.toLowerCase();
    if (RegExp(r'jam|kapan|berapa|estimasi|selesai').hasMatch(s)) {
      return 'Estimasi selesai jam 14.00 WIB ya kak, nanti langsung kami antar \u{1F60A}';
    }
    if (RegExp(r'terima kasih|makasih|thanks|thx').hasMatch(s)) {
      return 'Sama-sama kak, senang bisa membantu \u{1F64F}';
    }
    if (RegExp(r'alamat|lokasi|jemput|antar').hasMatch(s)) {
      return 'Baik kak, kurir kami akan menyesuaikan alamat yang tertera di pesanan ${t.orderNo}.';
    }
    if (RegExp(r'halo|hai|hi|pagi|siang|sore|malam').hasMatch(s)) {
      return 'Halo kak! Ada yang bisa kami bantu untuk pesanan ${t.orderNo}?';
    }
    return 'Baik kak, kami cek dulu ya \u{1F64F}';
  }
}
