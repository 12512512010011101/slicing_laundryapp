import 'package:flutter/material.dart';

/// Ke mana notifikasi mengarah saat diketuk.
enum NotifTarget { lacak, tagihan, pesan, none }

class NotifItem {
  final String icon; // aset di assets/icons
  final double iw, ih; // ukuran ikon
  final Color accent; // warna garis kiri & titik (saat belum dibaca)
  final Color tile; // warna kotak ikon
  final String title, body, time;
  final String? amount; // "+ Rp 100.000"
  final Color? amountColor;
  final NotifTarget target;
  final String? orderNo;
  bool unread;

  NotifItem({
    required this.icon,
    required this.iw,
    required this.ih,
    required this.accent,
    this.tile = Colors.white,
    required this.title,
    required this.body,
    required this.time,
    this.amount,
    this.amountColor,
    this.target = NotifTarget.none,
    this.orderNo,
    this.unread = false,
  });
}

class NotifGroup {
  final String label;
  final double labelCy; // titik tengah vertikal judul grup
  final double firstTop; // atas kartu pertama
  final List<NotifItem> items;
  NotifGroup(this.label, this.labelCy, this.firstTop, this.items);
}

const _biru = Color(0xFF3D6FE8);
const _oranye = Color(0xFFE87C3D);
const _hijau = Color(0xFF45B18F);
const _merah = Color(0xFFE83D40);

List<NotifGroup> buatNotifikasi() => [
      NotifGroup('Hari ini', 116.5, 131, [
        NotifItem(
          icon: 'n_shirt', iw: 29, ih: 24, accent: _biru,
          title: 'Cucian kamu sedang diproses',
          body: 'Pesanan #145 (Cuci & setrika 5kg) sedang diproses oleh Bersih Laundry.',
          time: '09.30 - Baru saja',
          target: NotifTarget.lacak, orderNo: '#145', unread: true,
        ),
        NotifItem(
          icon: 'n_truck', iw: 27, ih: 32, accent: _oranye,
          title: 'Kurir dalam perjalanan',
          body: 'Kurir akan menjemput cucianmu dalam 15–20 menit. Pastikan pakaian sudah siap!',
          time: '09.10 · 20 menit lalu',
          target: NotifTarget.lacak, orderNo: '#145', unread: true,
        ),
        NotifItem(
          icon: 'n_wallet', iw: 24, ih: 22, accent: const Color(0xFF0F9E66),
          title: 'Top up saldo berhasil',
          body: 'Saldo kamu berhasil ditambahkan.',
          amount: '+ Rp 100.000', amountColor: _hijau,
          time: '08.45 · 45 menit lalu',
          target: NotifTarget.tagihan, unread: true,
        ),
      ]),
      NotifGroup('Kemarin', 419.5, 434, [
        NotifItem(
          icon: 'n_check', iw: 24, ih: 24, accent: _biru, tile: const Color(0xFFEEF1FD),
          title: 'Pesanan selesai & diantar',
          body: 'Pesanan #138 (Setrika 2kg) sudah diantar ke rumahmu. Terima kasih!',
          time: 'Kemarin · 14.20',
          target: NotifTarget.lacak, orderNo: '#138',
        ),
        NotifItem(
          icon: 'n_x', iw: 19, ih: 19, accent: _merah, tile: const Color(0xFFFFD6D6),
          title: 'Pesanan #124 dibatalkan',
          body: 'Pesanan Cuci & setrika 2kg dibatalkan. Dana akan dikembalikan dalam 1x24 jam.',
          amount: '- Rp 8.000', amountColor: _merah,
          time: 'Kemarin · 10.05',
          target: NotifTarget.tagihan,
        ),
      ]),
      NotifGroup('Minggu lalu', 639.4, 658, [
        NotifItem(
          icon: 'n_pct', iw: 16, ih: 16, accent: _oranye, tile: const Color(0xFFFFF3E8),
          title: 'Promo diskon 50%',
          body: 'Diskon 50% untuk Cuci & Setrika. Berlaku s/d 31 Agustus 2026. Pesan sekarang!',
          time: '7 Agu · 08.00',
          target: NotifTarget.pesan,
        ),
      ]),
    ];
