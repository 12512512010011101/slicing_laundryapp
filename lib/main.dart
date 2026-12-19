import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() => runApp(const MaslondreApp());

/// Lebar desain di Figma (dp). Semua layar disusun untuk lebar ini.
const double kLebarDesain = 360;

class MaslondreApp extends StatelessWidget {
  const MaslondreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maslondre',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const _TanpaStretch(),
      home: const SplashScreen(),
      builder: (context, child) => _SesuaikanLebar(child: child ?? const SizedBox()),
    );
  }
}

/// Matikan efek "tertarik/melar" (stretch overscroll Android 12+) di ujung scroll.
/// Layout aplikasi memakai koordinat tetap, jadi kalau melar teks dan kartu
/// ikut terlihat tertarik. Scroll berhenti rapi di ujung.
class _TanpaStretch extends MaterialScrollBehavior {
  const _TanpaStretch();

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}

/// Di HP (lebar < 600 dp) seluruh aplikasi disusun pada lebar 360 dp lalu
/// diskalakan agar pas selebar layar, apa pun pengaturan "Smallest width" /
/// ukuran tampilan di HP. Di layar lebar (Chrome desktop) tidak diubah.
class _SesuaikanLebar extends StatelessWidget {
  final Widget child;
  const _SesuaikanLebar({required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    // tidak perlu diskalakan: layar lebar, atau sudah 360 dp
    if (w >= 600 || (w - kLebarDesain).abs() < 1) {
      return MediaQuery(
        data: mq.copyWith(textScaler: TextScaler.noScaling),
        child: child,
      );
    }
    final skala = w / kLebarDesain;
    return MediaQuery(
      data: mq.copyWith(
        size: Size(kLebarDesain, mq.size.height / skala),
        padding: mq.padding / skala,
        viewPadding: mq.viewPadding / skala,
        viewInsets: mq.viewInsets / skala,
        systemGestureInsets: mq.systemGestureInsets / skala,
        // ukuran font sistem tidak ikut memperbesar teks (layout absolut)
        textScaler: TextScaler.noScaling,
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: kLebarDesain,
          height: mq.size.height / skala,
          child: child,
        ),
      ),
    );
  }
}