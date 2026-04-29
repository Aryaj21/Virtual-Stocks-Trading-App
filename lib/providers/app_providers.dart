import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/stock_service.dart';
import '../services/portfolio_service.dart';
import '../services/leaderboard_service.dart';
import '../models/user_model.dart';
import '../models/stock_model.dart';
import '../models/holding_model.dart';
import '../models/transaction_model.dart';

// Services
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final stockServiceProvider = Provider<StockService>((ref) => StockService());
final portfolioServiceProvider =
    Provider<PortfolioService>((ref) => PortfolioService());
final leaderboardServiceProvider =
    Provider<LeaderboardService>((ref) => LeaderboardService());

// Auth state
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges;
});

// Current user data
final currentUserProvider =
    FutureProvider.family<UserModel?, String>((ref, uid) async {
  return ref.read(authServiceProvider).getUserData(uid);
});

// Holdings stream
final holdingsProvider =
    StreamProvider.family<List<HoldingModel>, String>((ref, uid) {
  return ref.read(portfolioServiceProvider).holdingsStream(uid);
});

// Transactions stream
final transactionsProvider =
    StreamProvider.family<List<TransactionModel>, String>((ref, uid) {
  return ref.read(portfolioServiceProvider).transactionsStream(uid);
});

// Popular stocks
final popularStocksProvider = FutureProvider<List<StockModel>>((ref) async {
  return ref.read(stockServiceProvider).getPopularStocks();
});

// Stock quote for a specific symbol
final stockQuoteProvider =
    FutureProvider.family<StockModel?, Map<String, String>>(
        (ref, params) async {
  return ref
      .read(stockServiceProvider)
      .getQuote(params['symbol']!, params['name']!);
});

// Stock intraday chart data
final intradayDataProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, symbol) async {
  return ref.read(stockServiceProvider).getIntradayData(symbol);
});

// Leaderboard stream
final leaderboardProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.read(leaderboardServiceProvider).leaderboardStream();
});

// Search results
final searchResultsProvider =
    StateProvider<List<Map<String, String>>>((ref) => []);
final searchQueryProvider = StateProvider<String>((ref) => '');
final isSearchLoadingProvider = StateProvider<bool>((ref) => false);
