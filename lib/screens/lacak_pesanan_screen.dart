import 'dart:async';
import 'package:flutter/material.dart';
import '../core/chat_data.dart';
import '../core/lacak_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/track_anim.dart';
import '../widgets/track_parts.dart';
import 'chat_room_screen.dart';

/// Lacak pesanan. Progres maju otomatis tiap beberapa detik (simulasi):
/// diterima -> dijemput -> diproses (ikon mesin cuci) -> diantar (ikon truk) -> selesai.
/// Ganti timer-nya dengan data dari server saat backend siap.
class LacakPesananScreen extends StatefulWidget {
  final TrackOrder? order;
  final bool autoAdvance;
  const LacakPesananScreen({super.key, this.order, this.autoAdvance = true});

  @override
  State<LacakPesananScreen> createState() => _LacakPesananScreenState();
}

class _LacakPesananScreenState extends State<LacakPesananScreen> with SingleTickerProviderStateMixin {
  late final TrackOrder o = widget.order ?? TrackOrder.sample();
  Timer? _timer;
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  static const _grey = Color(0xFF5F6368);
  static const _pend = Color(0xAAAAAAAA); // abu pudar (aaaaaa 67%)

  @override
  void initState() {
    super.initState();
    if (widget.autoAdvance) {
      _timer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted) return;
        if (o.selesai) {
          _timer?.cancel();
          return;
        }
        setState(o.maju);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  double _top(int i) => 277.6 + 57.0 * i; // atas teks judul langkah ke-i

  /// Garis penghubung langkah i -> i+1 (terisi biru sampai langkah aktif).
  Widget _connector(int i) {
    final filled = i <= o.stage;
    return Positioned(
      left: 31,
      top: _top(i) + 18.4,
      width: 2,
      height: 40,
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xAAAAAAAA))),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              height: filled ? 40 : 0,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Penanda langkah: centang biru, mesin cuci, truk, atau bulat abu-abu.
  Widget _node(int i) {
    final tt = _top(i);
    final reached = i <= o.stage;
    final current = i == o.stage;
    Widget child;
    double left = 22, top = tt - 0.6;
    if (reached && current && i == 2) {
      left = 19;
      top = tt - 4.6;
      child = const WasherSpin();
    } else if (reached && current && i == 3) {
      left = 12;
      top = tt - 4.6;
      child = const TruckDrive();
    } else if (reached) {
      child = ico('trk_done', 20, 19);
    } else {
      child = ico('trk_pend', 20, 19);
    }
    return Positioned(
      left: left,
      top: top,
      child: ScaleTransition(
        // denyut halus pada langkah yang sedang berjalan (kecuali sudah selesai)
        // (mesin cuci & truk sudah punya animasi sendiri)
        scale: (current && !o.selesai && i != 2 && i != 3)
            ? Tween(begin: 0.96, end: 1.06).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut))
            : const AlwaysStoppedAnimation(1.0),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
          child: KeyedSubtree(key: ValueKey('$i-${reached ? (current ? 'c' : 'd') : 'p'}'), child: child),
        ),
      ),
    );
  }

  Widget _stepText(int i) {
    final tt = _top(i);
    final reached = i <= o.stage;
    final sub = reached
        ? (o.stamps[i] ?? '')
        : (i == 3 ? 'Menunggu proses selesai' : 'Est. ${o.estimasi}');
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 63.6,
          top: tt + 5.2 - 9,
          height: 18,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 400),
            style: ts(12, FontWeight.w600, reached ? Colors.black : _pend),
            child: Text(kLangkah[i]),
          ),
        ),
        Positioned(
          left: 63.4,
          top: tt + 23.3 - 9,
          height: 18,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              sub,
              key: ValueKey(sub),
              style: ts(12, FontWeight.w600, reached ? const Color(0x73000000) : _pend),
            ),
          ),
        ),
      ],
    );
  }

  void _bukaChat() {
    final t = ChatStore.instance.threadFor(o.no, o.service, shop: o.shop);
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoomScreen(thread: t)));
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Lacak pesanan',
      children: [
        // kartu ringkasan
        box(22, 94, 316, 123, radius: 12, border: kGaris),
        at(42, 124.6, Text(o.no, style: ts(12, FontWeight.w700, Colors.black))),
        at(42, 152.3, Text(o.service, style: ts(12, FontWeight.w600, Colors.black))),
        box(
          240.5,
          134.5,
          75,
          22,
          radius: 11,
          border: const Color(0xFFE7E1E1),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: Text(
                kStatusPil[o.stage],
                key: ValueKey(o.stage),
                style: ts(12, FontWeight.w600, AppColors.primary),
              ),
            ),
          ),
        ),
        const Positioned(left: 22, top: 177, width: 316, height: 1, child: ColoredBox(color: kGaris)),
        Positioned(left: 41, top: 183, child: ico('tr_bag', 12, 12)),
        at(58.7, 192.4, Text('${o.kg}kg', style: ts(12, FontWeight.w600, _grey))),
        Positioned(left: 113.5, top: 183, child: ico('tr_cal', 11.5, 12)),
        at(129.8, 193, Text(o.tanggal, style: ts(12, FontWeight.w600, _grey))),
        Positioned(left: 242.5, top: 183, child: ico('tr_clock', 12, 12)),
        at(260.3, 192.4, Text(o.speed, style: ts(12, FontWeight.w600, _grey))),

        // pelacakan status
        at(23, 254.8, Text('Pelacakan status', style: ts(14, FontWeight.w600, _grey))),
        for (var i = 0; i < 4; i++) _connector(i),
        for (var i = 0; i < 5; i++) _node(i),
        for (var i = 0; i < 5; i++) _stepText(i),

        // chat ke laundry
        at(22.5, 562.6, Text('Chat ke laundry', style: ts(14, FontWeight.w600, _grey))),
        tapCard(
          left: 22.5,
          top: 575.5,
          w: 315,
          h: 52,
          radius: 7,
          onTap: _bukaChat,
          children: [
            iconTile(17.5, 11.5, 32, 31, const Color(0xFFEEF1FD), ico('washer', 17.1, 20)),
            line(61, 21.4, o.shop, ts(12, FontWeight.w600, Colors.black), width: 170),
            line(59, 34, o.shopAlamat, ts(10, FontWeight.w600, const Color(0xFFAAAAAA)), h: 14, width: 170),
            line(244.9, 27, 'Chat', ts(12, FontWeight.w600, Colors.black)),
            Positioned(left: 283.5, top: 20.1, child: ico('chev_s', 7.2, 12.3)),
          ],
        ),
      ],
    );
  }
}
