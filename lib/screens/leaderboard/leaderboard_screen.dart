import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loader.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final formatCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Leaderboard',
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Ranked by portfolio value',
                        style: GoogleFonts.inter(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),

            leaderboardAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(60),
                        child: Text('No traders yet',
                            style: GoogleFonts.inter(
                                color: AppTheme.textSecondary)),
                      ),
                    ),
                  );
                }

                // Top 3 podium
                if (users.length >= 3) {
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        if (i == 0) return _buildPodium(users.take(3).toList(), formatCurrency);

                        final idx = i; // 1-indexed from position 4
                        final user = users[idx];
                        final currentUserId = authState.asData?.value?.uid;
                        final isMe = user.uid == currentUserId;

                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppTheme.primary.withOpacity(0.08)
                                  : AppTheme.cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isMe ? AppTheme.primary.withOpacity(0.4) : AppTheme.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    '#${idx + 1}',
                                    style: GoogleFonts.spaceGrotesk(
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                  ),
                                ),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [AppTheme.primary, AppTheme.accent],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                      style: GoogleFonts.spaceGrotesk(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(user.name,
                                              style: GoogleFonts.spaceGrotesk(
                                                  color: AppTheme.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14)),
                                          if (isMe) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primary.withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text('You',
                                                  style: GoogleFonts.inter(
                                                      color: AppTheme.primary,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w600)),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        _returnPercent(user.totalPortfolioValue),
                                        style: GoogleFonts.inter(
                                            color: user.totalPortfolioValue >= 1000000
                                                ? AppTheme.gainGreen
                                                : AppTheme.lossRed,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  formatCurrency.format(user.totalPortfolioValue),
                                  style: GoogleFonts.spaceGrotesk(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: users.length,
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final user = users[i];
                      return ListTile(
                        leading: Text('#${i + 1}',
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textSecondary)),
                        title: Text(user.name,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textPrimary)),
                        trailing: Text(
                          formatCurrency.format(user.totalPortfolioValue),
                          style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                    childCount: users.length,
                  ),
                );
              },
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: ShimmerLoader(height: 66)),
                  childCount: 8,
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text('Error loading leaderboard',
                        style: GoogleFonts.inter(
                            color: AppTheme.textSecondary)),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(List<dynamic> top3, NumberFormat fmt) {
    final medals = ['🥇', '🥈', '🥉'];
    final colors = [
      const Color(0xFFFFD700),
      const Color(0xFFC0C0C0),
      const Color(0xFFCD7F32),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2B4A), Color(0xFF0F1E38)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          _podiumItem(top3[1], 2, medals[1], colors[1], fmt, height: 70),
          // 1st place
          _podiumItem(top3[0], 1, medals[0], colors[0], fmt, height: 90),
          // 3rd place
          _podiumItem(top3[2], 3, medals[2], colors[2], fmt, height: 55),
        ],
      ),
    );
  }

  Widget _podiumItem(dynamic user, int rank, String medal, Color color,
      NumberFormat fmt, {required double height}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(medal, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Center(
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: GoogleFonts.spaceGrotesk(
                  color: color, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          user.name.split(' ').first,
          style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600),
        ),
        Text(
          fmt.format(user.totalPortfolioValue),
          style: GoogleFonts.inter(color: color, fontSize: 11),
        ),
        const SizedBox(height: 6),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
        ),
      ],
    );
  }

  String _returnPercent(double portfolioValue) {
    const startingBalance = 1000000.0;
    final pct = ((portfolioValue - startingBalance) / startingBalance) * 100;
    return '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}% return';
  }
}
