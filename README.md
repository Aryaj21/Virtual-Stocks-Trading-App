# TradeSimX 📈

A Virtual Stock Trading Simulator built with Flutter.

---

## 🚀 Setup Instructions

### 1. Firebase Setup
1. Go to https://console.firebase.google.com
2. Create a new project called **TradeSimX**
3. Add an **Android** app with package name `com.example.tradesimx`
4. Download `google-services.json` → place it in `/android/app/`
5. Add an **iOS** app → download `GoogleService-Info.plist` → place it in `/ios/Runner/`
6. Enable **Authentication** → Sign-in method → Email/Password
7. Enable **Firestore Database** → Start in test mode

### 2. Alpha Vantage API Key
1. Go to https://www.alphavantage.co/support/#api-key
2. Get a FREE API key (500 calls/day, 5 calls/min)
3. Open `lib/services/stock_service.dart`
4. Replace `YOUR_ALPHA_VANTAGE_API_KEY` with your key

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Run the App
```bash
flutter run
```

---

## 📦 Dependencies

| Package | Purpose |
|--------|---------|
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Email/password authentication |
| `cloud_firestore` | Database for portfolio & leaderboard |
| `flutter_riverpod` | State management |
| `http` | API calls to Alpha Vantage |
| `fl_chart` | Stock price charts |
| `google_fonts` | Typography (Space Grotesk + Inter) |
| `shimmer` | Loading skeletons |
| `intl` | Currency formatting (₹) |
| `shared_preferences` | Local storage |
| `fluttertoast` | Toast notifications |

---

## 🗂️ Project Structure

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart         # Dark financial theme
├── models/
│   ├── user_model.dart
│   ├── stock_model.dart
│   ├── holding_model.dart
│   └── transaction_model.dart
├── services/
│   ├── auth_service.dart       # Firebase Auth
│   ├── stock_service.dart      # Alpha Vantage API
│   ├── portfolio_service.dart  # Buy/Sell logic
│   └── leaderboard_service.dart
├── providers/
│   └── app_providers.dart      # Riverpod providers
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   ├── main_nav_screen.dart
│   │   └── home_screen.dart
│   ├── market/
│   │   ├── market_screen.dart
│   │   └── stock_detail_screen.dart
│   ├── portfolio/
│   │   └── portfolio_screen.dart
│   └── leaderboard/
│       └── leaderboard_screen.dart
└── widgets/
    ├── stock_tile.dart
    └── shimmer_loader.dart
```

---

## 🔥 Features
- ✅ Email/Password Authentication (Firebase)
- ✅ ₹10,00,000 Virtual Starting Balance
- ✅ Live Stock Prices (Alpha Vantage API)
- ✅ Search Stocks by Name or Ticker
- ✅ Buy & Sell with Virtual Money
- ✅ Portfolio Tracking with P&L
- ✅ Transaction History
- ✅ Leaderboard (ranked by portfolio value)
- ✅ Intraday Price Charts (fl_chart)
- ✅ Dark Financial Theme

---

## ⚠️ Notes
- Alpha Vantage free tier: 5 API calls/minute, 500/day
- Indian stocks use `.BSE` suffix (e.g., `RELIANCE.BSE`)
- This is a **virtual simulator** — no real money involved

---

*Built with Flutter 3.x · Firebase · Riverpod · Alpha Vantage*
"# Virtual-Stocks-Trading-App" 
"# Virtual-Stocks-Trading-App" 
"# Virtual-Stocks-Trading-App" 
"# Virtual-Stocks-Trading-App" 
"# Virtual-Stocks-Trading-App" 
"# Virtual-Stocks-Trading-App" 
