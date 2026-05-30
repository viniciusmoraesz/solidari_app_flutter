import 'package:flutter/material.dart';
import '../../theme/app_colors.dart' as colors;

// Espelho exato de LoginScreen.kt
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginClick() {
    Navigator.pushReplacementNamed(context, '/cashback');
  }

  void _onBiometricClick() {}

  void _onGoogleClick() {}

  void _onFacebookClick() {}

  void _onForgotPasswordClick() {}

  void _onRegisterClick() {}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Brush.verticalGradient(colorScheme.background → colorScheme.surface)
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isDark ? colors.darkBackground : colors.backgroundStart,
              isDark ? colors.darkSurface : colors.cardBackground,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título "Bem-vindo de volta!"
              Text(
                'Bem-vindo de volta!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface,
                  fontFamily: 'Nunito',
                ),
              ),
              const SizedBox(height: 24),

              // Card do formulário
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label e-mail
                    Text(
                      'Endereço de e-mail',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito',
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _RoundedTextField(
                      controller: _emailController,
                      hintText: 'nome@dominio.com',
                      hintItalic: true,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 16),

                    // Label senha + "Esqueceu a senha?"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Senha',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Nunito',
                            color: scheme.onSurface,
                          ),
                        ),
                        GestureDetector(
                          onTap: _onForgotPasswordClick,
                          child: Text(
                            'ESQUECEU A SENHA?',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Nunito',
                              color: scheme.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _RoundedTextField(
                      controller: _passwordController,
                      hintText: '••••••••',
                      obscureText: true,
                      keyboardType: TextInputType.visiblePassword,
                    ),

                    const SizedBox(height: 28),

                    // Botão de login com degradê horizontal
                    GestureDetector(
                      onTap: _onLoginClick,
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [scheme.primary, scheme.tertiary],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Entrar',
                              style: TextStyle(
                                color: scheme.onPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Nunito',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '→',
                              style: TextStyle(
                                color: scheme.onPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Nunito',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Entrar com biometria
                    GestureDetector(
                      onTap: _onBiometricClick,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/digital_icon.png',
                            width: 22,
                            height: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Entrar com biometria',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Nunito',
                              color: scheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Divisor "Ou continue com"
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: colors.dividerColor, thickness: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            ' Ou continue com ',
                            style: const TextStyle(
                              color: Color(0xFF888888),
                              fontFamily: 'Nunito',
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: colors.dividerColor, thickness: 1),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Botões sociais Google + Facebook
                    Row(
                      children: [
                        Expanded(
                          child: _SocialButton(
                            label: 'Google',
                            iconAsset: 'assets/images/google_icon.png',
                            onPressed: _onGoogleClick,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SocialButton(
                            label: 'Facebook',
                            iconAsset: 'assets/images/facebook_icon.webp',
                            onPressed: _onFacebookClick,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // "Não tem uma conta? Crie uma fácil e rápido!"
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      'Não tem uma conta? ',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    GestureDetector(
                      onTap: _onRegisterClick,
                      child: Text(
                        'Crie uma fácil e rápido!',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w600,
                          color: scheme.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Dois placeholders de imagem na base
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCDD5E8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCDD5E8),
                        borderRadius: BorderRadius.circular(16),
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

// TextField arredondado — equivalente ao TextField com RoundedCornerShape(50.dp) e sem underline
class _RoundedTextField extends StatelessWidget {
  const _RoundedTextField({
    required this.controller,
    required this.hintText,
    this.hintItalic = false,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
  });

  final TextEditingController controller;
  final String hintText;
  final bool hintItalic;
  final bool obscureText;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 52,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(fontFamily: 'Nunito'),
        decoration: InputDecoration(
          filled: true,
          fillColor: isDark ? const Color(0xFF2C2C2E) : Colors.white,
          hintText: hintText,
          hintStyle: TextStyle(
            color: colors.textHint,
            fontSize: 14,
            fontStyle: hintItalic ? FontStyle.italic : FontStyle.normal,
            fontFamily: 'Nunito',
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 0,
          ),
        ),
      ),
    );
  }
}

// OutlinedButton social (Google / Facebook)
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.iconAsset,
    required this.onPressed,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: scheme.surface,
          side: const BorderSide(color: colors.socialBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(iconAsset, width: 20, height: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: scheme.onSurface,
                fontFamily: 'Nunito',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
