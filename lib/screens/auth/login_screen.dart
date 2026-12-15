import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_button.dart';
import '../../widgets/oishi_card.dart';
import '../../widgets/oishi_text_field.dart';
import '../main_shell.dart';
import 'register_screen.dart';

/// Matches Figma frame `Login` (node 43:17) using phone & password only.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi nomor HP dan kata sandi.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AppStateScope.of(context).login(
        phone: phone,
        password: password,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundAuth,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              const OishiAppBar(title: 'Masuk'),
              const SizedBox(height: 16),
              Container(
                width: 80,
                height: 80,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceAuthWarm,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/oishi_bowl.png',
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 10),
              const Text('OISHI', style: AppTextStyles.brandDisplay),
              const SizedBox(height: 4),
              Text(
                'Pesan Makanan Favoritmu',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forestGreenAlt,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Masakan lezat, hangat, dan dekat denganmu.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted.copyWith(
                  color: AppColors.textSecondaryAuth,
                ),
              ),
              const SizedBox(height: 20),
              OishiCard(
                padding: const EdgeInsets.all(22),
                borderRadius: 24,
                borderColor: AppColors.borderAuth,
                child: Column(
                  children: [
                    OishiAuthTextField(
                      label: 'Nomor HP',
                      hintText: '0812-3456-7890',
                      prefixIcon: Icons.phone_outlined,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    OishiAuthTextField(
                      label: 'Kata Sandi',
                      hintText: 'Masukkan kata sandi',
                      prefixIcon: Icons.lock_outline_rounded,
                      controller: _passwordController,
                      isPassword: true,
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Silakan hubungi bantuan OISHI untuk reset kata sandi.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Lupa Kata Sandi?',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.forestGreenAlt,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    OishiPrimaryButton(
                      label: _isLoading ? 'Memproses...' : 'Masuk ke Akun',
                      trailingArrow: !_isLoading,
                      onPressed: _isLoading ? null : _handleLogin,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Belum punya akun? ',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondaryAuth,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Daftar',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestGreenAlt,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
