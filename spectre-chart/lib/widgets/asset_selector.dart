import 'package:flutter/material.dart';
import '../utils/theme_constants.dart';

class AssetSelector extends StatefulWidget {
  final String selectedAsset;
  final Function(String) onAssetSelected;

  const AssetSelector({super.key, required this.selectedAsset, required this.onAssetSelected});

  @override
  State<AssetSelector> createState() => _AssetSelectorState();
}

class _AssetSelectorState extends State<AssetSelector> {
  String _searchQuery = '';
  
  final List<Map<String, dynamic>> _assets = [
    {'symbol': 'BTCUSDT', 'name': 'Bitcoin', 'icon': '₿', 'color': AppColors.gold},
    {'symbol': 'ETHUSDT', 'name': 'Ethereum', 'icon': 'Ξ', 'color': AppColors.electricBlue},
    {'symbol': 'BNBUSDT', 'name': 'BNB', 'icon': 'B', 'color': AppColors.emeraldGreen},
    {'symbol': 'SOLUSDT', 'name': 'Solana', 'icon': '◎', 'color': AppColors.royalPurple},
    {'symbol': 'XRPUSDT', 'name': 'Ripple', 'icon': 'X', 'color': AppColors.rubyRed},
    {'symbol': 'ADAUSDT', 'name': 'Cardano', 'icon': 'A', 'color': AppColors.greyText},
  ];

  List<Map<String, dynamic>> get _filteredAssets {
    if (_searchQuery.isEmpty) return _assets;
    return _assets.where((asset) =>
      asset['symbol'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      asset['name'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search assets...',
              hintStyle: TextStyle(color: AppColors.greyText),
              prefixIcon: Icon(Icons.search, color: AppColors.greyText),
              filled: true,
              fillColor: AppColors.lightDark,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: _filteredAssets.length,
              itemBuilder: (context, index) {
                final asset = _filteredAssets[index];
                final isSelected = widget.selectedAsset == asset['symbol'];
                return GestureDetector(
                  onTap: () => widget.onAssetSelected(asset['symbol']),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.electricBlue.withOpacity(0.2) : AppColors.lightDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppColors.electricBlue : Colors.transparent),
                    ),
                    child: Row(
                      children: [
                        Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(20)),
                          child: Center(child: Text(asset['icon'], style: const TextStyle(fontSize: 20))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(asset['symbol'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text(asset['name'], style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                          ],
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}