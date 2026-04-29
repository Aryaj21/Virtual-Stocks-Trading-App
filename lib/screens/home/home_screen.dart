import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stock_tile.dart';
import '../../widgets/shimmer_loader.dart';
import '../market/stock_detail_screen.dart';
import '../auth/login_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final formatCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return authState.when(
      loading: () => const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      ),
      error: (_, __) => const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(child: Text('Error loading user')),
      ),
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }

        final userAsync = ref.watch(currentUserProvider(user.uid));
        final holdingsAsync = ref.watch(holdingsProvider(user.uid));
        final popularStocksAsync = ref.watch(popularStocksProvider);

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppTheme.primary,
              backgroundColor: AppTheme.cardColor,
              onRefresh: () async {
                ref.invalidate(popularStocksProvider);
                ref.invalidate(currentUserProvider(user.uid));
              },
              child: CustomScrollView(
                slivers: [
                  // App Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          userAsync.when(
                            data: (u) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Good ${_greeting()}',
                                    style: GoogleFonts.inter(
                                        color: AppTheme.textSecondary,
                                        fontSize: 14)),
                                Text(u?.name.split(' ').first ?? 'Trader',
                                    style: GoogleFonts.spaceGrotesk(
                                        color: AppTheme.textPrimary,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            loading: () => const SizedBox(height: 44),
                            error: (_, __) => const SizedBox(),
                          ),
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.notifications_outlined,
                                      color: AppTheme.textSecondary),
                                  onPressed: () {},
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  await ref.read(authServiceProvider).signOut();
                                  if (context.mounted) {
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                          builder: (_) => const LoginScreen()),
                                      (_) => false,
                                    );
                                  }
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [AppTheme.primary, AppTheme.accent],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: userAsync.when(
                                    data: (u) => Center(
                                      child: Text(
                                        (u?.name.isNotEmpty ?? false)
                                            ? u!.name[0].toUpperCase()
                                            : 'T',
                                        style: GoogleFonts.spaceGrotesk(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16),
                                      ),
                                    ),
                                    loading: () => const SizedBox(),
                                    error: (_, __) => const SizedBox(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Balance Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: userAsync.when(
                        data: (u) => Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A2B4A), Color(0xFF0F1E38)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Virtual Portfolio Value',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.textSecondary, fontSize: 13)),
                              const SizedBox(height: 8),
                              Text(
                                formatCurrency.format(u?.totalPortfolioValue ?? 0),
                                style: GoogleFonts.spaceGrotesk(
                                    color: AppTheme.textPrimary,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  _balanceChip(
                                    'Available Cash',
                                    formatCurrency.format(u?.virtualBalance ?? 0),
                                    AppTheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  holdingsAsync.when(
                                    data: (holdings) {
                                      final invested = holdings.fold<double>(
                                          0, (sum, h) => sum + h.investedValue);
                                      return _balanceChip(
                                        'Invested',
                                        formatCurrency.format(invested),
                                        AppTheme.accent,
                                      );
                                    },
                                    loading: () => const SizedBox(),
                                    error: (_, __) => const SizedBox(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        loading: () => const ShimmerLoader(height: 150),
                        error: (_, __) => const SizedBox(),
                      ),
                    ),
                  ),

                  // Section Title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                      child: Row(
                        children: [
                          Text('Live Market Overview',
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),

                  // Stocks List
                  popularStocksAsync.when(
                    data: (stocks) {
                      if (stocks.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            child: Text(
                              'No live stocks available right now. Pull down to refresh.',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary, fontSize: 13),
                            ),
                          ),
                        );
                      }

                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 4),
                            child: StockTile(
                              stock: stocks[i],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StockDetailScreen(
                                    stock: stocks[i],
                                    userId: user.uid,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          childCount: stocks.length,
                        ),
                      );
                    },
                    loading: () => SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, __) => const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          child: ShimmerLoader(height: 72),
                        ),
                        childCount: 5,
                      ),
                    ),
                    error: (e, _) => SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('Could not load stocks: $e',
                            style: const TextStyle(color: AppTheme.textSecondary)),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _balanceChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.inter(
                    color: color.withOpacity(0.8), fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning,';
    if (hour < 17) return 'Afternoon,';
    return 'Evening,';
  }
}
