import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/theme_constants.dart';
import '../utils/storage_helper.dart';

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    final List<Map<String, String>> languages = [
      {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇺🇸'},
      {'code': 'fa', 'name': 'Persian', 'native': 'فارسی', 'flag': '🇮🇷'},
      {'code': 'es', 'name': 'Spanish', 'native': 'Español', 'flag': '🇪🇸'},
      {'code': 'fr', 'name': 'French', 'native': 'Français', 'flag': '🇫🇷'},
      {'code': 'de', 'name': 'German', 'native': 'Deutsch', 'flag': '🇩🇪'},
      {'code': 'ar', 'name': 'Arabic', 'native': 'العربية', 'flag': '🇸🇦'},
      {'code': 'ja', 'name': 'Japanese', 'native': '日本語', 'flag': '🇯🇵'},
      {'code': 'zh', 'name': 'Chinese', 'native': '中文', 'flag': '🇨🇳'},
      {'code': 'ru', 'name': 'Russian', 'native': 'Русский', 'flag': '🇷🇺'},
      {'code': 'tr', 'name': 'Turkish', 'native': 'Türkçe', 'flag': '🇹🇷'},
      {'code': 'it', 'name': 'Italian', 'native': 'Italiano', 'flag': '🇮🇹'},
      {'code': 'pt', 'name': 'Portuguese', 'native': 'Português', 'flag': '🇵🇹'},
      {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'flag': '🇮🇳'},
      {'code': 'ko', 'name': 'Korean', 'native': '한국어', 'flag': '🇰🇷'},
    ];

    return Scaffold(
      backgroundColor: AppColors.carbonBlack,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: const Icon(Icons.language, size: 35, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Your Language', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Choose your preferred language', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3.5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final lang = languages[index];
                  final isSelected = languageProvider.currentLang == lang['code'];
                  return GestureDetector(
                    onTap: () async {
                      await languageProvider.setLanguage(lang['code']!);
                      await StorageHelper.setHasSelectedLanguage(true);
                      if (context.mounted) {
                        Navigator.pushReplacementNamed(context, '/auth');
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppColors.primaryGradient : AppColors.darkCardGradient,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isSelected ? AppColors.electricBlue : AppColors.darkGrey),
                        boxShadow: isSelected ? [AppShadows.glowBlue] : null,
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Text(lang['native']!, style: TextStyle(color: isSelected ? Colors.white : AppColors.silverWhite)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}