import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { buy, sell }

class TransactionModel {
  final String id;
  final String symbol;
  final String name;
  final TransactionType type;
  final int quantity;
  final double price;
  final double totalAmount;
  final DateTime timestamp;

  const TransactionModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.type,
    required this.quantity,
    required this.price,
    required this.totalAmount,
    required this.timestamp,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      symbol: map['symbol'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] == 'buy' ? TransactionType.buy : TransactionType.sell,
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'symbol': symbol,
        'name': name,
        'type': type == TransactionType.buy ? 'buy' : 'sell',
        'quantity': quantity,
        'price': price,
        'totalAmount': totalAmount,
        'timestamp': Timestamp.fromDate(timestamp),
      };
}
