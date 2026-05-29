import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/market_provider.dart';
import '../utils/translations.dart';
import '../utils/theme_constants.dart';

class DemoTradingScreen extends StatefulWidget {
  const DemoTradingScreen({super.key});

  @override
  State<DemoTradingScreen> createState() => _DemoTradingScreenState();
}

class _DemoTradingScreenState extends State<DemoTradingScreen> {
  String _selectedAsset = 'BTCUSDT';
  String _orderType = 'market';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _limitPriceController = TextEditingController();
  List<Map<String, dynamic>> _positions = [];

  final List<Map<String, dynamic>> _assets = [
    {'symbol': 'BTCUSDT', 'name': 'Bitcoin', 'icon': '₿'},
    {'symbol': 'ETHUSDT', 'name': 'Ethereum', 'icon': 'Ξ'},
    {'symbol': 'BNBUSDT', 'name': 'BNB', 'icon': 'B'},
    {'symbol': 'SOLUSDT', 'name': 'Solana', 'icon': '◎'},
  ];

  double _getCurrentPrice(String symbol) {
    return Provider.of<MarketProvider>(context, listen: false).currentPrice;
  }

  Future<void> _handleTrade(String direction) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    final lang = Provider.of<LanguageProvider>(context, listen: false).currentLang;
    
    if (user == null) return;

    if (user.demoBalance <= 0 && direction == 'BUY') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(lang == 'fa' ? 'موجودی دمو شما به صفر رسیده است' : 'Demo balance is zero'),
        backgroundColor: AppColors.rubyRed,
      ));
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enter valid amount'), backgroundColor: AppColors.rubyRed));
      return;
    }

    double executionPrice = _getCurrentPrice(_selectedAsset);
    if (_orderType == 'limit') {
      final limitPrice = double.tryParse(_limitPriceController.text);
      if (limitPrice == null || limitPrice <= 0) return;
      executionPrice = limitPrice;
    }

    final cost = amount * executionPrice;

    if (direction == 'BUY') {
      if (cost > user.demoBalance) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Insufficient balance'), backgroundColor: AppColors.rubyRed));
        return;
      }
      user.demoBalance -= cost;
    } else {
      user.demoBalance += cost;
    }

    setState(() {
      _positions.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'asset': _selectedAsset,
        'type': direction,
        'entry': executionPrice,
        'qty': amount,
      });
    });

    await authProvider.updateUser(user);
    _amountController.clear();
    _limitPriceController.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${direction == 'BUY' ? 'Bought' : 'Sold'} $amount $_selectedAsset'), backgroundColor: AppColors.emeraldGreen));
  }

  double _calculatePnL(Map<String, dynamic> position) {
    final currentPrice = _getCurrentPrice(position['asset']);
    if (position['type'] == 'BUY') {
      return (currentPrice - position['entry']) * position['qty'];
    } else {
      return (position['entry'] - currentPrice) * position['qty'];
    }
  }

  Future<void> _closePosition(Map<String, dynamic> position) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    final pnl = _calculatePnL(position);
    user.demoBalance += pnl;
    setState(() => _positions.remove(position));
    await authProvider.updateUser(user);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final marketProvider = Provider.of<MarketProvider>(context);
    final user = authProvider.currentUser;
    final lang = Provider.of<LanguageProvider>(context).currentLang;
    final isBalanceZero = (user?.demoBalance ?? 100000) <= 0;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isBalanceZero ? AppColors.redGradient : AppColors.greenGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [AppShadows.glowGold],
            ),
            child: Column(
              children: [
                Text(lang == 'fa' ? 'موجودی دمو' : 'Demo Balance', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text('\$${(user?.demoBalance ?? 100000).toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _assets.map((asset) {
                final isSelected = _selectedAsset == asset['symbol'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedAsset = asset['symbol']),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.electricBlue : AppColors.darkGrey,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Text(asset['icon'], style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(asset['name'], style: TextStyle(color: isSelected ? Colors.white : AppColors.silverWhite)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_assets.firstWhere((a) => a['symbol'] == _selectedAsset)['name'], style: const TextStyle(color: Colors.white)),
                Text('\$${marketProvider.currentPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.emeraldGreen, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _buildOrderTypeButton('market', 'Market', _orderType == 'market')),
                const SizedBox(width: 12),
                Expanded(child: _buildOrderTypeButton('limit', 'Limit', _orderType == 'limit')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Amount',
                filled: true,
                fillColor: AppColors.darkGrey,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                suffixText: _selectedAsset.replaceAll('USDT', ''),
              ),
            ),
          ),
          if (_orderType == 'limit') ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _limitPriceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Limit Price',
                  filled: true,
                  fillColor: AppColors.darkGrey,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isBalanceZero ? null : () => _handleTrade('BUY'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldGreen, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Text('BUY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleTrade('SELL'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.rubyRed, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Text('SELL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Open Positions (${_positions.length})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                if (_positions.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _positions.clear()),
                    child: Text('Close All', style: TextStyle(color: AppColors.rubyRed)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _positions.length,
            itemBuilder: (context, index) {
              final pos = _positions[index];
              final pnl = _calculatePnL(pos);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${pos['asset'].replaceAll('USDT', '')} - ${pos['type']}', style: const TextStyle(color: Colors.white)),
                          Text('Qty: ${pos['qty']} @ \$${pos['entry']}', style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${pnl.toStringAsFixed(2)}', style: TextStyle(color: pnl >= 0 ? AppColors.emeraldGreen : AppColors.rubyRed)),
                        GestureDetector(
                          onTap: () => _closePosition(pos),
                          child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: AppColors.rubyRed, borderRadius: BorderRadius.circular(8)), child: const Text('Close', style: TextStyle(color: Colors.white, fontSize: 10))),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildOrderTypeButton(String type, String label, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _orderType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.electricBlue : AppColors.darkGrey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.greyText))),
      ),
    );
  }
}