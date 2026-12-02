import 'dart:async';
import 'package:flutter/material.dart';
import '../core/chat_data.dart';
import '../core/lacak_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/abs.dart';
import '../widgets/track_parts.dart';
import 'lacak_pesanan_screen.dart';

/// Ruang chat dengan laundry. Pesan yang dikirim muncul langsung, laundry
/// "mengetik" sebentar lalu membalas otomatis (simulasi, lihat [ChatStore.balasan]).
class ChatRoomScreen extends StatefulWidget {
  final ChatThread thread;
  const ChatRoomScreen({super.key, required this.thread});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _store = ChatStore.instance;
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  bool _typing = false;
  bool _emoji = false;
  late final int _awal = widget.thread.msgs.length; // pesan yang sudah ada saat dibuka

  static const _abu = Color(0xFFAAAAAA);
  static const _emojis = ['\u{1F60A}', '\u{1F44D}', '\u{1F64F}', '\u{1F31F}', '\u{1F60D}', '\u{1F44C}', '\u{1F602}', '\u{2764}\u{FE0F}'];

  ChatThread get t => widget.thread;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _store.markRead(t);
      _keBawah(animate: false);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _keBawah({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final to = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(to, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(to);
      }
    });
  }

  void _kirim() {
    final teks = _ctrl.text.trim();
    if (teks.isEmpty) return;
    _ctrl.clear();
    _store.send(t, teks);
    setState(() => _typing = true);
    _keBawah();
    // laundry "mengetik", lalu membalas
    Timer(const Duration(milliseconds: 1600), () {
      _store.receive(t, ChatStore.balasan(teks, t));
      if (!mounted) return;
      setState(() => _typing = false);
      _keBawah();
    });
  }

  void _sisipEmoji(String e) {
    final v = _ctrl.value;
    final sel = v.selection;
    final at = sel.isValid ? sel.start : v.text.length;
    final end = sel.isValid ? sel.end : v.text.length;
    final baru = v.text.replaceRange(at, end, e);
    _ctrl.value = TextEditingValue(
      text: baru,
      selection: TextSelection.collapsed(offset: at + e.length),
    );
  }

  void _bukaLacak() {
    final no = t.orderNo;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LacakPesananScreen(order: TrackOrder.sample(no: no))),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _header() {
    return SizedBox(
      height: 116,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 14,
            top: 41,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.maybePop(context),
              child: Padding(padding: const EdgeInsets.all(12), child: ico('arrow_left', 16, 12)),
            ),
          ),
          iconTile(55, 44, 32, 31, const Color(0xFFEEF1FD), ico('washer', 17.1, 20)),
          at(99, 55.3, Text(t.shop, style: ts(14, FontWeight.w600, Colors.black)), h: 20),
          const Positioned(
            left: 98,
            top: 64,
            width: 6,
            height: 6,
            child: DecoratedBox(decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          ),
          Positioned(
            left: 109.3,
            top: 60,
            height: 16,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Align(
                key: ValueKey(_typing),
                alignment: Alignment.centerLeft,
                child: Text(
                  _typing ? 'Mengetik...' : 'Online',
                  style: ts(10, FontWeight.w700, AppColors.primary, ls: 0.8),
                ),
              ),
            ),
          ),
          Positioned(
            left: 321,
            top: 45,
            width: 25,
            height: 25,
            child: Material(
              color: const Color(0xFFEEEEFF),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                hoverColor: Colors.transparent,
                onTap: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text('Memanggil ${t.shop}...'))),
                child: Center(child: ico('c_call', 20, 20)),
              ),
            ),
          ),
          // strip pesanan (ketuk = lacak pesanan)
          Positioned(
            left: 0,
            top: 85,
            width: 360,
            height: 31,
            child: Material(
              color: const Color(0xFFEEEEFF),
              shape: const Border.symmetric(horizontal: BorderSide(color: kGaris)),
              child: InkWell(
                hoverColor: Colors.transparent,
                onTap: _bukaLacak,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(left: 43, top: 6, child: ico('c_shirt', 23, 20)),
                    line(79.2, 17, t.strip, ts(10, FontWeight.w700, AppColors.primary, ls: 1.0), h: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- pesan
  Widget _daftar() {
    final msgs = t.msgs;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.only(top: 23, bottom: 16),
      children: [
        Center(child: Text(t.dateLabel, style: ts(12, FontWeight.w600, _abu))),
        const SizedBox(height: 17),
        for (var i = 0; i < msgs.length; i++)
          _PopIn(
            key: ObjectKey(msgs[i]),
            delay: i < _awal ? Duration(milliseconds: 70 * i) : Duration.zero,
            child: _Bubble(msgs[i]),
          ),
        if (_typing) const _PopIn(child: _TypingBubble()),
      ],
    );
  }

  // ---------------------------------------------------------------- input
  Widget _inputBar() {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kGaris)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 12.5,
            top: 16.5,
            width: 293,
            height: 37,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6.5),
                border: Border.all(color: kGaris),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 21.5, right: 40),
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  onSubmitted: (_) {
                    _kirim();
                    _focus.requestFocus();
                  },
                  onTap: () => setState(() => _emoji = false),
                  style: ts(14, FontWeight.w600, Colors.black),
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    hintText: 'Ketik pesan....',
                    hintStyle: ts(14, FontWeight.w600, const Color(0xFF5F6368)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 272,
            top: 23.5,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _emoji = !_emoji);
                if (_emoji) {
                  _focus.unfocus();
                } else {
                  _focus.requestFocus();
                }
              },
              child: ico('c_smile', 24, 24),
            ),
          ),
          Positioned(
            left: 310,
            top: 16.5,
            width: 38,
            height: 38,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _ctrl,
              builder: (context, v, _) {
                final aktif = v.text.trim().isNotEmpty;
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: aktif ? 1 : 0.55,
                  child: Material(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(7),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(7),
                      hoverColor: Colors.transparent,
                      onTap: aktif ? _kirim : null,
                      child: Center(child: ico('c_send', 20, 19)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _panelEmoji() => Container(
        height: 48,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kGaris)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final e in _emojis)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _sisipEmoji(e),
                child: Padding(padding: const EdgeInsets.all(6), child: Text(e, style: const TextStyle(fontSize: 22))),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) => Column(
                children: [
                  _header(),
                  Expanded(child: _daftar()),
                  if (_emoji) _panelEmoji(),
                  _inputBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Muncul dengan geser-naik + pudar.
class _PopIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const _PopIn({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (context, child) => Opacity(
          opacity: _a.value,
          child: Transform.translate(offset: Offset(0, (1 - _a.value) * 14), child: child),
        ),
        child: widget.child,
      );
}

/// Satu gelembung pesan + jam (dan centang dibaca untuk pesan sendiri).
class _Bubble extends StatelessWidget {
  final ChatMsg m;
  const _Bubble(this.m);

  @override
  Widget build(BuildContext context) {
    const abu = Color(0xFFAAAAAA);
    final mine = m.mine;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: Radius.circular(mine ? 12 : 0),
      bottomRight: Radius.circular(mine ? 0 : 12),
    );
    final teks = Text(
      m.text,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        height: 1.25,
        fontWeight: mine ? FontWeight.w400 : FontWeight.w600,
        color: mine ? Colors.white : Colors.black,
      ),
    );
    final panjang = m.text.contains('\n') || m.text.length > 24;
    final bubble = Container(
      width: m.width,
      constraints: const BoxConstraints(maxWidth: 180),
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: panjang ? 12 : 9),
      decoration: BoxDecoration(
        color: mine ? AppColors.primary : const Color(0xFFEEF1FD),
        borderRadius: radius,
      ),
      child: teks,
    );
    final waktu = Text(m.time, style: ts(10, FontWeight.w700, abu, ls: 0.8));
    return Padding(
      padding: EdgeInsets.only(left: mine ? 0 : 25, right: mine ? 20 : 0),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            bubble,
            if (mine) ...[
              const SizedBox(height: 6),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: m.read ? 1 : 0.35,
                child: ico('c_dbl', 19, 10),
              ),
              const SizedBox(height: 8),
              waktu,
              const SizedBox(height: 15),
            ] else ...[
              const SizedBox(height: 9),
              waktu,
              const SizedBox(height: 7),
            ],
          ],
        ),
      ),
    );
  }
}

/// Gelembung "sedang mengetik" dengan tiga titik berdenyut.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 25, bottom: 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 64,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFEEF1FD),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(
                          alpha: 0.35 + 0.65 * (0.5 + 0.5 * _wave((_c.value + i * 0.22) % 1.0)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

  double _wave(double t) => (t < 0.5 ? t * 2 : (1 - t) * 2) * 2 - 1;
}
