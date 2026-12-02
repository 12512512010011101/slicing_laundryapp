import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'account_created_screen.dart';
import 'login_screen.dart';
import '../core/app_icons.dart';
import '../core/theme/app_colors.dart';
import '../core/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/primary_button.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _pass = TextEditingController();
  final _konfirmasi = TextEditingController();
  String? _passErr, _konfErr;

  @override
  void dispose() {
    _pass.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  void _simpan() {
    setState(() {
      _passErr = Validators.password(_pass.text);
      _konfErr = Validators.konfirmasi(_konfirmasi.text, _pass.text);
    });
    if (_passErr != null || _konfErr != null) return;
    // Setelah reset, pengguna harus masuk lagi (bukan langsung ke beranda).
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => AccountCreatedScreen(
          title: 'Password berhasil diubah!',
          message: 'Silakan masuk dengan\npassword barumu.',
          buttonLabel: 'Masuk',
          onDone: (ctx) => Navigator.pushAndRemoveUntil(
            ctx,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          ),
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
          child: Column(
            children: [
              const AuthBackButton(),
              const SizedBox(height: 89),
              SvgPicture.asset('assets/icons/lock_check_big.svg',
                  width: 49, height: 56),
              const SizedBox(height: 15),
              const Text(
                'Atur password baru',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black),
              ),
              const SizedBox(height: 9),
              const Text(
                'Pastikan anda mengingatnya\nkembali,',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: Color(0x73000000)),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                hint: 'Masukkan password',
                obscure: true,
                controller: _pass,
                errorText: _passErr,
                onChanged: (_) {
                  if (_passErr != null) setState(() => _passErr = null);
                },
                prefix: svgIcon('lock', color: AppColors.placeholder),
              ),
              const SizedBox(height: 10),
              AppTextField(
                label: 'Konfirmasi password',
                hint: 'Konfirmasi password',
                obscure: true,
                controller: _konfirmasi,
                errorText: _konfErr,
                onChanged: (_) {
                  if (_konfErr != null) setState(() => _konfErr = null);
                },
                onSubmitted: (_) => _simpan(),
                prefix: svgIcon('lock_tick', color: AppColors.placeholder),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Reset password', onPressed: _simpan),
            ],
          ),
        ),
      ),
    );
  }
}
