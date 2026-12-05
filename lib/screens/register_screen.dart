import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_icons.dart';
import '../core/theme/app_colors.dart';
import '../core/profil_data.dart';
import '../core/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/google_sheet.dart';
import '../widgets/primary_button.dart';
import 'otp_screen.dart';
import 'account_created_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _konfirmasi = TextEditingController();
  String? _emailErr, _phoneErr, _passErr, _konfErr;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  void _daftar() {
    setState(() {
      _emailErr = Validators.email(_email.text);
      _phoneErr = Validators.phone(_phone.text);
      _passErr = Validators.password(_pass.text);
      _konfErr = Validators.konfirmasi(_konfirmasi.text, _pass.text);
    });
    if (_emailErr != null || _phoneErr != null || _passErr != null || _konfErr != null) return;
    ProfilStore.instance.daftar(email: _email.text, phone: _phone.text);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          target: _phone.text.trim(),
          nextBuilder: (_) => const AccountCreatedScreen(),
        ),
      ),
    );
  }

  Future<void> _google() async {
    final akun = await pilihAkunGoogle(context);
    if (akun == null || !mounted) return;
    ProfilStore.instance.masukGoogle(akun.nama, akun.email);
    // akun Google sudah terverifikasi, jadi OTP dilewati
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountCreatedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: Column(
                  children: [
                    const AuthHeader(
                      title: 'Buat akun baru',
                      subtitle: 'Daftar gratis dan mulai pesan laundry',
                    ),
                    AppTextField(
                      label: 'Email',
                      hint: 'Masukkan email',
                      controller: _email,
                      errorText: _emailErr,
                      onChanged: (_) {
                        if (_emailErr != null) setState(() => _emailErr = null);
                      },
                      keyboardType: TextInputType.emailAddress,
                      prefix: svgIcon('sms', color: AppColors.primary),
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      label: 'Nomor HP',
                      hint: 'Masukkan nomor HP',
                      controller: _phone,
                      errorText: _phoneErr,
                      onChanged: (_) {
                        if (_phoneErr != null) setState(() => _phoneErr = null);
                      },
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]'))],
                      prefix: svgIcon('call', color: AppColors.placeholder),
                    ),
                    const SizedBox(height: 10),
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
                      onSubmitted: (_) => _daftar(),
                      prefix: svgIcon('lock', color: AppColors.placeholder),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(label: 'Daftar sekarang', onPressed: _daftar),
                    const SizedBox(height: 2),
                    const OrDivider(),
                    const SizedBox(height: 6),
                    PrimaryButton(
                      label: 'Daftar dengan google',
                      outlined: true,
                      icon: svgIcon('google', size: 18),
                      onPressed: _google,
                    ),
                    const Spacer(),
                    AuthFooter(
                      question: 'Sudah punya akun?',
                      action: 'Masuk',
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 37),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
