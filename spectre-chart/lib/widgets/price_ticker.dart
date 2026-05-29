import 'package:flutter/material.dart';
import '../utils/theme_constants.dart';

class PriceTicker extends StatefulWidget {
  final double price;
  final double previousPrice;

  const PriceTicker({
    super.key,
    required this.price,
    required this.previousPrice,
  });

  @override
  State<PriceTicker> createState() => _PriceTickerState();
}

class _PriceTickerState extends State<PriceTicker> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Color _backgroundColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppDurations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (widget.price > widget.previousPrice) {
      _backgroundColor = AppColors.emeraldGreen.withOpacity(0.2);
      _animationController.forward().then((_) => _animationController.reverse());
    } else if (widget.price < widget.previousPrice) {
      _backgroundColor = AppColors.rubyRed.withOpacity(0.2);
      _animationController.forward().then((_) => _animationController.reverse());
    }
  }

  @override
  void didUpdateWidget(PriceTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.price != oldWidget.price) {
      if (widget.price > oldWidget.price) {
        _backgroundColor = AppColors.emeraldGreen.withOpacity(0.2);
      } else if (widget.price < oldWidget.price) {
        _backgroundColor = AppColors.rubyRed.withOpacity(0.2);
      }
      _animationController.forward().then((_) => _animationController.reverse());
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUp = widget.price >= widget.previousPrice;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUp ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: isUp ? AppColors.emeraldGreen : AppColors.rubyRed,
                ),
                const SizedBox(width: 4),
                Text(
                  '\$${widget.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isUp ? AppColors.emeraldGreen : AppColors.rubyRed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}