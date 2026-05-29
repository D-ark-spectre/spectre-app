class Candle {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  Candle({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.volume = 0,
  });

  factory Candle.fromBinanceKline(List<dynamic> kline) {
    return Candle(
      time: DateTime.fromMillisecondsSinceEpoch(kline[0] as int),
      open: double.parse(kline[1].toString()),
      high: double.parse(kline[2].toString()),
      low: double.parse(kline[3].toString()),
      close: double.parse(kline[4].toString()),
      volume: double.parse(kline[5].toString()),
    );
  }

  bool get isBullish => close >= open;
  bool get isBearish => close < open;
}