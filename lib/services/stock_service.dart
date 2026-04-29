import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_model.dart';

class StockService {
  static const String _baseUrl = 'https://www.alphavantage.co/query';
  static const String _apiKey = 'TABX82SW6BY99BN0';

  // API-first with hardcoded fallback.
  static const List<Map<String, String>> popularStocks = [
    {'symbol': 'AAPL', 'name': 'Apple Inc.'},
    {'symbol': 'MSFT', 'name': 'Microsoft Corp.'},
    {'symbol': 'GOOGL', 'name': 'Alphabet Inc.'},
    {'symbol': 'TSLA', 'name': 'Tesla Inc.'},
    {'symbol': 'AMZN', 'name': 'Amazon.com Inc.'},
    {'symbol': 'NVDA', 'name': 'NVIDIA Corp.'},
    {'symbol': 'META', 'name': 'Meta Platforms Inc.'},
    {'symbol': 'NFLX', 'name': 'Netflix Inc.'},
    {'symbol': 'AMD', 'name': 'Advanced Micro Devices Inc.'},
    {'symbol': 'INTC', 'name': 'Intel Corp.'},
    {'symbol': 'JPM', 'name': 'JPMorgan Chase & Co.'},
    {'symbol': 'BA', 'name': 'Boeing Co.'},
  ];

  static const Map<String, Map<String, dynamic>> _hardcodedQuotes = {
    'AAPL': {
      'name': 'Apple Inc.',
      'price': 212.45,
      'change': 1.82,
      'changePercent': 0.86,
      'high': 214.10,
      'low': 210.80,
      'open': 211.20,
      'previousClose': 210.63,
      'volume': 54200000,
    },
    'MSFT': {
      'name': 'Microsoft Corp.',
      'price': 428.70,
      'change': -1.35,
      'changePercent': -0.31,
      'high': 431.20,
      'low': 426.90,
      'open': 429.40,
      'previousClose': 430.05,
      'volume': 24600000,
    },
    'GOOGL': {
      'name': 'Alphabet Inc.',
      'price': 173.25,
      'change': 0.74,
      'changePercent': 0.43,
      'high': 174.10,
      'low': 171.95,
      'open': 172.20,
      'previousClose': 172.51,
      'volume': 19800000,
    },
    'TSLA': {
      'name': 'Tesla Inc.',
      'price': 246.30,
      'change': 3.65,
      'changePercent': 1.50,
      'high': 249.00,
      'low': 241.60,
      'open': 242.90,
      'previousClose': 242.65,
      'volume': 97800000,
    },
    'AMZN': {
      'name': 'Amazon.com Inc.',
      'price': 184.55,
      'change': 0.95,
      'changePercent': 0.52,
      'high': 186.10,
      'low': 182.90,
      'open': 183.40,
      'previousClose': 183.60,
      'volume': 33600000,
    },
    'NVDA': {
      'name': 'NVIDIA Corp.',
      'price': 938.20,
      'change': 8.40,
      'changePercent': 0.90,
      'high': 944.50,
      'low': 926.00,
      'open': 930.40,
      'previousClose': 929.80,
      'volume': 48100000,
    },
    'META': {
      'name': 'Meta Platforms Inc.',
      'price': 506.80,
      'change': -2.10,
      'changePercent': -0.41,
      'high': 511.20,
      'low': 503.10,
      'open': 509.40,
      'previousClose': 508.90,
      'volume': 17200000,
    },
    'NFLX': {
      'name': 'Netflix Inc.',
      'price': 621.35,
      'change': 4.20,
      'changePercent': 0.68,
      'high': 625.00,
      'low': 615.60,
      'open': 617.20,
      'previousClose': 617.15,
      'volume': 8200000,
    },
    'AMD': {
      'name': 'Advanced Micro Devices Inc.',
      'price': 171.65,
      'change': 1.10,
      'changePercent': 0.64,
      'high': 173.20,
      'low': 169.50,
      'open': 170.00,
      'previousClose': 170.55,
      'volume': 40600000,
    },
    'INTC': {
      'name': 'Intel Corp.',
      'price': 34.80,
      'change': -0.18,
      'changePercent': -0.51,
      'high': 35.20,
      'low': 34.40,
      'open': 34.95,
      'previousClose': 34.98,
      'volume': 28900000,
    },
    'JPM': {
      'name': 'JPMorgan Chase & Co.',
      'price': 198.45,
      'change': 0.72,
      'changePercent': 0.36,
      'high': 199.30,
      'low': 196.70,
      'open': 197.00,
      'previousClose': 197.73,
      'volume': 9800000,
    },
    'BA': {
      'name': 'Boeing Co.',
      'price': 176.10,
      'change': -1.85,
      'changePercent': -1.04,
      'high': 179.00,
      'low': 175.20,
      'open': 178.40,
      'previousClose': 177.95,
      'volume': 11200000,
    },
  };

