import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  final Map<String, List<void Function(Map<String, dynamic>)>> _listeners = {};
  Timer? _pingTimer;
  bool _isConnected = false;
  String _currentUrl = 'wss://stream.binance.com:9443/ws';

  bool get isConnected => _isConnected;

  Future<void> connect({String? customUrl}) async {
    if (_isConnected) return;
    
    final url = customUrl ?? _currentUrl;
    _channel = WebSocketChannel.connect(Uri.parse(url));
    
    _channel!.stream.listen(
      _handleMessage,
      onError: (error) {
        print('WebSocket error: $error');
        _isConnected = false;
        _reconnect();
      },
      onDone: () {
        print('WebSocket closed');
        _isConnected = false;
        _reconnect();
      },
    );
    
    _isConnected = true;
    _startPingTimer();
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      
      // Handle ping/pong
      if (data['e'] == 'ping') {
        _sendPong();
        return;
      }
      
      // Handle subscription responses
      if (data['result'] != null) {
        print('Subscription result: ${data['result']}');
        return;
      }
      
      // Dispatch to listeners based on stream name
      if (data['stream'] != null) {
        final streamName = data['stream'];
        final eventData = data['data'];
        _listeners[streamName]?.forEach((callback) => callback(eventData));
      }
      
      // Direct kline event (without stream wrapper)
      if (data['e'] == 'kline' && data['s'] != null && data['k'] != null) {
        final symbol = data['s'].toLowerCase();
        final interval = data['k']['i'];
        final streamName = '${symbol}@kline_$interval';
        _listeners[streamName]?.forEach((callback) => callback(data));
      }
    } catch (e) {
      print('Error parsing WebSocket message: $e');
    }
  }

  void _sendPong() {
    _channel?.sink.add(jsonEncode({'e': 'pong'}));
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isConnected) {
        _channel?.sink.add(jsonEncode({'e': 'ping'}));
      }
    });
  }

  void _reconnect() async {
    await Future.delayed(const Duration(seconds: 5));
    if (!_isConnected) {
      await connect();
      // Re-subscribe to all streams
      for (final stream in _listeners.keys) {
        subscribe(stream);
      }
    }
  }

  void subscribe(String streamName) {
    if (!_isConnected) {
      print('Cannot subscribe: not connected');
      return;
    }
    
    final message = jsonEncode({
      'method': 'SUBSCRIBE',
      'params': [streamName],
      'id': DateTime.now().millisecondsSinceEpoch,
    });
    _channel?.sink.add(message);
    print('Subscribed to: $streamName');
  }

  void unsubscribe(String streamName) {
    if (!_isConnected) return;
    
    final message = jsonEncode({
      'method': 'UNSUBSCRIBE',
      'params': [streamName],
      'id': DateTime.now().millisecondsSinceEpoch,
    });
    _channel?.sink.add(message);
  }

  void addListener(String streamName, void Function(Map<String, dynamic>) callback) {
    if (!_listeners.containsKey(streamName)) {
      _listeners[streamName] = [];
      subscribe(streamName);
    }
    _listeners[streamName]!.add(callback);
  }

  void removeListener(String streamName, void Function(Map<String, dynamic>) callback) {
    _listeners[streamName]?.remove(callback);
    if (_listeners[streamName]?.isEmpty ?? false) {
      _listeners.remove(streamName);
      unsubscribe(streamName);
    }
  }

  void disconnect() {
    _pingTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    _listeners.clear();
  }

  void dispose() {
    disconnect();
  }
}