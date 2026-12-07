import 'package:flutter/material.dart';
import 'register_screen.dart';
import '../core/app_icons.dart';
import '../core/theme/app_colors.dart';
import '../core/profil_data.dart';
import '../core/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/google_sheet.dart';
import '../widgets/primary_button.dart';
import 'forgot_password_screen.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _emailErr, _passErr;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _masuk() {
    setState(() {
      _emailErr = Validators.email(_email.text);
      _passErr = Validators.wajib(_pass.text, 'Password');
    });
    if (_emailErr != null || _passErr != null) return;
    ProfilStore.instance.masuk(_email.text);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  Future<void> _google() async {
    final akun = await pilihAkunGoogle(context);
    if (akun == null || !mounted) return;
    ProfilStore.instance.masukGoogle(akun.nama, akun.email);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: Column(
                    children: [
                      const AuthHeader(
                        title: 'Selamat datang!',
                        subtitle: 'Masukkan akunmu untuk melanjutkan',
                        subtitleWidth: 316,
                      ),
                      const SizedBox(height: 24),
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
                        label: 'Password',
                        hint: 'Masukkan password',
                        obscure: true,
                        controller: _pass,
                        errorText: _passErr,
                        onChanged: (_) {
                          if (_passErr != null) setState(() => _passErr = null);
                        },
                        onSubmitted: (_) => _masuk(),
                        prefix: svgIcon('lock', color: AppColors.placeholder),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          ),
                          child: const Text(
                            'Lupa password?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(label: 'Masuk', onPressed: _masuk),
                      const SizedBox(height: 2),
                      const OrDivider(),
                      const SizedBox(height: 6),
                      PrimaryButton(
                        label: 'Masuk dengan google',
                        outlined: true,
                        icon: svgIcon('google', size: 18),
                        onPressed: _google,
                      ),
                      const Spacer(),
                      AuthFooter(
                        question: 'Belum punya akun?',
                        action: 'Daftar dulu',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 37),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
