class StockModel {
  final String symbol;
  final String name;
  final double price;
  final double change;
  final double changePercent;
  final double high;
  final double low;
  final double open;
  final double previousClose;
  final int volume;

  const StockModel({
    required this.symbol,
    required this.name,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.high,
    required this.low,
    required this.open,
    required this.previousClose,
    required this.volume,
  });

  bool get isPositive => change >= 0;

  factory StockModel.fromAlphaVantage(
      String symbol, String name, Map<String, dynamic> quote) {
    return StockModel(
      symbol: symbol,
      name: name,
      price: double.tryParse(quote['05. price'] ?? '0') ?? 0,
      change: double.tryParse(quote['09. change'] ?? '0') ?? 0,
      changePercent: double.tryParse(
              (quote['10. change percent'] ?? '0%').replaceAll('%', '')) ??
          0,
      high: double.tryParse(quote['03. high'] ?? '0') ?? 0,
      low: double.tryParse(quote['04. low'] ?? '0') ?? 0,
      open: double.tryParse(quote['02. open'] ?? '0') ?? 0,
      previousClose: double.tryParse(quote['08. previous close'] ?? '0') ?? 0,
      volume: int.tryParse(quote['06. volume'] ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'symbol': symbol,
        'name': name,
        'price': price,
        'change': change,
        'changePercent': changePercent,
        'high': high,
        'low': low,
        'open': open,
        'previousClose': previousClose,
        'volume': volume,
      };
}
