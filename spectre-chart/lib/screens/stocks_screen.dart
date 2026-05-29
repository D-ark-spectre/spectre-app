import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/theme_constants.dart';

class StocksScreen extends StatefulWidget {
  const StocksScreen({super.key});

  @override
  State<StocksScreen> createState() => _StocksScreenState();
}

class _StocksScreenState extends State<StocksScreen> {
  String _selectedStock = 'AAPL';
  
  final List<Map<String, dynamic>> _stocks = [
    {'symbol': 'AAPL', 'name': 'Apple Inc.', 'price': 189.84, 'change': 1.25, 'icon': '🍎'},
    {'symbol': 'TSLA', 'name': 'Tesla Inc.', 'price': 177.46, 'change': -2.40, 'icon': '⚡'},
    {'symbol': 'MSFT', 'name': 'Microsoft', 'price': 421.90, 'change': 0.85, 'icon': '💻'},
    {'symbol': 'NVDA', 'name': 'Nvidia', 'price': 948.22, 'change': 7.32, 'icon': '🎮'},
    {'symbol': 'AMZN', 'name': 'Amazon', 'price': 185.50, 'change': -0.40, 'icon': '📦'},
    {'symbol': 'GOOGL', 'name': 'Google', 'price': 173.50, 'change': 1.10, 'icon': '🔍'},
  ];

  final List<double> _priceData = [185, 187, 186, 188, 190, 189, 191, 193, 192, 194, 196, 195];
  final List<String> _timeframes = ['1D', '1W', '1M', '3M', '1Y'];

  @override
  Widget build(BuildContext context) {
    final selectedStock = _stocks.firstWhere((s) => s['symbol'] == _selectedStock);
    final isPositive = selectedStock['change'] >= 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.carbonBlack, AppColors.darkGrey],
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _stocks.length,
              itemBuilder: (context, index) {
                final stock = _stocks[index];
                final isSelected = _selectedStock == stock['symbol'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedStock = stock['symbol']),
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    width: 80,
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.darkGrey,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isSelected ? AppColors.electricBlue : AppColors.lightDark),
                      boxShadow: isSelected ? [AppShadows.glowBlue] : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(stock['icon'], style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 4),
                        Text(stock['symbol'], style: TextStyle(color: isSelected ? Colors.white : AppColors.silverWhite, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.darkCardGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [AppShadows.cardShadow],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(selectedStock['name'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(selectedStock['symbol'], style: const TextStyle(color: AppColors.greyText, fontSize: 14)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('\$${selectedStock['price']}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: (isPositive ? AppColors.emeraldGreen : AppColors.rubyRed).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${isPositive ? '+' : ''}${selectedStock['change']}%',
                        style: TextStyle(color: isPositive ? AppColors.emeraldGreen : AppColors.rubyRed, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _timeframes.length,
              itemBuilder: (context, index) {
                final tf = _timeframes[index];
                final isSelected = tf == '1D';
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.electricBlue : AppColors.darkGrey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(tf, style: TextStyle(color: isSelected ? Colors.white : AppColors.greyText)),
                );
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true, drawVerticalLine: false, drawHorizontalLine: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _priceData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                      isCurved: true,
                      color: isPositive ? AppColors.emeraldGreen : AppColors.rubyRed,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: (isPositive ? AppColors.emeraldGreen : AppColors.rubyRed).withOpacity(0.1)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Volume', '32.4M'),
                _buildStatItem('Market Cap', '2.8T'),
                _buildStatItem('P/E Ratio', '28.5'),
                _buildStatItem('Dividend', '0.52%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.greyText, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}