import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _selectedPlan = '1m';
  String _walletAddress = '';
  String _authCode = '';
  String _authCodeStatus = 'none';
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _plans = [
    {'id': '1m', 'duration': '1 Month', 'days': 30, 'price': 3.99},
    {'id': '3m', 'duration': '3 Months', 'days': 90, 'price': 8.99},
    {'id': '6m', 'duration': '6 Months', 'days': 180, 'price': 19.99},
    {'id': '1y', 'duration': '1 Year', 'days': 365, 'price': 43.99},
  ];

  void _verifyAuthCode(String code) {
    setState(() {
      if (code.length == 6) {
        if (code == '123456' || code.startsWith('9')) {
          _authCodeStatus = 'success';
        } else {
          _authCodeStatus = 'failed';
        }
      } else {
        _authCodeStatus = 'none';
      }
    });
  }

  Future<void> _processPayment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    if (_walletAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter wallet address'), backgroundColor: AppColors.rubyRed));
      return;
    }
    if (_authCodeStatus != 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid authentication code'), backgroundColor: AppColors.rubyRed));
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));

    final selectedPlan = _plans.firstWhere((p) => p['id'] == _selectedPlan);
    user.isPremium = true;
    user.premiumDaysRemaining = selectedPlan['days'];
    await authProvider.updateUser(user);

    setState(() => _isProcessing = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkGrey,
        title: const Text('Payment Successful', style: TextStyle(color: Colors.white)),
        content: Text('Premium activated for ${selectedPlan['duration']}!', style: const TextStyle(color: AppColors.greyText)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldGreen),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlanData = _plans.firstWhere((p) => p['id'] == _selectedPlan);

    return Scaffold(
      backgroundColor: AppColors.carbonBlack,
      appBar: AppBar(title: const Text('Premium Subscription'), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.workspace_premium, size: 30, color: Colors.white)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Premium Features', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        const Text('Access AI analysis & advanced tools', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Select Plan', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            ..._plans.map((plan) => _buildPlanCard(plan)),
            const SizedBox(height: 24),
            const Text('Payment Details', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: 'Wallet Address', hintStyle: const TextStyle(color: AppColors.greyText), prefixIcon: const Icon(Icons.account_balance_wallet, color: AppColors.greyText), border: InputBorder.none),
                onChanged: (value) => _walletAddress = value,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  hintText: 'Google Authenticator Code', hintStyle: const TextStyle(color: AppColors.greyText),
                  prefixIcon: const Icon(Icons.security, color: AppColors.greyText),
                  suffixIcon: _authCodeStatus == 'success' ? const Icon(Icons.check_circle, color: AppColors.emeraldGreen) : _authCodeStatus == 'failed' ? const Icon(Icons.cancel, color: AppColors.rubyRed) : null,
                  counterText: '', border: InputBorder.none,
                ),
                onChanged: _verifyAuthCode,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldGreen, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: _isProcessing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text('Pay \$${selectedPlanData['price']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final isSelected = _selectedPlan == plan['id'];
    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = plan['id']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.darkGrey,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.electricBlue : AppColors.lightDark),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan['duration'], style: TextStyle(color: isSelected ? Colors.white : AppColors.silverWhite, fontWeight: FontWeight.bold)),
                Text('${plan['days']} days', style: TextStyle(color: isSelected ? Colors.white70 : AppColors.greyText, fontSize: 12)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: isSelected ? Colors.white.withOpacity(0.2) : AppColors.lightDark, borderRadius: BorderRadius.circular(20)),
              child: Text('\$${plan['price']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}