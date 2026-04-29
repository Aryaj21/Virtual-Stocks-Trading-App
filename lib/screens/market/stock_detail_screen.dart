import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../models/stock_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loader.dart';

class StockDetailScreen extends ConsumerStatefulWidget {
  final StockModel? stock;
  final String? symbol;
  final String? stockName;
  final String userId;

  const StockDetailScreen({
    super.key,
    this.stock,
    this.symbol,
    this.stockName,
    required this.userId,
  });

  @override
  ConsumerState<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends ConsumerState<StockDetailScreen> {
  int _quantity = 1;
  bool _isBuying = true;
  bool _isTrading = false;

  String get _symbol => widget.stock?.symbol ?? widget.symbol ?? '';
  String get _name => widget.stock?.name ?? widget.stockName ?? '';

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final userAsync = ref.watch(currentUserProvider(widget.userId));
    final holdingsAsync = ref.watch(holdingsProvider(widget.userId));

    // If stock passed directly, use it; otherwise fetch
    final stockAsync = widget.stock != null
        ? AsyncValue.data(widget.stock!)
        : ref.watch(stockQuoteProvider({'symbol': _symbol, 'name': _name}));

    final chartAsync = ref.watch(intradayDataProvider(_symbol));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(_symbol,
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(
                  stockQuoteProvider({'symbol': _symbol, 'name': _name}));
              ref.invalidate(intradayDataProvider(_symbol));
            },
          ),
        ],
      ),
      body: stockAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppTheme.lossRed))),
        data: (stock) {
          if (stock == null) {
            return Center(
              child: Text('No data available for $_symbol',
                  style: GoogleFonts.inter(color: AppTheme.textSecondary)),
            );
          }

          final color =
              stock.isPositive ? AppTheme.gainGreen : AppTheme.lossRed;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stock name & price
                Text(stock.name,
                    style: GoogleFonts.inter(
                        color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatCurrency.format(stock.price),
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                        style: GoogleFonts.spaceGrotesk(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${stock.isPositive ? '+' : ''}${formatCurrency.format(stock.change)} today',
                  style: GoogleFonts.inter(color: color, fontSize: 13),
                ),

                const SizedBox(height: 24),

                // Chart
                Container(
                  height: 200,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: chartAsync.when(
                    loading: () => const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.primary, strokeWidth: 2)),
                    error: (_, __) => Center(
                      child: Text('Chart unavailable',
                          style: GoogleFonts.inter(
                              color: AppTheme.textSecondary, fontSize: 13)),
                    ),
                    data: (data) {
                      if (data.isEmpty) {
                        return Center(
                          child: Text('No chart data',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary)),
                        );
                      }
                      final spots = data
                          .asMap()
                          .entries
                          .map((e) => FlSpot(
                              e.key.toDouble(), (e.value['close'] as double)))
                          .toList();
                      final minY =
                          spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
                      final maxY =
                          spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

                      return LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              tooltipBgColor: AppTheme.surface,
                              getTooltipItems: (spots) => spots
                                  .map((s) => LineTooltipItem(
                                        formatCurrency.format(s.y),
                                        GoogleFonts.spaceGrotesk(
                                            color: color,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600),
                                      ))
                                  .toList(),
                            ),
                          ),
                          minY: minY * 0.999,
                          maxY: maxY * 1.001,
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: color,
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: color.withOpacity(0.08),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Stats row
                Row(
                  children: [
                    _statBox('Open', formatCurrency.format(stock.open)),
                    const SizedBox(width: 8),
                    _statBox('High', formatCurrency.format(stock.high)),
                    const SizedBox(width: 8),
                    _statBox('Low', formatCurrency.format(stock.low)),
                    const SizedBox(width: 8),
                    _statBox('Prev Close',
                        formatCurrency.format(stock.previousClose)),
                  ],
                ),

                const SizedBox(height: 24),

                // Holdings info
                holdingsAsync.when(
                  data: (holdings) {
                    final holding = holdings
                        .where((h) => h.symbol == stock.symbol)
                        .firstOrNull;
                    if (holding != null) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your Holdings',
                                style: GoogleFonts.spaceGrotesk(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _holdingRow('Shares', '${holding.quantity}'),
                                _holdingRow('Avg Price',
                                    formatCurrency.format(holding.avgBuyPrice)),
                                _holdingRow(
                                  'P&L',
                                  '${holding.isProfit ? '+' : ''}${formatCurrency.format(holding.profitLoss)}',
                                  color: holding.isProfit
                                      ? AppTheme.gainGreen
                                      : AppTheme.lossRed,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),

                // Buy/Sell toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      _toggleBtn('Buy', true, AppTheme.gainGreen),
                      _toggleBtn('Sell', false, AppTheme.lossRed),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Quantity selector
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Quantity',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary, fontSize: 14)),
                          Row(
                            children: [
                              _qtyBtn(
                                  Icons.remove_rounded,
                                  () => setState(() => _quantity =
                                      (_quantity - 1).clamp(1, 9999))),
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('$_quantity',
                                    style: GoogleFonts.spaceGrotesk(
                                        color: AppTheme.textPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700)),
                              ),
                              _qtyBtn(
                                  Icons.add_rounded,
                                  () => setState(() => _quantity =
                                      (_quantity + 1).clamp(1, 9999))),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Amount',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary, fontSize: 14)),
                          Text(
                            formatCurrency.format(stock.price * _quantity),
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Action button
                userAsync.when(
                  data: (u) => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isBuying ? AppTheme.gainGreen : AppTheme.lossRed,
                      foregroundColor: Colors.white,
                    ),
                    onPressed:
                        _isTrading ? null : () => _executeTrade(stock, u),
                    child: _isTrading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(
                            '${_isBuying ? 'Buy' : 'Sell'} $_quantity ${stock.symbol}',
                            style: GoogleFonts.spaceGrotesk(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                  ),
                  loading: () => const ShimmerLoader(height: 52),
                  error: (_, __) => const SizedBox(),
                ),

                const SizedBox(height: 8),
                Center(
                  child: Text('Virtual trading only — no real money involved',
                      style: GoogleFonts.inter(
                          color: AppTheme.textSecondary, fontSize: 11)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _executeTrade(StockModel stock, dynamic user) async {
    if (user == null) return;
    setState(() => _isTrading = true);
    try {
      final portfolioService = ref.read(portfolioServiceProvider);
      if (_isBuying) {
        final userData =
            await ref.read(authServiceProvider).getUserData(user.uid);
        await portfolioService.buyStock(
          uid: user.uid,
          stock: stock,
          quantity: _quantity,
          currentBalance: userData?.virtualBalance ?? 0,
        );
      } else {
        final holdings = await ref
            .read(portfolioServiceProvider)
            .holdingsStream(user.uid)
            .first;
        final holding =
            holdings.where((h) => h.symbol == stock.symbol).firstOrNull;
        final userData =
            await ref.read(authServiceProvider).getUserData(user.uid);
        await portfolioService.sellStock(
          uid: user.uid,
          stock: stock,
          quantity: _quantity,
          currentBalance: userData?.virtualBalance ?? 0,
          ownedQuantity: holding?.quantity ?? 0,
        );
      }
      ref.invalidate(holdingsProvider(user.uid));
      ref.invalidate(currentUserProvider(user.uid));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            '${_isBuying ? 'Bought' : 'Sold'} $_quantity × ${stock.symbol} successfully!',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: _isBuying ? AppTheme.gainGreen : AppTheme.lossRed,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('Error: $e', style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: AppTheme.lossRed,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    } finally {
      if (mounted) setState(() => _isTrading = false);
    }
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.inter(
                    color: AppTheme.textSecondary, fontSize: 10)),
            const SizedBox(height: 4),
            Text(value,
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _holdingRow(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(label,
            style:
                GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.spaceGrotesk(
                color: color ?? AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _toggleBtn(String label, bool isBuy, Color activeColor) {
    final isActive = _isBuying == isBuy;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isBuying = isBuy),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color:
                isActive ? activeColor.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: activeColor.withOpacity(0.4))
                : null,
          ),
          child: Center(
            child: Text(label,
                style: GoogleFonts.spaceGrotesk(
                    color: isActive ? activeColor : AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(icon, color: AppTheme.textPrimary, size: 18),
      ),
    );
  }
}
