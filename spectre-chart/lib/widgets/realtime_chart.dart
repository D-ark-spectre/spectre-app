import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/candle_model.dart';
import '../utils/theme_constants.dart';

class RealTimeChart extends StatefulWidget {
  final List<Candle> candles;
  final double currentPrice;

  const RealTimeChart({
    super.key,
    required this.candles,
    required this.currentPrice,
  });

  @override
  State<RealTimeChart> createState() => _RealTimeChartState();
}

class _RealTimeChartState extends State<RealTimeChart> {
  double _minPrice = 0;
  double _maxPrice = 0;

  @override
  void didUpdateWidget(RealTimeChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _calculatePriceRange();
  }

  void _calculatePriceRange() {
    if (widget.candles.isEmpty) return;
    _minPrice = widget.candles.map((c) => c.low).reduce((a, b) => a < b ? a : b);
    _maxPrice = widget.candles.map((c) => c.high).reduce((a, b) => a > b ? a : b);
    final padding = (_maxPrice - _minPrice) * 0.1;
    _minPrice -= padding;
    _maxPrice += padding;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.candles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    _calculatePriceRange();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Price Chart', style: TextStyle(color: AppColors.greyText, fontSize: 12)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '\$${widget.currentPrice.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppColors.emeraldGreen, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  drawHorizontalLine: true,
                  getDrawingHorizontalLine: (value) => FlLine(color: AppColors.darkGrey, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) => Text('\$${value.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.greyText, fontSize: 10)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 25,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < widget.candles.length) {
                          return Text('${widget.candles[index].time.hour}:00', style: const TextStyle(color: AppColors.greyText, fontSize: 9));
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: widget.candles.length.toDouble() - 1,
                minY: _minPrice,
                maxY: _maxPrice,
                lineBarsData: [
                  LineChartBarData(
                    spots: widget.candles.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.close)).toList(),
                    isCurved: true,
                    color: AppColors.electricBlue,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: AppColors.electricBlue.withOpacity(0.1)),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildInfoItem('O', widget.candles.last.open.toStringAsFixed(2)),
              _buildInfoItem('H', widget.candles.last.high.toStringAsFixed(2)),
              _buildInfoItem('L', widget.candles.last.low.toStringAsFixed(2)),
              _buildInfoItem('C', widget.candles.last.close.toStringAsFixed(2)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.greyText, fontSize: 10)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}