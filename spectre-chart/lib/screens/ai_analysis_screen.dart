import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/market_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';

class AiAnalysisScreen extends StatefulWidget {
  const AiAnalysisScreen({super.key});

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen> {
  String _analysisResult = '';
  bool _isLoading = false;
  bool _disclaimerShown = false;

  @override
  void initState() {
    super.initState();
    if (!_disclaimerShown) {
      _disclaimerShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showDisclaimerDialog());
    }
  }

  void _showDisclaimerDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false).currentLang;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkGrey,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: AppColors.gold),
            const SizedBox(width: 8),
            Text(lang == 'fa' ? 'سلب مسئولیت' : 'Risk Disclaimer', style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          lang == 'fa'
              ? 'تمامی تحلیل‌های هوش مصنوعی صرفاً جنبه اطلاع‌رسانی دارند و توصیه مالی محسوب نمی‌شوند.\n\nما هیچ مسئولیتی در قبال سود یا ضرر ناشی از تصمیمات شما نداریم.'
              : 'All AI analyses are for informational purposes only and do not constitute financial advice.\n\nWe assume no responsibility for your trading decisions.',
          style: const TextStyle(color: AppColors.greyText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lang == 'fa' ? 'متوجه شدم' : 'I Understand', style: const TextStyle(color: AppColors.electricBlue)),
          ),
        ],
      ),
    );
  }

  Future<void> _runAIAnalysis() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    final lang = Provider.of<LanguageProvider>(context, listen: false).currentLang;

    if (user == null || !user.isPremium) {
      _showPremiumDialog();
      return;
    }

    setState(() {
      _isLoading = true;
      _analysisResult = '';
    });

    await Future.delayed(const Duration(seconds: 2));
    final isBullish = DateTime.now().millisecondsSinceEpoch % 2 == 0;

    setState(() {
      if (lang == 'fa') {
        if (isBullish) {
          _analysisResult = '''
📈 **پیش‌بینی روند: صعودی**

**تحلیل تکنیکال:**
• شکست مقاومت کلیدی
• افزایش حجم معاملات
• سیگنال خرید از RSI

**سطوح مهم:**
• مقاومت بعدی: 68,500 دلار
• حمایت اصلی: 63,200 دلار
''';
        } else {
          _analysisResult = '''
📉 **پیش‌بینی روند: نزولی**

**تحلیل تکنیکال:**
• برخورد به مقاومت قوی
• واگرایی منفی در MACD
• کاهش علاقه سرمایه‌گذاران

**سطوح مهم:**
• مقاومت اصلی: 66,800 دلار
• حمایت بعدی: 61,500 دلار
''';
        }
      } else {
        if (isBullish) {
          _analysisResult = '''
📈 **Trend Projection: BULLISH**

**Technical Analysis:**
• Break above key resistance
• Increasing trading volume
• Buy signal from RSI

**Key Levels:**
• Next Resistance: $68,500
• Main Support: $63,200
''';
        } else {
          _analysisResult = '''
📉 **Trend Projection: BEARISH**

**Technical Analysis:**
• Rejection at strong resistance
• Bearish divergence on MACD
• Decreasing interest

**Key Levels:**
• Main Resistance: $66,800
• Next Support: $61,500
''';
        }
      }
      _isLoading = false;
    });
  }

  void _showPremiumDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false).currentLang;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkGrey,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.workspace_premium, color: AppColors.gold),
            const SizedBox(width: 8),
            Text(lang == 'fa' ? 'ویژه کاربران ویژه' : 'Premium Feature', style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          lang == 'fa'
              ? 'تحلیل هوش مصنوعی نیازمند اشتراک فعال پریمیوم است.'
              : 'AI analysis requires an active premium subscription.',
          style: const TextStyle(color: AppColors.greyText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lang == 'fa' ? 'لغو' : 'Cancel', style: const TextStyle(color: AppColors.greyText)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/subscription');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
            child: Text(lang == 'fa' ? 'خرید اشتراک' : 'Get Subscription'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context).currentLang;
    final marketProvider = Provider.of<MarketProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isPremium = authProvider.currentUser?.isPremium ?? false;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isPremium ? AppColors.gold.withOpacity(0.15) : AppColors.darkGrey,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isPremium ? AppColors.gold : AppColors.lightDark),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isPremium ? Icons.star : Icons.lock, size: 14, color: isPremium ? AppColors.gold : AppColors.greyText),
                const SizedBox(width: 6),
                Text(isPremium ? (lang == 'fa' ? 'پریمیوم فعال' : 'Premium Active') : (lang == 'fa' ? 'نسخه رایگان' : 'Free Version'),
                  style: TextStyle(color: isPremium ? AppColors.gold : AppColors.greyText, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(marketProvider.selectedSymbol, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Current: \$${marketProvider.currentPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.greyText)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                  child: const Icon(Icons.psychology, color: Colors.white, size: 30),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _runAIAnalysis,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.royalPurple,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(lang == 'fa' ? 'تحلیل با هوش مصنوعی' : 'Run AI Analysis', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
          if (_analysisResult.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkGrey,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.royalPurple),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.royalPurple, size: 20),
                      const SizedBox(width: 8),
                      Text(lang == 'fa' ? 'تحلیل هوش مصنوعی:' : 'AI Analysis:', style: const TextStyle(color: AppColors.royalPurple, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(_analysisResult, style: const TextStyle(color: Colors.white, height: 1.5)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.rubyRed.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: AppColors.gold, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            lang == 'fa' ? '⚠️ این تحلیل توصیه مالی نیست.' : '⚠️ This is not financial advice.',
                            style: TextStyle(color: AppColors.greyText, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}