import 'package:flutter/material.dart';
import '../models/candle_model.dart';
import '../services/binance_service.dart';

class MarketProvider extends ChangeNotifier {
  final BinanceService _binanceService = BinanceService();
  
  List<Candle> _candles = [];
  double _currentPrice = 0;
  String _selectedSymbol = 'BTCUSDT';
  String _selectedInterval = '1h';
  bool _isLoading = false;
  String? _error;

  List<Candle> get candles => _candles;
  double get currentPrice => _currentPrice;
  String get selectedSymbol => _selectedSymbol;
  String get selectedInterval => _selectedInterval;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void initialize() {
    loadHistoricalData();
    subscribeToRealTime();
  }

  Future<void> loadHistoricalData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final historicalCandles = await BinanceService.getHistoricalKlines(
        _selectedSymbol,
        _selectedInterval,
        limit: 100,
      );
      _candles = historicalCandles;
      if (_candles.isNotEmpty) {
        _currentPrice = _candles.last.close;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load data: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void subscribeToRealTime() {
    _binanceService.subscribeKline(
      _selectedSymbol,
      _selectedInterval,
      (newCandle) {
        final index = _candles.indexWhere((c) => c.time == newCandle.time);
        if (index != -1) {
          _candles[index] = newCandle;
        } else {
          _candles.add(newCandle);
          if (_candles.length > 100) {
            _candles.removeAt(0);
          }
        }
        _currentPrice = newCandle.close;
        notifyListeners();
      },
    );
  }

  void changeSymbol(String symbol) {
    if (_selectedSymbol == symbol) return;
    _selectedSymbol = symbol;
    loadHistoricalData();
  }

  void changeInterval(String interval) {
    if (_selectedInterval == interval) return;
    _selectedInterval = interval;
    loadHistoricalData();
  }

  @override
  void dispose() {
    _binanceService.dispose();
    super.dispose();
  }
}