import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/app_icons.dart';
import '../core/theme/app_colors.dart';

/// Client ID tipe **Web application** dari Google Cloud Console
/// (APIs & Services > Credentials). Format: xxxx.apps.googleusercontent.com
/// Selama masih kosong, aplikasi memakai lembar akun contoh di bawah (dummy).
const String kGoogleWebClientId =
    '240661344533-s50svlmulrcdcg6s2jma4am0lfa05mrs.apps.googleusercontent.com';

bool _googleSiap = false;

/// Login Google sungguhan di Android: Android sendiri yang menampilkan pemilih
/// akun Google. Mengembalikan nama dan email, atau null kalau dibatalkan/gagal.
/// Di Chrome (web) atau kalau [kGoogleWebClientId] kosong -> lembar contoh.
Future<({String nama, String email})?> pilihAkunGoogle(BuildContext context) async {
  if (kIsWeb || kGoogleWebClientId.isEmpty) return _lembarContoh(context);
  try {
    if (!_googleSiap) {
      await GoogleSignIn.instance.initialize(serverClientId: kGoogleWebClientId);
      _googleSiap = true;
    }
    final akun = await GoogleSignIn.instance.authenticate();
    final nama = (akun.displayName ?? '').trim();
    return (nama: nama.isEmpty ? akun.email : nama, email: akun.email);
  } on GoogleSignInException catch (e) {
    if (e.code.name != 'canceled' && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login Google gagal (${e.code.name})')),
      );
    }
    return null;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login Google gagal, coba lagi')),
      );
    }
    return null;
  }
}

/// Akun Google contoh (dummy). Nanti diganti google_sign_in kalau backend sudah ada.
const _akunContoh = [
  ('Firman Nur Ihsan', 'firman@gmail.com'),
  ('Ning Laundry', 'ninglaundry@gmail.com'),
];

/// Lembar "Pilih akun" ala Google. Mengembalikan nama dan email akun yang dipilih,
/// atau null kalau dibatalkan.
Future<({String nama, String email})?> _lembarContoh(BuildContext context) {
  return showModalBottomSheet<({String nama, String email})>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5D5D5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              svgIcon('google', size: 22),
              const SizedBox(width: 10),
              const Text('Pilih akun Google',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 4),
            const Text('untuk melanjutkan ke Maslondre',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF5F6368))),
            const SizedBox(height: 10),
            for (final a in _akunContoh)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEEF1FD),
                  child: Text(a.$1[0],
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
                title: Text(a.$1,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(a.$2,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF5F6368))),
                onTap: () => Navigator.pop(ctx, (nama: a.$1, email: a.$2)),
              ),
            const Divider(height: 1),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}