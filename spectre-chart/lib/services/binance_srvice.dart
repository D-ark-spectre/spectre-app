import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:dio/dio.dart';
import '../models/candle_model.dart';

class BinanceService {
  static const String _baseWebSocketUrl = 'wss://stream.binance.com:9443/ws';
  static const String _baseRestUrl = 'https://api.binance.com/api/v3';
  
  WebSocketChannel? _channel;
  final Map<String, List<void Function(Candle)>> _candleCallbacks = {};

  void subscribeKline(String symbol, String interval, void Function(Candle) onCandle) {
    final streamName = '${symbol.toLowerCase()}@kline_$interval';
    
    if (!_candleCallbacks.containsKey(streamName)) {
      _candleCallbacks[streamName] = [];
    }
    _candleCallbacks[streamName]!.add(onCandle);

    if (_channel == null) {
      _connect();
    } else {
      _sendSubscribe(streamName);
    }
  }

  void _connect() {
    _channel = WebSocketChannel.connect(Uri.parse(_baseWebSocketUrl));
    _channel!.stream.listen(_handleMessage);
  }

  void _sendSubscribe(String streamName) {
    final subscribeMsg = jsonEncode({
      'method': 'SUBSCRIBE',
      'params': [streamName],
      'id': DateTime.now().millisecondsSinceEpoch,
    });
    _channel!.sink.add(subscribeMsg);
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      if (data['e'] == 'kline') {
        final klineData = data['k'];
        final symbol = data['s'].toLowerCase();
        final interval = klineData['i'];
        final streamName = '${symbol}@kline_$interval';
        
        final candle = Candle.fromBinanceKline([
          klineData['t'],
          klineData['o'],
          klineData['h'],
          klineData['l'],
          klineData['c'],
          klineData['v'],
        ]);
        
        _candleCallbacks[streamName]?.forEach((callback) => callback(candle));
      }
    } catch (e) {
      print('WebSocket error: $e');
    }
  }

  static Future<List<Candle>> getHistoricalKlines(
    String symbol,
    String interval, {
    int limit = 100,
  }) async {
    final dio = Dio();
    final response = await dio.get(
      '$_baseRestUrl/klines',
      queryParameters: {
        'symbol': symbol.toUpperCase(),
        'interval': interval,
        'limit': limit,
      },
    );
    
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((kline) => Candle.fromBinanceKline(kline)).toList();
    }
    return [];
  }

  void dispose() {
    _channel?.sink.close();
    _channel = null;
    _candleCallbacks.clear();
  }
}