import 'package:flutter/material.dart';

const kGaris = Color(0xFFEAEDF5);

/// Kotak dengan koordinat halaman (kiri, atas, lebar, tinggi).
Widget box(double left, double top, double w, double h,
        {Color fill = Colors.white,
        Color? border = kGaris,
        double radius = 12,
        List<BoxShadow>? shadow,
        Widget? child}) =>
    Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: border == null ? null : Border.all(color: border),
          boxShadow: shadow,
        ),
        child: child,
      ),
    );

/// Kartu putih yang bisa diketuk, diletakkan di koordinat halaman.
/// [children] memakai Positioned relatif terhadap pojok kiri-atas kartu.
Widget tapCard({
  required double left,
  required double top,
  required double w,
  required double h,
  double radius = 7,
  Color fill = Colors.white,
  Color? border = kGaris,
  VoidCallback? onTap,
  List<BoxShadow>? shadow,
  List<Widget> children = const [],
}) =>
    Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: border == null ? null : Border.all(color: border),
            boxShadow: shadow,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            hoverColor: Colors.transparent,
            onTap: onTap,
            child: Stack(clipBehavior: Clip.none, children: children),
          ),
        ),
      ),
    );

/// Kotak kecil berisi ikon (ikon layanan di kartu).
Widget iconTile(double left, double top, double w, double h, Color color, Widget icon,
        {bool shadow = false, double radius = 7}) =>
    Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow
              ? const [BoxShadow(color: Color(0x1A000000), blurRadius: 5, offset: Offset(0, 2))]
              : null,
        ),
        child: Center(child: icon),
      ),
    );

/// Teks satu baris dengan titik tengah vertikal [cy], rata kiri di [left].
Widget line(double left, double cy, String text, TextStyle style,
        {double h = 16, int maxLines = 1, double? width}) =>
    Positioned(
      left: left,
      top: cy - h / 2,
      width: width,
      height: h,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: style, maxLines: maxLines, overflow: TextOverflow.ellipsis),
      ),
    );