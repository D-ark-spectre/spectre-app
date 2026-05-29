import 'package:flutter/material.dart';
import '../utils/theme_constants.dart';

class GlowingContainer extends StatelessWidget {
  final Widget child;
  final bool isGlowing;
  final Color? glowColor;
  final double borderRadius;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;

  const GlowingContainer({
    super.key,
    required this.child,
    this.isGlowing = false,
    this.glowColor,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      margin: margin,
      decoration: BoxDecoration(
        gradient: isGlowing 
            ? AppColors.darkCardGradient
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkGrey, AppColors.carbonBlack],
              ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isGlowing && glowColor != null
              ? glowColor!.withOpacity(0.5)
              : Colors.transparent,
          width: 1,
        ),
        boxShadow: isGlowing
            ? [
                BoxShadow(
                  color: (glowColor ?? AppColors.electricBlue).withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}