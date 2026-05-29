import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoginMode = true;
  bool _captchaChecked = false;
  bool _captchaVerifying = false;
  
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!_captchaChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Translations.get('captcha_verify', _getLang())), backgroundColor: AppColors.rubyRed),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final lang = _getLang();
    bool success = false;

    if (_isLoginMode) {
      success = await authProvider.login(_usernameController.text.trim(), _passwordController.text);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(lang == 'fa' ? 'نام کاربری یا رمز اشتباه است' : 'Invalid username or password'), backgroundColor: AppColors.rubyRed),
        );
      }
    } else {
      success = await authProvider.register(
        _emailController.text.trim(),
        _usernameController.text.trim(),
        _passwordController.text,
        _repeatPasswordController.text,
      );
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(lang == 'fa' ? 'خطا در ثبت نام' : 'Registration failed'), backgroundColor: AppColors.rubyRed),
        );
      }
    }

    if (success && mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  String _getLang() {
    return Provider.of<LanguageProvider>(context, listen: false).currentLang;
  }

  void _handleCaptcha() {
    if (_captchaChecked) return;
    setState(() => _captchaVerifying = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _captchaVerifying = false;
          _captchaChecked = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Translations.get('captcha_success', _getLang())), backgroundColor: AppColors.emeraldGreen),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = _getLang();
    final t = (String key) => Translations.get(key, lang);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.carbonBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 70, height: 70,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2), boxShadow: [AppShadows.glowPurple]),
                        child: const Icon(Icons.lock_outline, size: 35, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(_isLoginMode ? t('login') : t('register'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    if (!_isLoginMode) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
                        child: TextField(
                          controller: _emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: t('email'), labelStyle: const TextStyle(color: AppColors.greyText),
                            prefixIcon: const Icon(Icons.email, color: AppColors.greyText), border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
                      child: TextField(
                        controller: _usernameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: t('username'), labelStyle: const TextStyle(color: AppColors.greyText),
                          prefixIcon: const Icon(Icons.person, color: AppColors.greyText), border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
                      child: TextField(
                        controller: _passwordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: t('password'), labelStyle: const TextStyle(color: AppColors.greyText),
                          prefixIcon: const Icon(Icons.lock, color: AppColors.greyText), border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (!_isLoginMode) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
                        child: TextField(
                          controller: _repeatPasswordController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: t('repeat_password'), labelStyle: const TextStyle(color: AppColors.greyText),
                            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.greyText), border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _handleCaptcha,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: _captchaChecked ? AppColors.greenGradient : AppColors.darkCardGradient,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _captchaChecked ? AppColors.emeraldGreen : AppColors.darkGrey),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_captchaVerifying)
                              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            else
                              Icon(_captchaChecked ? Icons.check_circle : Icons.verified, color: _captchaChecked ? Colors.white : AppColors.greyText),
                            const SizedBox(width: 10),
                            Text(_captchaVerifying ? (lang == 'fa' ? 'در حال تایید...' : 'Verifying...') : t('captcha_verify'),
                              style: TextStyle(color: _captchaChecked ? Colors.white : AppColors.greyText)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: authProvider.isLoading ? null : _handleAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricBlue, padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: authProvider.isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_isLoginMode ? t('login') : t('register'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_isLoginMode ? t('no_account') : t('have_account'), style: const TextStyle(color: AppColors.greyText)),
                        TextButton(
                          onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
                          child: Text(_isLoginMode ? t('register') : t('login'), style: const TextStyle(color: AppColors.electricBlue, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}