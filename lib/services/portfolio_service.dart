import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/holding_model.dart';
import '../models/transaction_model.dart';
import '../models/stock_model.dart';

class PortfolioService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _holdings(String uid) =>
      _db.collection('users').doc(uid).collection('holdings');

  CollectionReference _transactions(String uid) =>
      _db.collection('users').doc(uid).collection('transactions');

  Stream<List<HoldingModel>> holdingsStream(String uid) {
    return _holdings(uid).snapshots().map((snap) =>
        snap.docs.map((d) => HoldingModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  Stream<List<TransactionModel>> transactionsStream(String uid) {
    return _transactions(uid)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TransactionModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }

  Future<void> buyStock({
    required String uid,
    required StockModel stock,
    required int quantity,
    required double currentBalance,
  }) async {
    final totalCost = stock.price * quantity;
    if (totalCost > currentBalance) throw 'Insufficient virtual balance.';

    final holdingRef = _holdings(uid).doc(stock.symbol);
    final holdingSnap = await holdingRef.get();

    final batch = _db.batch();

    if (holdingSnap.exists) {
      final existing = HoldingModel.fromMap(holdingSnap.data() as Map<String, dynamic>);
      final newQty = existing.quantity + quantity;
      final newAvg =
          ((existing.avgBuyPrice * existing.quantity) + (stock.price * quantity)) / newQty;
      batch.update(holdingRef, {
        'quantity': newQty,
        'avgBuyPrice': newAvg,
        'currentPrice': stock.price,
      });
    } else {
      final holding = HoldingModel(
        symbol: stock.symbol,
        name: stock.name,
        quantity: quantity,
        avgBuyPrice: stock.price,
        currentPrice: stock.price,
      );
      batch.set(holdingRef, holding.toMap());
    }

    // Record transaction
    final txRef = _transactions(uid).doc();
    final tx = TransactionModel(
      id: txRef.id,
      symbol: stock.symbol,
      name: stock.name,
      type: TransactionType.buy,
      quantity: quantity,
      price: stock.price,
      totalAmount: totalCost,
      timestamp: DateTime.now(),
    );
    batch.set(txRef, tx.toMap());

    // Update user balance
    final newBalance = currentBalance - totalCost;
    batch.update(_db.collection('users').doc(uid), {
      'virtualBalance': newBalance,
    });

    await batch.commit();
  }

  Future<void> sellStock({
    required String uid,
    required StockModel stock,
    required int quantity,
    required double currentBalance,
    required int ownedQuantity,
  }) async {
    if (quantity > ownedQuantity) throw 'You don\'t own enough shares.';

    final totalRevenue = stock.price * quantity;
    final holdingRef = _holdings(uid).doc(stock.symbol);
    final batch = _db.batch();

    final newQty = ownedQuantity - quantity;
    if (newQty == 0) {
      batch.delete(holdingRef);
    } else {
      batch.update(holdingRef, {
        'quantity': newQty,
        'currentPrice': stock.price,
      });
    }

    // Record transaction
    final txRef = _transactions(uid).doc();
    final tx = TransactionModel(
      id: txRef.id,
      symbol: stock.symbol,
      name: stock.name,
      type: TransactionType.sell,
      quantity: quantity,
      price: stock.price,
      totalAmount: totalRevenue,
      timestamp: DateTime.now(),
    );
    batch.set(txRef, tx.toMap());

    // Update user balance
    final newBalance = currentBalance + totalRevenue;
    batch.update(_db.collection('users').doc(uid), {
      'virtualBalance': newBalance,
    });

    await batch.commit();
  }

  Future<void> updateHoldingPrices(String uid, Map<String, double> prices) async {
    final holdings = await _holdings(uid).get();
    final batch = _db.batch();
    for (final doc in holdings.docs) {
      final symbol = doc['symbol'] as String;
      if (prices.containsKey(symbol)) {
        batch.update(doc.reference, {'currentPrice': prices[symbol]});
      }
    }
    await batch.commit();
  }
}
