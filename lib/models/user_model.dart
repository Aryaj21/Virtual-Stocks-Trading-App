class UserModel {
  final String uid;
  final String name;
  final String email;
  final double virtualBalance;
  final double totalPortfolioValue;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.virtualBalance,
    required this.totalPortfolioValue,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      virtualBalance: (map['virtualBalance'] ?? 1000000.0).toDouble(),
      totalPortfolioValue: (map['totalPortfolioValue'] ?? 1000000.0).toDouble(),
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'virtualBalance': virtualBalance,
      'totalPortfolioValue': totalPortfolioValue,
      'createdAt': createdAt,
    };
  }

  UserModel copyWith({
    double? virtualBalance,
    double? totalPortfolioValue,
  }) {
    return UserModel(
      uid: uid,
      name: name,
      email: email,
      virtualBalance: virtualBalance ?? this.virtualBalance,
      totalPortfolioValue: totalPortfolioValue ?? this.totalPortfolioValue,
      createdAt: createdAt,
    );
  }
}
