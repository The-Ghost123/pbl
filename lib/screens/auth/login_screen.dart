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

/// Matches Figma frame `Login` (node 43:17).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final identifier = _identifierController.text.trim();
    if (identifier.isNotEmpty) {
      final nameFromEmail = identifier.contains('@')
          ? identifier.split('@').first.replaceAll('.', ' ')
          : identifier;
      AppStateScope.of(context).updateUserSession(
        name: nameFromEmail,
        email: identifier.contains('@') ? identifier : 'nama@email.com',
      );
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (_) => false,
    );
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
              const SizedBox(height: 22),
              OishiCard(
                padding: const EdgeInsets.all(22),
                borderRadius: 24,
                borderColor: AppColors.borderAuth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OishiAuthTextField(
                      label: 'Email atau Nomor HP',
                      hintText: 'budi.santoso@email.com',
                      prefixIcon: Icons.mail_outline_rounded,
                      controller: _identifierController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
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
                                'Tautan reset kata sandi telah dikirim.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Lupa kata sandi?',
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.forestGreenAlt,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OishiPrimaryButton(
                      label: 'Masuk ke Akun',
                      trailingArrow: true,
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: AppColors.borderAuth),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'atau',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondaryAuth,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: AppColors.borderAuth),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OishiOutlinedButton(
                      label: 'Lanjutkan dengan Google',
                      leading: const Icon(
                        Icons.account_circle_outlined,
                        size: 20,
                        color: AppColors.accentOrange,
                      ),
                      onPressed: _handleLogin,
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
