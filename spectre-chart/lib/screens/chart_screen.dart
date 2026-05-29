import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/market_provider.dart';
import '../providers/language_provider.dart';
import '../utils/theme_constants.dart';
import '../widgets/asset_selector.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final List<Map<String, String>> _timeframes = [
    {'label': '1m', 'value': '1m'},
    {'label': '5m', 'value': '5m'},
    {'label': '15m', 'value': '15m'},
    {'label': '1h', 'value': '1h'},
    {'label': '4h', 'value': '4h'},
    {'label': '1d', 'value': '1d'},
    {'label': '1w', 'value': '1w'},
  ];

  double _minPrice = 0;
  double _maxPrice = 0;

  void _calculatePriceRange(List<dynamic> candles) {
    if (candles.isEmpty) return;
    _minPrice = candles.map((c) => c.low).reduce((a, b) => a < b ? a : b);
    _maxPrice = candles.map((c) => c.high).reduce((a, b) => a > b ? a : b);
    final padding = (_maxPrice - _minPrice) * 0.1;
    _minPrice -= padding;
    _maxPrice += padding;
  }

  @override
  Widget build(BuildContext context) {
    final marketProvider = Provider.of<MarketProvider>(context);
    final lang = Provider.of<LanguageProvider>(context).currentLang;
    final candles = marketProvider.candles;
    
    _calculatePriceRange(candles);

    return Column(
      children: [
        AssetSelector(
          selectedAsset: marketProvider.selectedSymbol,
          onAssetSelected: (symbol) => marketProvider.changeSymbol(symbol),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: _timeframes.length,
            itemBuilder: (context, index) {
              final tf = _timeframes[index];
              final isSelected = marketProvider.selectedInterval == tf['value'];
              return GestureDetector(
                onTap: () => marketProvider.changeInterval(tf['value']!),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.electricBlue : AppColors.darkGrey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(tf['label']!, style: TextStyle(color: isSelected ? Colors.white : AppColors.greyText)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: marketProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        drawVerticalLine: false,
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
                              if (index >= 0 && index < candles.length) {
                                return Text('${candles[index].time.hour}:00', style: const TextStyle(color: AppColors.greyText, fontSize: 9));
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
                      maxX: candles.length.toDouble() - 1,
                      minY: _minPrice,
                      maxY: _maxPrice,
                      lineBarsData: [
                        LineChartBarData(
                          spots: candles.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.close)).toList(),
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
              _buildInfoItem('O', candles.isNotEmpty ? candles.last.open.toStringAsFixed(2) : '0'),
              _buildInfoItem('H', candles.isNotEmpty ? candles.last.high.toStringAsFixed(2) : '0'),
              _buildInfoItem('L', candles.isNotEmpty ? candles.last.low.toStringAsFixed(2) : '0'),
              _buildInfoItem('C', candles.isNotEmpty ? candles.last.close.toStringAsFixed(2) : '0'),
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