  static const Duration _popularTtl = Duration(minutes: 30);
  static const Duration _quoteTtl = Duration(minutes: 15);
  static const Duration _chartTtl = Duration(minutes: 30);

  DateTime? _lastPopularFetchAt;
  List<StockModel> _popularCache = [];
  final Map<String, StockModel> _quoteCache = {};
  final Map<String, DateTime> _quoteFetchedAt = {};
  final Map<String, List<Map<String, dynamic>>> _chartCache = {};
  final Map<String, DateTime> _chartFetchedAt = {};

  bool _isRateLimitPayload(Map<String, dynamic> payload) {
    return payload.containsKey('Information') ||
        payload.containsKey('Note') ||
        payload.containsKey('Error Message');
  }

  bool _isFresh(DateTime? at, Duration ttl) {
    if (at == null) return false;
    return DateTime.now().difference(at) < ttl;
  }

  StockModel? _hardcodedQuote(String symbol, String name) {
    final data = _hardcodedQuotes[symbol];
    if (data == null) return null;
    return StockModel(
      symbol: symbol,
      name: (data['name'] ?? name).toString(),
      price: (data['price'] as num).toDouble(),
      change: (data['change'] as num).toDouble(),
      changePercent: (data['changePercent'] as num).toDouble(),
      high: (data['high'] as num).toDouble(),
      low: (data['low'] as num).toDouble(),
      open: (data['open'] as num).toDouble(),
      previousClose: (data['previousClose'] as num).toDouble(),
      volume: (data['volume'] as num).toInt(),
    );
  }

  List<Map<String, dynamic>> _hardcodedChart(String symbol) {
    final seed = symbol.codeUnits.fold<int>(0, (a, b) => a + b);
    final basePrice =
        (_hardcodedQuotes[symbol]?['price'] as num?)?.toDouble() ?? 100;
    final patternType = seed % 6;
    final amplitude = 0.12 + ((seed % 7) * 0.035);
    final phase = (seed % 10) / 10.0;
    final now = DateTime.now();
    final points = <Map<String, dynamic>>[];
    for (var i = 59; i >= 0; i--) {
      final t = now.subtract(Duration(minutes: i * 5));
      final x = (60 - i).toDouble();
      final wave1 = ((x + phase * 12) % 12 - 6) * amplitude;
      final wave2 = ((x + phase * 7) % 7 - 3.5) * (amplitude * 0.55);
      final segment = x / 60.0;

      // Distinct chart families so stocks visually diverge:
      // 0: rise -> fall -> rise
      // 1: fall -> rise -> fall
      // 2: strong steady uptrend with dips
      // 3: downtrend with relief bounces
      // 4: sideways/choppy mean-reverting
      // 5: volatile swings with late breakout
      double drift;
      switch (patternType) {
        case 0:
          if (segment < 0.33) {
            drift = x * 0.030;
          } else if (segment < 0.66) {
            drift = 0.99 - ((segment - 0.33) * 3.0 * 1.25);
          } else {
            drift = -0.26 + ((segment - 0.66) * 3.0 * 1.15);
          }
          break;
        case 1:
          if (segment < 0.33) {
            drift = -(x * 0.026);
          } else if (segment < 0.66) {
            drift = -0.86 + ((segment - 0.33) * 3.0 * 1.30);
          } else {
            drift = 0.43 - ((segment - 0.66) * 3.0 * 1.10);
          }
          break;
        case 2:
          drift = (x * 0.040) - (segment > 0.58 ? (segment - 0.58) * 0.75 : 0);
          break;
        case 3:
          drift = -(x * 0.034) + (segment > 0.45 ? (segment - 0.45) * 0.40 : 0);
          break;
        case 4:
          drift = ((segment - 0.5) * 0.18);
          break;
        default:
          drift = (segment < 0.80)
              ? ((segment - 0.4) * 0.55)
              : (0.22 + ((segment - 0.80) * 2.8));
      }

      final microNoise = (((seed + i * 13) % 9) - 4) * 0.012;
      points.add({
        'time': t.toIso8601String(),
        'close': (basePrice + wave1 + wave2 + drift + microNoise).toDouble(),
      });
    }
    return points;
  }

