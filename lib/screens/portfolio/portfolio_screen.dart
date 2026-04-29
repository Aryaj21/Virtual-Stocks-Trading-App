import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loader.dart';
import '../market/stock_detail_screen.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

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
          body: Center(child: Text('Error'))),
      data: (user) {
        if (user == null) return const SizedBox();
        final holdingsAsync = ref.watch(holdingsProvider(user.uid));
        final transactionsAsync = ref.watch(transactionsProvider(user.uid));
        final userAsync = ref.watch(currentUserProvider(user.uid));

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Text('Portfolio',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w700)),
                  ),
                ),

                // Summary card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: holdingsAsync.when(
                      data: (holdings) {
                        final totalInvested = holdings.fold<double>(0, (s, h) => s + h.investedValue);
                        final totalCurrent = holdings.fold<double>(0, (s, h) => s + h.currentValue);
                        final totalPnL = totalCurrent - totalInvested;
                        final pnlPercent = totalInvested != 0 ? (totalPnL / totalInvested) * 100 : 0.0;
                        final isProfit = totalPnL >= 0;

                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _summaryItem('Invested',
                                      formatCurrency.format(totalInvested),
                                      AppTheme.textSecondary),
                                  _summaryItem('Current Value',
                                      formatCurrency.format(totalCurrent),
                                      AppTheme.primary),
                                  _summaryItem(
                                    'Total P&L',
                                    '${isProfit ? '+' : ''}${formatCurrency.format(totalPnL)}',
                                    isProfit ? AppTheme.gainGreen : AppTheme.lossRed,
                                  ),
                                ],
                              ),
                              if (totalInvested > 0) ...[
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: (totalCurrent / (totalInvested + totalCurrent)).clamp(0, 1),
                                          backgroundColor: AppTheme.lossRed.withOpacity(0.2),
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            isProfit ? AppTheme.gainGreen : AppTheme.lossRed),
                                          minHeight: 6,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${isProfit ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%',
                                      style: GoogleFonts.spaceGrotesk(
                                          color: isProfit ? AppTheme.gainGreen : AppTheme.lossRed,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                      loading: () => const ShimmerLoader(height: 100),
                      error: (_, __) => const SizedBox(),
                    ),
                  ),
                ),

                // Holdings
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Text('Holdings',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                ),

                holdingsAsync.when(
                  data: (holdings) {
                    if (holdings.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              const Icon(Icons.account_balance_wallet_outlined,
                                  color: AppTheme.textSecondary, size: 48),
                              const SizedBox(height: 12),
                              Text('No holdings yet',
                                  style: GoogleFonts.spaceGrotesk(
                                      color: AppTheme.textSecondary,
                                      fontSize: 16)),
                              const SizedBox(height: 6),
                              Text('Go to Market to buy your first stock',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final h = holdings[i];
                          final isProfit = h.isProfit;
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StockDetailScreen(
                                    symbol: h.symbol,
                                    stockName: h.name,
                                    userId: user.uid,
                                  ),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isProfit
                                              ? [AppTheme.gainGreen.withOpacity(0.2), AppTheme.gainGreen.withOpacity(0.05)]
                                              : [AppTheme.lossRed.withOpacity(0.2), AppTheme.lossRed.withOpacity(0.05)],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          h.symbol.substring(0, h.symbol.length.clamp(0, 2)),
                                          style: GoogleFonts.spaceGrotesk(
                                              color: isProfit ? AppTheme.gainGreen : AppTheme.lossRed,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(h.symbol,
                                              style: GoogleFonts.spaceGrotesk(
                                                  color: AppTheme.textPrimary,
                                                  fontWeight: FontWeight.w600)),
                                          Text('${h.quantity} shares · Avg ${formatCurrency.format(h.avgBuyPrice)}',
                                              style: GoogleFonts.inter(
                                                  color: AppTheme.textSecondary,
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(formatCurrency.format(h.currentValue),
                                            style: GoogleFonts.spaceGrotesk(
                                                color: AppTheme.textPrimary,
                                                fontWeight: FontWeight.w600)),
                                        Text(
                                          '${isProfit ? '+' : ''}${h.profitLossPercent.toStringAsFixed(2)}%',
                                          style: GoogleFonts.inter(
                                              color: isProfit ? AppTheme.gainGreen : AppTheme.lossRed,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: holdings.length,
                      ),
                    );
                  },
                  loading: () => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                          padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: ShimmerLoader(height: 72)),
                      childCount: 4,
                    ),
                  ),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
                ),

                // Transactions
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Text('Recent Transactions',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                ),

                transactionsAsync.when(
                  data: (txns) {
                    if (txns.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text('No transactions yet',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary, fontSize: 14)),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final tx = txns[i];
                          final isBuy = tx.type.name == 'buy';
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isBuy
                                          ? AppTheme.gainGreen.withOpacity(0.12)
                                          : AppTheme.lossRed.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      isBuy ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                      color: isBuy ? AppTheme.gainGreen : AppTheme.lossRed,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${isBuy ? 'Bought' : 'Sold'} ${tx.symbol}',
                                            style: GoogleFonts.spaceGrotesk(
                                                color: AppTheme.textPrimary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600)),
                                        Text(
                                          '${tx.quantity} shares · ${DateFormat('dd MMM, hh:mm a').format(tx.timestamp)}',
                                          style: GoogleFonts.inter(
                                              color: AppTheme.textSecondary,
                                              fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${isBuy ? '-' : '+'}${formatCurrency.format(tx.totalAmount)}',
                                    style: GoogleFonts.spaceGrotesk(
                                        color: isBuy ? AppTheme.lossRed : AppTheme.gainGreen,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: txns.length,
                      ),
                    );
                  },
                  loading: () => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                          padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: ShimmerLoader(height: 60)),
                      childCount: 3,
                    ),
                  ),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                color: AppTheme.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.spaceGrotesk(
                color: valueColor,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
