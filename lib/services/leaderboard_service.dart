import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class LeaderboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<UserModel>> leaderboardStream() {
    return _db
        .collection('users')
        .orderBy('totalPortfolioValue', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => UserModel.fromMap(d.data())).toList());
  }

  Future<int> getUserRank(String uid) async {
    final snap = await _db
        .collection('users')
        .orderBy('totalPortfolioValue', descending: true)
        .get();
    final index = snap.docs.indexWhere((d) => d.id == uid);
    return index == -1 ? -1 : index + 1;
  }

  Future<void> updatePortfolioValue(String uid, double totalValue) async {
    await _db.collection('users').doc(uid).update({
      'totalPortfolioValue': totalValue,
    });
  }
}
