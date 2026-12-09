import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_chip.dart';
import '../../core/widgets/fin_grow_backdrop.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key, this.isEmbedded = false});

  final bool isEmbedded;

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final _searchController = TextEditingController();
  String _selectedType = 'All';
  String _selectedPeriod = 'All time';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(vaultSessionProvider);
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final currency = ref.watch(preferencesStreamProvider).value?.currency ?? 'INR';
    final accounts =
        ref.watch(accountsStreamProvider).value ?? const <Account>[];
    final accountNames = {
      for (final account in accounts) account.id: account.name,
    };

    final content = transactionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ActivityMessage(
        icon: Icons.sync_problem_rounded,
        title: 'Activity could not load',
        message: 'Your local ledger is still safe. Reopen this screen to try again.',
      ),
      data: (transactions) {
              final now = DateTime.now();
              final cutoff = switch (_selectedPeriod) {
                '30 days' => now.subtract(const Duration(days: 30)),
                '90 days' => now.subtract(const Duration(days: 90)),
                _ => null,
              };
              final search = _searchController.text.trim().toLowerCase();
              final filtered = transactions.where((transaction) {
                if (_selectedType == 'Expense' && transaction.type != 'expense') {
                  return false;
                }
                if (_selectedType == 'Income' && transaction.type != 'income') {
                  return false;
                }
                if (_selectedType == 'Transfer' &&
                    transaction.type != 'transfer') {
                  return false;
                }
                if (cutoff != null && transaction.occurredAt.isBefore(cutoff)) {
                  return false;
                }
                if (search.isEmpty) return true;
                final accountName = accountNames[transaction.accountId] ?? '';
                final searchable = [
                  transaction.merchant ?? '',
                  transaction.category,
                  transaction.notes ?? '',
                  accountName,
                  transaction.source,
                ].join(' ').toLowerCase();
                return searchable.contains(search);
              }).toList()
                ..sort((a, b) {
                  final byAdded = b.createdAt.compareTo(a.createdAt);
                  return byAdded != 0 ? byAdded : b.occurredAt.compareTo(a.occurredAt);
                });
              final expenseTotal = filtered
                  .where((transaction) => transaction.type == 'expense')
                  .fold<int>(
                    0,
                    (total, transaction) => total + transaction.amountMinor,
                  );
              final incomeTotal = filtered
                  .where((transaction) => transaction.type == 'income')
                  .fold<int>(
                    0,
                    (total, transaction) => total + transaction.amountMinor,
                  );

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  _ActivitySummary(
                    income: Money(incomeTotal, currency: currency),
                    spending: Money(expenseTotal, currency: currency),
                    count: filtered.length,
                    hideAmount: session.isPrivacyMaskActive,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search merchant, category or account',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                      filled: true,
                      fillColor: FinGrowPalette.of(context).surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: FinGrowPalette.of(context).border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: FinGrowPalette.of(context).border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: FinGrowPalette.of(context).primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final type in const [
                          'All',
                          'Expense',
                          'Income',
                          'Transfer',
                        ]) ...[
                          FinGrowChip(
                            label: type,
                            isSelected: _selectedType == type,
                            onTap: () => setState(() => _selectedType = type),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final period in const [
                          'All time',
                          '30 days',
                          '90 days',
                        ]) ...[
                          ChoiceChip(
                            label: Text(period),
                            selected: _selectedPeriod == period,
                            onSelected: (_) =>
                                setState(() => _selectedPeriod = period),
                            selectedColor: FinGrowColors.surfaceSecondary,
                            labelStyle: FinGrowTypography.labelSmall.copyWith(
                              color: _selectedPeriod == period
                                  ? FinGrowColors.primaryRoyalBlue
                                  : FinGrowColors.textSecondary,
                            ),
                            side: BorderSide(color: FinGrowColors.border),
                            shape: const StadiumBorder(),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (filtered.isEmpty)
                    _ActivityMessage(
                      icon: transactions.isEmpty
                          ? Icons.receipt_long_outlined
                          : Icons.search_off_rounded,
                      title: transactions.isEmpty
                          ? 'Your activity starts here'
                          : 'No matching activity',
                      message: transactions.isEmpty
                          ? 'Add an income or expense and your private ledger will appear here.'
                          : 'Try a different search, time range or transaction type.',
                    )
                  else
                    ..._groupByDay(filtered).entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(2, 4, 2, 9),
                              child: Text(
                                _dateLabel(entry.key, now),
                                style: FinGrowTypography.labelMedium.copyWith(
                                  color: FinGrowColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            FinGrowCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Column(
                                children: [
                                  for (
                                    var index = 0;
                                    index < entry.value.length;
                                    index++
                                  ) ...[
                                    if (index > 0) const Divider(height: 1),
                                    _ActivityRow(
                                      transaction: entry.value[index],
                                      accountName:
                                          accountNames[entry
                                              .value[index]
                                              .accountId] ??
                                          'Account',
                                      hideAmount: session.isPrivacyMaskActive,
                                      onTap: () => _showDetails(
                                        context,
                                        entry.value[index],
                                        accountNames[entry
                                                .value[index]
                                                .accountId] ??
                                            'Account',
                                        session.isPrivacyMaskActive,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              );
            },
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: FinGrowPalette.of(context).background,
      appBar: AppBar(title: const Text('Activity')),
      body: FinGrowBackdrop(
        style: FinGrowBackdropStyle.activity,
        child: SafeArea(child: content),
      ),
    );
  }

  Map<DateTime, List<Transaction>> _groupByDay(List<Transaction> transactions) {
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in transactions) {
      final date = transaction.occurredAt;
      final day = DateTime(date.year, date.month, date.day);
      (groups[day] ??= []).add(transaction);
    }
    return groups;
  }

  String _dateLabel(DateTime day, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[day.month - 1]} ${day.day}, ${day.year}';
  }

  void _showDetails(
    BuildContext context,
    Transaction transaction,
    String accountName,
    bool hideAmount,
  ) {
    final color = transaction.type == 'income'
        ? FinGrowColors.success
        : transaction.type == 'expense'
        ? FinGrowColors.danger
        : FinGrowColors.primaryRoyalBlue;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FinGrowColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FinGrowColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                transaction.merchant ?? transaction.category,
                style: FinGrowTypography.headingLarge,
              ),
              const SizedBox(height: 6),
              Text(
                MoneyFormatter.format(
                  Money(transaction.amountMinor),
                  hideAmount: hideAmount,
                  includeSign: transaction.type == 'income',
                ),
                style: FinGrowTypography.financialLarge.copyWith(
                  color: color,
                  fontSize: 30,
                ),
              ),
              const SizedBox(height: 20),
              _DetailLine(label: 'Type', value: _titleCase(transaction.type)),
              _DetailLine(label: 'Category', value: transaction.category),
              _DetailLine(label: 'Account', value: accountName),
              _DetailLine(
                label: 'Date',
                value: _dateTimeLabel(transaction.occurredAt),
              ),
              _DetailLine(
                label: 'Added via',
                value: _titleCase(transaction.source),
              ),
              if ((transaction.notes ?? '').trim().isNotEmpty)
                _DetailLine(label: 'Note', value: transaction.notes!),
            ],
          ),
        ),
      ),
    );
  }

  String _dateTimeLabel(DateTime date) =>
      '${date.day}/${date.month}/${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  String _titleCase(String value) => value
      .split(RegExp(r'[_\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

class _ActivitySummary extends StatelessWidget {
  const _ActivitySummary({
    required this.income,
    required this.spending,
    required this.count,
    required this.hideAmount,
  });

  final Money income;
  final Money spending;
  final int count;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: FinGrowColors.primaryNavy,
        boxShadow: [
          BoxShadow(
            color: FinGrowColors.primaryRoyalBlue.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR LEDGER',
            style: FinGrowTypography.labelSmall.copyWith(
              color: Colors.white70,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$count transaction${count == 1 ? '' : 's'}',
            style: FinGrowTypography.headingLarge.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryValue(
                  label: 'MONEY IN',
                  value: income,
                  color: const Color(0xFF8FF0C8),
                  hideAmount: hideAmount,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryValue(
                  label: 'SPENT',
                  value: spending,
                  color: const Color(0xFFFFC0C4),
                  hideAmount: hideAmount,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    required this.color,
    required this.hideAmount,
  });
  final String label;
  final Money value;
  final Color color;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: FinGrowTypography.labelSmall.copyWith(color: Colors.white70),
      ),
      const SizedBox(height: 3),
      Text(
        MoneyFormatter.format(value, hideAmount: hideAmount),
        style: FinGrowTypography.financialMedium.copyWith(color: color),
      ),
    ],
  );
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.transaction,
    required this.accountName,
    required this.hideAmount,
    required this.onTap,
  });

  final Transaction transaction;
  final String accountName;
  final bool hideAmount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final isTransfer = transaction.type == 'transfer';
    final color = isIncome
        ? FinGrowColors.success
        : isTransfer
        ? FinGrowColors.primaryRoyalBlue
        : FinGrowColors.danger;
    final icon = isIncome
        ? Icons.south_west_rounded
        : isTransfer
        ? Icons.swap_horiz_rounded
        : _iconForCategory(transaction.category);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.merchant ?? transaction.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinGrowTypography.labelLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$accountName  ·  ${transaction.category}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinGrowTypography.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              MoneyFormatter.format(
                Money(transaction.amountMinor),
                hideAmount: hideAmount,
                includeSign: isIncome,
              ),
              style: FinGrowTypography.labelLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('food') || normalized.contains('dining')) {
      return Icons.restaurant_rounded;
    }
    if (normalized.contains('travel') || normalized.contains('transport')) {
      return Icons.directions_car_rounded;
    }
    if (normalized.contains('shop')) return Icons.shopping_bag_outlined;
    if (normalized.contains('bill') || normalized.contains('utility')) {
      return Icons.receipt_long_outlined;
    }
    if (normalized.contains('health')) return Icons.favorite_border_rounded;
    return Icons.south_east_rounded;
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 94,
          child: Text(label, style: FinGrowTypography.bodySmall),
        ),
        Expanded(child: Text(value, style: FinGrowTypography.labelLarge)),
      ],
    ),
  );
}

class _ActivityMessage extends StatelessWidget {
  const _ActivityMessage({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 32),
    child: FinGrowCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 36, color: FinGrowColors.primaryRoyalBlue),
          const SizedBox(height: 12),
          Text(
            title,
            style: FinGrowTypography.headingSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: FinGrowTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
