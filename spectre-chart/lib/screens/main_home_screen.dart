import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/connectivity_provider.dart';
import '../providers/market_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';
import '../widgets/bottom_nav_bar.dart';
import 'chart_screen.dart';
import 'demo_trading_screen.dart';
import 'stocks_screen.dart';
import 'ai_analysis_screen.dart';
import 'settings_screen.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 2;
  final List<Widget> _screens = [
    const DemoTradingScreen(),
    const StocksScreen(),
    const ChartScreen(),
    const AiAnalysisScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  String _getLang() => Provider.of<LanguageProvider>(context, listen: false).currentLang;

  @override
  Widget build(BuildContext context) {
    final lang = _getLang();
    final t = (String key) => Translations.get(key, lang);
    final connectivity = Provider.of<ConnectivityProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppColors.carbonBlack,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.darkCardGradient,
              border: Border(bottom: BorderSide(color: AppColors.darkGrey)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: connectivity.isConnected ? AppColors.emeraldGreen.withOpacity(0.15) : AppColors.rubyRed.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: connectivity.isConnected ? AppColors.emeraldGreen.withOpacity(0.5) : AppColors.rubyRed.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: connectivity.isConnected ? AppColors.emeraldGreen : AppColors.rubyRed)),
                      const SizedBox(width: 8),
                      Text(connectivity.isConnected ? t('connected') : t('lost_connection'), style: TextStyle(color: connectivity.isConnected ? AppColors.emeraldGreen : AppColors.rubyRed, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withOpacity(0.5))),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, size: 16, color: AppColors.gold),
                      const SizedBox(width: 6),
                      Text('\$${(user?.demoBalance ?? 100000).toStringAsFixed(2)}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24), boxShadow: [AppShadows.glowPurple]),
            child: Row(
              children: [
                Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.waving_hand, color: Colors.white, size: 28)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, ${user?.username ?? 'Trader'}!', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(t('welcome_sub'), style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: IndexedStack(index: _selectedIndex, children: _screens)),
        ],
      ),
      bottomNavigationBar: BottomNavBar(selectedIndex: _selectedIndex, onTap: (index) => setState(() => _selectedIndex = index)),
    );
  }
}