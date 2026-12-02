import 'package:flutter/material.dart';
import '../core/chat_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/track_parts.dart';
import 'chat_room_screen.dart';

/// Daftar chat dengan penjual. Chat yang belum dibaca punya garis biru di kiri
/// dan pratinjau berwarna biru. Percakapan terbaru naik ke paling atas.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  static const _abu = Color(0xFFAAAAAA);

  Widget _kartu(BuildContext context, ChatThread t, int i) {
    final top = 141.0 + 91 * i;
    final unread = t.unread;
    final left = unread ? 27.0 : 22.0; // kartu putih bergeser 5 px bila ada garis warna
    double r(double abs) => abs - left; // koordinat halaman -> koordinat dalam kartu
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 22,
          top: top,
          width: 310.6,
          height: 81,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: unread ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
        tapCard(
          left: left,
          top: top,
          w: unread ? 311 : 316,
          h: 81,
          border: null,
          onTap: () {
            ChatStore.instance.markRead(t);
            Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoomScreen(thread: t)));
          },
          children: [
            iconTile(r(39), 13, 38, 35, Colors.white, ico('washer', 18, 20), shadow: true),
            Positioned(
              left: r(70),
              top: 10,
              width: 8,
              height: 8,
              child: const DecoratedBox(
                decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              ),
            ),
            line(r(85.8), 22.9, t.shop, ts(12, FontWeight.w600, Colors.black)),
            line(
              r(85.7),
              39.2,
              t.preview,
              ts(10, FontWeight.w600, unread ? AppColors.primary : _abu),
              h: 14,
              width: 150,
            ),
            Positioned(
              right: 20.6, // tepi kanan teks di x=317,4
              top: 32,
              height: 14,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  t.time,
                  style: ts(10, FontWeight.w700, _abu, ls: t.time.contains('.') ? 0.75 : null),
                ),
              ),
            ),
            Positioned(
              left: r(85),
              top: 52,
              width: 115,
              height: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xFFEEEEFF), borderRadius: BorderRadius.circular(7)),
                child: Center(
                  child: Text(t.chip, style: ts(10, FontWeight.w600, AppColors.primary), maxLines: 1),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ChatStore.instance;
    return SubPage(
      title: 'Chat penjual',
      children: [
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < store.threads.length; i++) _kartu(context, store.threads[i], i),
              if (store.threads.isEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 260,
                  child: Center(child: Text('Belum ada chat', style: ts(14, FontWeight.w600, _abu))),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
