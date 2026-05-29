import 'package:flutter/material.dart';
import '../utils/theme_constants.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNavBar({super.key, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.darkCardGradient,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [AppShadows.cardShadow],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.trending_up, 'Demo', 0, AppColors.emeraldGreen),
              _buildNavItem(Icons.bar_chart, 'Stocks', 1, AppColors.electricBlue),
              _buildCenterNavItem(Icons.show_chart, 'Chart', 2),
              _buildNavItem(Icons.psychology, 'AI', 3, AppColors.royalPurple),
              _buildNavItem(Icons.person, 'Profile', 4, AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterNavItem(IconData icon, String label, int index) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        width: 64, height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected ? AppColors.primaryGradient : null,
          boxShadow: isSelected ? [AppShadows.glowBlue] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.white : AppColors.greyText, size: 28),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isSelected ? AppColors.electricBlue : AppColors.greyText, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, Color color) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? color : AppColors.greyText, size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isSelected ? color : AppColors.greyText, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}