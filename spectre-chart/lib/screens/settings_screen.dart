import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _keepScreenOn = true;
  final TextEditingController _walletController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user != null) {
      _walletController.text = user.walletAddress ?? '';
      _phoneController.text = user.phoneNumber ?? '';
    }
  }

  void _toggleKeepScreenOn(bool value) {
    setState(() => _keepScreenOn = value);
    if (value) { WakelockPlus.enable(); } else { WakelockPlus.disable(); }
  }

  Future<void> _submitIdentityVerification() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    if (_walletController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields'), backgroundColor: AppColors.rubyRed));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkGrey,
        title: const Text('Important Notice', style: TextStyle(color: AppColors.gold)),
        content: const Text('This wallet address is only for premium subscription payment. We do not access your real funds.', style: TextStyle(color: AppColors.greyText)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: AppColors.greyText))),
          ElevatedButton(
            onPressed: () async {
              user.walletAddress = _walletController.text;
              user.phoneNumber = _phoneController.text;
              user.isIdentityVerified = true;
              await authProvider.updateUser(user);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identity verified!'), backgroundColor: AppColors.emeraldGreen));
              setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context).currentLang;
    final t = (String key) => Translations.get(key, lang);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [AppShadows.glowPurple],
            ),
            child: Row(
              children: [
                Container(width: 60, height: 60, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.person, size: 30, color: Colors.white)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.username ?? 'Trader', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(user?.email ?? '', style: const TextStyle(color: AppColors.greyText, fontSize: 12)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (user?.isPremium ?? false) ? AppColors.gold.withOpacity(0.15) : AppColors.darkGrey,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: (user?.isPremium ?? false) ? AppColors.gold : AppColors.lightDark),
                        ),
                        child: Text((user?.isPremium ?? false) ? '⭐ Premium (${user!.premiumDaysRemaining} days left)' : 'Free Account',
                          style: TextStyle(color: (user?.isPremium ?? false) ? AppColors.gold : AppColors.greyText, fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Settings', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          _buildSettingTile(Icons.dark_mode, 'Dark Mode', trailing: const Text('Dark Mode', style: TextStyle(color: AppColors.silverWhite))),
          _buildSwitchTile(Icons.screen_lock_portrait, t('keep_screen_on'), _keepScreenOn, _toggleKeepScreenOn),
          _buildSettingTile(Icons.language, t('language'), onTap: () => Navigator.pushNamed(context, '/language'), trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.greyText)),
          _buildSettingTile(Icons.info_outline, t('contact_info'), onTap: () => _showContactInfo(), trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.greyText)),
          const SizedBox(height: 24),
          const Text('Identity Verification', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
            child: TextField(
              controller: _walletController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: t('wallet_address'), labelStyle: const TextStyle(color: AppColors.greyText),
                prefixIcon: const Icon(Icons.account_balance_wallet, color: AppColors.greyText), border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
            child: TextField(
              controller: _phoneController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: t('phone_number'), labelStyle: const TextStyle(color: AppColors.greyText),
                prefixIcon: const Icon(Icons.phone, color: AppColors.greyText), border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (user?.isIdentityVerified ?? false) ? AppColors.emeraldGreen.withOpacity(0.1) : AppColors.rubyRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: (user?.isIdentityVerified ?? false) ? AppColors.emeraldGreen : AppColors.rubyRed),
            ),
            child: Row(
              children: [
                Icon((user?.isIdentityVerified ?? false) ? Icons.check_circle : Icons.warning,
                  color: (user?.isIdentityVerified ?? false) ? AppColors.emeraldGreen : AppColors.rubyRed),
                const SizedBox(width: 8),
                Text((user?.isIdentityVerified ?? false) ? t('verified') : t('unverified'),
                  style: TextStyle(color: (user?.isIdentityVerified ?? false) ? AppColors.emeraldGreen : AppColors.rubyRed)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitIdentityVerification,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: Text(t('submit_id')),
            ),
          ),
          const SizedBox(height: 24),
          if (!(user?.isPremium ?? false))
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!(user?.isIdentityVerified ?? false)) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete identity verification first'), backgroundColor: AppColors.rubyRed));
                  } else {
                    Navigator.pushNamed(context, '/subscription');
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('Get Premium', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await authProvider.logout();
                if (mounted) Navigator.pushReplacementNamed(context, '/auth');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.rubyRed, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSettingTile(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return ListTile(leading: Icon(icon, color: AppColors.greyText), title: Text(title, style: const TextStyle(color: AppColors.silverWhite)), trailing: trailing, onTap: onTap, contentPadding: EdgeInsets.zero);
  }

  Widget _buildSwitchTile(IconData icon, String title, bool value, Function(bool) onChanged) {
    return ListTile(leading: Icon(icon, color: AppColors.greyText), title: Text(title, style: const TextStyle(color: AppColors.silverWhite)), trailing: Switch(value: value, onChanged: onChanged, activeColor: AppColors.electricBlue), contentPadding: EdgeInsets.zero);
  }

  void _showContactInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkGrey,
        title: const Text('Contact Information', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContactRow(Icons.email, 'support@spectre-chart.com'),
            const SizedBox(height: 12),
            _buildContactRow(Icons.web, 'www.spectre-chart.com'),
            const SizedBox(height: 12),
            _buildContactRow(Icons.telegram, '@spectre_chart'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: AppColors.electricBlue)))],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(children: [Icon(icon, color: AppColors.electricBlue, size: 20), const SizedBox(width: 12), Text(text, style: const TextStyle(color: AppColors.silverWhite))]);
  }
}