  Future<StockModel?> getQuote(String symbol, String name) async {
    if (_isFresh(_quoteFetchedAt[symbol], _quoteTtl) &&
        _quoteCache.containsKey(symbol)) {
      return _quoteCache[symbol];
    }

    try {
      final uri = Uri.parse(
          '$_baseUrl?function=GLOBAL_QUOTE&symbol=$symbol&apikey=$_apiKey');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (_isRateLimitPayload(data)) {
          return _quoteCache[symbol] ?? _hardcodedQuote(symbol, name);
        }

        final quote = data['Global Quote'] as Map<String, dynamic>?;
        if (quote != null && quote.isNotEmpty) {
          final model = StockModel.fromAlphaVantage(symbol, name, quote);
          _quoteCache[symbol] = model;
          _quoteFetchedAt[symbol] = DateTime.now();
          return model;
        }
      }
    } catch (e) {
      print('Error fetching quote for $symbol: $e');
    }
    return _quoteCache[symbol] ?? _hardcodedQuote(symbol, name);
  }

  Future<List<StockModel>> getPopularStocks() async {
    if (_isFresh(_lastPopularFetchAt, _popularTtl) && _popularCache.isNotEmpty) {
      return _popularCache;
    }

    final stocks = <StockModel>[];
    for (final stock in popularStocks) {
      final result = await getQuote(stock['symbol']!, stock['name']!);
      if (result != null) stocks.add(result);
      await Future.delayed(const Duration(milliseconds: 350));
    }

    if (stocks.isNotEmpty) {
      _popularCache = stocks;
      _lastPopularFetchAt = DateTime.now();
      return stocks;
    }

    if (_popularCache.isNotEmpty) return _popularCache;

    final hardcoded = <StockModel>[];
    for (final stock in popularStocks) {
      final model = _hardcodedQuote(stock['symbol']!, stock['name']!);
      if (model != null) hardcoded.add(model);
    }
    if (hardcoded.isNotEmpty) {
      _popularCache = hardcoded;
      _lastPopularFetchAt = DateTime.now();
      return hardcoded;
    }

    return [];
  }

  Future<List<Map<String, String>>> searchStocks(String query) async {
    try {
      final uri = Uri.parse(
          '$_baseUrl?function=SYMBOL_SEARCH&keywords=$query&apikey=$_apiKey');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (_isRateLimitPayload(data)) {
          return [];
        }

        final bestMatches = data['bestMatches'] as List<dynamic>? ?? [];
        return bestMatches
            .take(8)
            .map((m) => {
                  'symbol': m['1. symbol'].toString(),
                  'name': m['2. name'].toString(),
                  'type': m['3. type'].toString(),
                  'region': m['4. region'].toString(),
                })
            .toList();
      }
    } catch (e) {
      print('Search error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getIntradayData(String symbol) async {
    if (_isFresh(_chartFetchedAt[symbol], _chartTtl) &&
        _chartCache.containsKey(symbol)) {
      return _chartCache[symbol]!;
    }

    try {
      final uri = Uri.parse(
          '$_baseUrl?function=TIME_SERIES_INTRADAY&symbol=$symbol&interval=5min&apikey=$_apiKey');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (_isRateLimitPayload(data)) {
          return _chartCache[symbol] ?? _hardcodedChart(symbol);
        }

        final series = data['Time Series (5min)'] as Map<String, dynamic>?;
        if (series != null && series.isNotEmpty) {
          final points = series.entries
              .take(60)
              .map((e) => {
                    'time': e.key,
                    'close': double.tryParse(e.value['4. close'] ?? '0') ?? 0,
                  })
              .toList()
              .reversed
              .toList();
          _chartCache[symbol] = points;
          _chartFetchedAt[symbol] = DateTime.now();
          return points;
        }
      }
    } catch (e) {
      print('Intraday error: $e');
    }

    try {
      final dailyUri = Uri.parse(
          '$_baseUrl?function=TIME_SERIES_DAILY&symbol=$symbol&apikey=$_apiKey');
      final dailyResponse = await http.get(dailyUri);
      if (dailyResponse.statusCode == 200) {
        final data = json.decode(dailyResponse.body) as Map<String, dynamic>;
        if (_isRateLimitPayload(data)) {
          return _chartCache[symbol] ?? _hardcodedChart(symbol);
        }

        final series = data['Time Series (Daily)'] as Map<String, dynamic>?;
        if (series != null && series.isNotEmpty) {
          final points = series.entries
              .take(60)
              .map((e) => {
                    'time': e.key,
                    'close': double.tryParse(e.value['4. close'] ?? '0') ?? 0,
                  })
              .toList()
              .reversed
              .toList();
          _chartCache[symbol] = points;
          _chartFetchedAt[symbol] = DateTime.now();
          return points;
        }
      }
    } catch (e) {
      print('Daily chart fallback error: $e');
    }

    return _chartCache[symbol] ?? _hardcodedChart(symbol);
  }
}
