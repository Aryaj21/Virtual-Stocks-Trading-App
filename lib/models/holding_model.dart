class HoldingModel {
  final String symbol;
  final String name;
  final int quantity;
  final double avgBuyPrice;
  final double currentPrice;

  const HoldingModel({
    required this.symbol,
    required this.name,
    required this.quantity,
    required this.avgBuyPrice,
    required this.currentPrice,
  });

  double get currentValue => currentPrice * quantity;
  double get investedValue => avgBuyPrice * quantity;
  double get profitLoss => currentValue - investedValue;
  double get profitLossPercent =>
      investedValue != 0 ? (profitLoss / investedValue) * 100 : 0;
  bool get isProfit => profitLoss >= 0;

  factory HoldingModel.fromMap(Map<String, dynamic> map) {
    return HoldingModel(
      symbol: map['symbol'] ?? '',
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 0,
      avgBuyPrice: (map['avgBuyPrice'] ?? 0).toDouble(),
      currentPrice: (map['currentPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'symbol': symbol,
        'name': name,
        'quantity': quantity,
        'avgBuyPrice': avgBuyPrice,
        'currentPrice': currentPrice,
      };

  HoldingModel copyWith({int? quantity, double? avgBuyPrice, double? currentPrice}) {
    return HoldingModel(
      symbol: symbol,
      name: name,
      quantity: quantity ?? this.quantity,
      avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
      currentPrice: currentPrice ?? this.currentPrice,
    );
  }
}
