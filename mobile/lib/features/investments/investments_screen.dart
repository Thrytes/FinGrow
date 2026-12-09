import 'dart:math' as math;

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart'
    show
        InvestmentHolding,
        InvestmentHoldingsCompanion,
        InvestmentTransaction,
        InvestmentTransactionsCompanion,
        ValuationSnapshotsCompanion;
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/sync/vault_sync_service.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/desktop_atmosphere.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_card.dart';

const _assetTypes = <String>[
  'Stock',
  'Mutual fund',
  'ETF',
  'Gold',
  'Silver',
  'Crypto',
  'REIT',
  'Bond',
  'Cash',
];

String _typeKey(String type) =>
    type.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

String _typeLabel(String type, {String? goldPurity}) {
  if (_typeKey(type) == 'gold' && (goldPurity ?? '').isNotEmpty) {
    return 'GOLD ${goldPurity!.toUpperCase()}';
  }
  if (_typeKey(type) == 'mutualfund') return 'MUTUAL';
  return type.toUpperCase();
}

IconData _typeIcon(String type) {
  switch (_typeKey(type)) {
    case 'stock':
    case 'etf':
      return Icons.show_chart_rounded;
    case 'mutualfund':
      return Icons.pie_chart_outline_rounded;
    case 'gold':
    case 'silver':
      return Icons.workspace_premium_outlined;
    case 'crypto':
      return Icons.currency_bitcoin_rounded;
    case 'reit':
      return Icons.apartment_rounded;
    case 'bond':
      return Icons.receipt_long_outlined;
    case 'cash':
      return Icons.savings_outlined;
    default:
      return Icons.inventory_2_outlined;
  }
}

bool _inSection(String type, String section) {
  final key = _typeKey(type);
  return switch (section) {
    'equity' => key == 'stock' || key == 'etf',
    'mf' => key == 'mutualfund',
    'metals' => key == 'gold' || key == 'silver',
    'alt' => key == 'crypto' || key == 'reit',
    'bond' => key == 'bond' || key == 'cash',
    _ => true,
  };
}

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsState();
}

class _InvestmentsState extends ConsumerState<InvestmentsScreen> {
  String _section = 'all';
  String _query = '';
  bool _showHidden = false;
  bool? _maskOverride;
  bool _refreshing = false;
  bool _importing = false;
  Map<String, dynamic>? _metals;

  static const _pickerChannel = MethodChannel(
    'com.fingrow.app/notification_service',
  );

  Future<void> _importCasOrBroker(String profileId) async {
    if (_importing) return;
    setState(() => _importing = true);
    try {
      final creds = await BackendSyncCredentials.read();
      if (creds == null) {
        throw StateError('Sign in online to import CAS or broker statements.');
      }
      final picked = await _pickerChannel.invokeMapMethod<String, dynamic>(
        'pickDocument',
      );
      if (picked == null) return;
      final fileName = picked['name']?.toString() ?? 'statement.pdf';
      final mimeType = picked['mimeType']?.toString() ?? 'application/pdf';
      final bytes = picked['bytes'] as Uint8List?;
      if (bytes == null || bytes.isEmpty) return;

      final res = await FinGrowBackendClient.importInvestmentReport(
        token: creds.accessToken,
        fileName: fileName,
        mimeType: mimeType,
        reportType: fileName.toLowerCase().contains('cas') ? 'cas' : 'broker',
        bytes: bytes,
      );
      final db = ref.read(databaseProvider);
      final rawHoldings = (res['holdings'] as List? ?? const [])
          .whereType<Map>();
      final rawTxs = (res['transactions'] as List? ?? const [])
          .whereType<Map>();
      var count = 0;

      for (final h in rawHoldings) {
        final symbol = (h['symbol'] ?? '').toString().trim().toUpperCase();
        final qty = (h['quantity'] as num?)?.toDouble() ?? 0;
        final avgMinor = (h['avgPriceMinor'] as num?)?.round() ?? 0;
        if (symbol.isEmpty || qty <= 0 || avgMinor <= 0) continue;
        final curMinor = (h['currentPriceMinor'] as num?)?.round();
        await db
            .into(db.investmentHoldings)
            .insertOnConflictUpdate(
              InvestmentHoldingsCompanion.insert(
                id: const Uuid().v4(),
                profileId: profileId,
                symbol: symbol,
                name: drift.Value((h['name'] ?? symbol).toString()),
                assetType: (h['assetType'] ?? 'Stock').toString(),
                exchange: drift.Value((h['exchange'] ?? 'NSE').toString()),
                currency: drift.Value((h['currency'] ?? 'INR').toString()),
                quantity: qty,
                averagePriceMinor: avgMinor,
                currentPriceMinor: curMinor != null && curMinor > 0
                    ? curMinor
                    : avgMinor,
                folioNumber: drift.Value(h['folioNumber']?.toString()),
                schemeCode: drift.Value(h['schemeCode']?.toString()),
                priceSource: const drift.Value('report-import'),
                purchaseDate: drift.Value(
                  DateTime.tryParse(h['purchaseDate']?.toString() ?? ''),
                ),
                updatedAt: drift.Value(DateTime.now()),
              ),
            );
        count++;
      }

      for (final tx in rawTxs) {
        final symbol = (tx['symbol'] ?? '').toString().trim().toUpperCase();
        final qty = (tx['quantity'] as num?)?.toDouble() ?? 0;
        final priceMinor = (tx['priceMinor'] as num?)?.round() ?? 0;
        if (symbol.isEmpty || qty <= 0 || priceMinor <= 0) continue;
        final occurredAt =
            DateTime.tryParse(tx['occurredAt']?.toString() ?? '') ??
            DateTime.now();
        await db
            .into(db.investmentTransactions)
            .insert(
              InvestmentTransactionsCompanion.insert(
                id: const Uuid().v4(),
                profileId: profileId,
                symbol: symbol,
                assetType: (tx['assetType'] ?? 'Stock').toString(),
                action: (tx['action'] ?? 'buy').toString(),
                quantity: qty,
                priceMinor: priceMinor,
                currency: drift.Value(tx['currency']?.toString()),
                occurredAt: occurredAt,
                source: const drift.Value('cas-import'),
              ),
            );
        count++;
      }

      if (mounted) {
        _toast('Imported $count holdings/transactions from $fileName.');
      }
    } catch (e) {
      if (mounted) {
        _toast(
          'Report import failed: ${e is StateError ? e.message : e}',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _refreshQuotes(List<InvestmentHolding> rows) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final creds = await BackendSyncCredentials.read();
      final res = await FinGrowBackendClient.fetchMarketQuotes(
        token: creds?.accessToken,
        instruments: rows
            .map((h) => {'symbol': h.symbol, 'assetType': h.assetType})
            .toList(),
      );
      if (res['metals'] is Map) {
        _metals = Map<String, dynamic>.from(res['metals'] as Map);
      }
      final quotes = res['quotes'];
      if (quotes is Map) {
        final db = ref.read(databaseProvider);
        for (final h in rows) {
          final q = quotes[h.symbol];
          if (q is Map && q['priceMinor'] is num) {
            final nextPrice = (q['priceMinor'] as num).round();
            if (nextPrice > 0) {
              await (db.update(
                db.investmentHoldings,
              )..where((t) => t.id.equals(h.id))).write(
                InvestmentHoldingsCompanion(
                  currentPriceMinor: drift.Value(nextPrice),
                  priceSource: const drift.Value('backend-live'),
                  updatedAt: drift.Value(DateTime.now()),
                ),
              );
            }
          }
        }
      }
      if (mounted) _toast('Live market quotes updated.');
    } catch (e) {
      if (mounted) _toast('Quote refresh failed: $e', error: true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _deleteHolding(InvestmentHolding holding) async {
    final db = ref.read(databaseProvider);
    await (db.delete(
      db.investmentHoldings,
    )..where((t) => t.id.equals(holding.id))).go();
    await VaultSyncService.recordTombstone(
      db,
      profileId: holding.profileId,
      collectionName: 'investments',
      recordId: holding.id,
    );
  }

  Future<void> _toggleHidden(InvestmentHolding holding) async {
    final db = ref.read(databaseProvider);
    await (db.update(
      db.investmentHoldings,
    )..where((t) => t.id.equals(holding.id))).write(
      InvestmentHoldingsCompanion(
        hidden: drift.Value(!holding.hidden),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );
  }

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? FinGrowPalette.of(context).danger : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final holdingsAsync = ref.watch(investmentHoldingsProvider);
    final txAsync = ref.watch(investmentTransactionsProvider);
    final globalPrivate = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final private = _maskOverride ?? globalPrivate;
    final profile = ref.watch(activeProfileIdProvider);

    String amount(int minor, {String currency = 'INR'}) =>
        MoneyFormatter.formatMinor(
          minor,
          currency: currency,
          hideAmount: private,
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Investments'),
        actions: [
          IconButton(
            tooltip: private ? 'Show values' : 'Hide all values',
            onPressed: () => setState(() => _maskOverride = !private),
            icon: Icon(
              private
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Import CAS / Broker Report',
            onPressed: _importing || profile == null
                ? null
                : () => _importCasOrBroker(profile),
            icon: _importing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_rounded),
          ),
        ],
      ),
      body: DesktopAtmosphere(
        child: holdingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Could not load this portfolio.')),
          data: (holdings) {
            final transactions =
                txAsync.value ?? const <InvestmentTransaction>[];
            final visible = holdings.where((h) => !h.hidden).toList();
            var invested = 0;
            var current = 0;
            var sipCount = 0;
            final sectionValue = <String, int>{
              'equity': 0,
              'mf': 0,
              'metals': 0,
              'alt': 0,
              'bond': 0,
            };
            for (final h in visible) {
              final inv = (h.quantity * h.averagePriceMinor).round();
              final cur = (h.quantity * h.currentPriceMinor).round();
              invested += inv;
              current += cur;
              if ((h.sipAmountMinor ?? 0) > 0 || h.investmentMode == 'sip') {
                sipCount++;
              }
              for (final key in sectionValue.keys) {
                if (_inSection(h.assetType, key)) {
                  sectionValue[key] = sectionValue[key]! + cur;
                }
              }
            }
            final pnl = current - invested;
            final pnlPct = invested > 0
                ? (pnl / invested * 100).toStringAsFixed(2)
                : '0.00';
            final hiddenCount = holdings.where((h) => h.hidden).length;

            final query = _query.trim().toLowerCase();
            final filtered = holdings.where((h) {
              if (!_showHidden && h.hidden) return false;
              if (!_inSection(h.assetType, _section)) return false;
              if (query.isEmpty) return true;
              return '${h.symbol} ${h.name} ${h.exchange} ${h.assetType} ${h.folioNumber ?? ''}'
                  .toLowerCase()
                  .contains(query);
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.layers_outlined,
                        label: 'INVESTED CAPITAL',
                        value: private ? '••••••' : amount(invested),
                        hint: 'Local cost basis',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.trending_up_rounded,
                        label: 'CURRENT VALUE',
                        value: private ? '••••••' : amount(current),
                        hint: private
                            ? '•• positions'
                            : '${visible.length} active positions',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.auto_awesome_outlined,
                        label: 'UNREALIZED P&L',
                        value: private
                            ? '••••••'
                            : '${pnl >= 0 ? '+' : ''}${amount(pnl)}',
                        hint: private
                            ? '••%'
                            : '${pnl >= 0 ? '+' : ''}$pnlPct% return',
                        valueColor: pnl >= 0 ? fg.success : fg.danger,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.calendar_month_outlined,
                        label: 'ACTIVE SIPS & BONDS',
                        value: '$sipCount',
                        hint: private
                            ? '•• notes'
                            : '${visible.where((h) => _inSection(h.assetType, 'bond')).length} fixed-income notes',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: profile == null
                            ? null
                            : () => _openHoldingEditor(profile: profile),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add holding'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: profile == null
                            ? null
                            : () => _openHoldingEditor(
                                profile: profile,
                                tradeOnly: true,
                              ),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: const Text('Record trade'),
                      ),
                    ),
                  ],
                ),
                if (_metals != null && _section == 'metals') ...[
                  const SizedBox(height: 14),
                  FinGrowCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LIVE BULLION TRACKER (INR / 10G)',
                          style: FinGrowTypography.labelSmall.copyWith(
                            color: fg.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '24K Gold: ${private ? '••••' : amount((_metals!['gold24kPer10gMinor'] as num?)?.round() ?? 0)}   '
                          '22K Gold: ${private ? '••••' : amount((_metals!['gold22kPer10gMinor'] as num?)?.round() ?? 0)}   '
                          'Silver: ${private ? '••••' : amount((_metals!['silverPer10gMinor'] as num?)?.round() ?? 0)}',
                          style: FinGrowTypography.caption.copyWith(
                            color: fg.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in <(String, String)>[
                        ('all', 'Portfolio'),
                        (
                          'equity',
                          'Stocks & ETFs (${private ? '••' : amount(sectionValue['equity']!)})',
                        ),
                        (
                          'mf',
                          'Mutual Funds (${private ? '••' : amount(sectionValue['mf']!)})',
                        ),
                        (
                          'metals',
                          'Gold & Silver (${private ? '••' : amount(sectionValue['metals']!)})',
                        ),
                        (
                          'alt',
                          'Crypto & REIT (${private ? '••' : amount(sectionValue['alt']!)})',
                        ),
                        (
                          'bond',
                          'Bonds & Cash (${private ? '••' : amount(sectionValue['bond']!)})',
                        ),
                        ('txns', 'Transactions (${transactions.length})'),
                      ]) ...[
                        _PeriodPill(
                          label: entry.$2,
                          selected: _section == entry.$1,
                          onTap: () => setState(() => _section = entry.$1),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_section == 'txns')
                  _TransactionsPanel(
                    transactions: transactions,
                    hidden: private,
                    amount: amount,
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (value) => setState(() => _query = value),
                          decoration: const InputDecoration(
                            hintText: 'Search name, symbol, folio…',
                            prefixIcon: Icon(Icons.search_rounded, size: 20),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (hiddenCount > 0)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () =>
                              setState(() => _showHidden = !_showHidden),
                          child: Text(
                            _showHidden
                                ? 'Hide hidden'
                                : 'Hidden ($hiddenCount)',
                          ),
                        ),
                      IconButton(
                        tooltip: 'Refresh quotes',
                        onPressed: _refreshing
                            ? null
                            : () => _refreshQuotes(holdings),
                        icon: _refreshing
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.refresh_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filtered.isEmpty)
                    FinGrowCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.show_chart_rounded,
                            size: 30,
                            color: fg.textMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            holdings.isEmpty
                                ? 'No holdings yet'
                                : 'No holdings in this category',
                            style: FinGrowTypography.headingSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            holdings.isEmpty
                                ? 'Add a stock, mutual fund, ETF, gold, bond or cash position, or import a CAS/broker report.'
                                : 'Try another category or clear the search.',
                            textAlign: TextAlign.center,
                            style: FinGrowTypography.caption.copyWith(
                              color: fg.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final h in filtered) ...[
                      _HoldingCard(
                        holding: h,
                        hidden: private,
                        amount: amount,
                        onEdit: () => _openHoldingEditor(
                          profile: h.profileId,
                          holding: h,
                        ),
                        onTrade: () =>
                            _openTrade(profile: h.profileId, holding: h),
                        onToggleHidden: () => _toggleHidden(h),
                        onDelete: () => _deleteHolding(h),
                      ),
                      const SizedBox(height: 10),
                    ],
                  if (holdings.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _TaxSummary(
                      holdings: holdings,
                      hidden: private,
                      amount: amount,
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _openHoldingEditor({
    required String profile,
    InvestmentHolding? holding,
    bool tradeOnly = false,
  }) {
    showFinGrowBottomSheet(
      context: context,
      title: holding != null
          ? 'Edit holding'
          : tradeOnly
          ? 'Record trade'
          : 'Add holding',
      child: tradeOnly
          ? _TradeForm(profile: profile)
          : _HoldingForm(profile: profile, holding: holding),
    );
  }

  void _openTrade({
    required String profile,
    required InvestmentHolding holding,
  }) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Record trade · ${holding.symbol}',
      child: _TradeForm(profile: profile, holding: holding),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.hint,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String hint;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return FinGrowCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: fg.primaryText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: fg.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: FinGrowTypography.financialSmall.copyWith(
                color: valueColor ?? fg.textPrimary,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FinGrowTypography.caption.copyWith(
              color: fg.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldingCard extends StatelessWidget {
  const _HoldingCard({
    required this.holding,
    required this.hidden,
    required this.amount,
    required this.onEdit,
    required this.onTrade,
    required this.onToggleHidden,
    required this.onDelete,
  });

  final InvestmentHolding holding;
  final bool hidden;
  final String Function(int minor, {String currency}) amount;
  final VoidCallback onEdit;
  final VoidCallback onTrade;
  final VoidCallback onToggleHidden;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final inv = (holding.quantity * holding.averagePriceMinor).round();
    final cur = (holding.quantity * holding.currentPriceMinor).round();
    final pnl = cur - inv;
    final pnlPct = inv > 0 ? (pnl / inv * 100).toStringAsFixed(2) : '0.00';

    return FinGrowCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: fg.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: fg.border),
                ),
                child: Icon(
                  _typeIcon(holding.assetType),
                  size: 18,
                  color: fg.primaryText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      holding.name.isNotEmpty ? holding.name : holding.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.labelMedium.copyWith(
                        color: fg.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        _typeLabel(
                          holding.assetType,
                          goldPurity: holding.goldPurity,
                        ),
                        holding.symbol,
                        if (holding.exchange.isNotEmpty) holding.exchange,
                        if ((holding.folioNumber ?? '').isNotEmpty)
                          'Folio ${holding.folioNumber}',
                        if (holding.investmentMode == 'sip' &&
                            holding.sipAmountMinor != null)
                          'SIP ${amount(holding.sipAmountMinor!)}/mo',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Holding actions',
                onSelected: (value) {
                  switch (value) {
                    case 'trade':
                      onTrade();
                    case 'edit':
                      onEdit();
                    case 'hide':
                      onToggleHidden();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'trade', child: Text('Trade')),
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                    value: 'hide',
                    child: Text(holding.hidden ? 'Show' : 'Hide'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Remove', style: TextStyle(color: fg.danger)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _MiniStat(
                label: 'QTY',
                value: hidden
                    ? '••••'
                    : holding.quantity.toStringAsFixed(
                        holding.quantity == holding.quantity.roundToDouble()
                            ? 0
                            : 4,
                      ),
              ),
              _MiniStat(
                label: 'INVESTED',
                value: hidden ? '••••' : amount(inv),
              ),
              _MiniStat(label: 'VALUE', value: hidden ? '••••' : amount(cur)),
              _MiniStat(
                label: 'P/L',
                value: hidden ? '••••' : '${pnl >= 0 ? '+' : ''}${amount(pnl)}',
                color: pnl >= 0 ? fg.success : fg.danger,
                hint: hidden ? '••%' : '${pnl >= 0 ? '+' : ''}$pnlPct%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.color,
    this.hint,
  });

  final String label;
  final String value;
  final Color? color;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FinGrowTypography.labelSmall.copyWith(
              color: fg.textMuted,
              fontSize: 8.5,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: FinGrowTypography.caption.copyWith(
                color: color ?? fg.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: FinGrowTypography.caption.copyWith(
                color: color ?? fg.textMuted,
                fontSize: 9,
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? fg.primarySoft : fg.surfaceAlt,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? fg.primary.withValues(alpha: 0.35)
                : fg.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: FinGrowTypography.labelSmall.copyWith(
            color: selected ? fg.primaryText : fg.textMuted,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 10.5,
          ),
        ),
      ),
    );
  }
}

class _TransactionsPanel extends StatelessWidget {
  const _TransactionsPanel({
    required this.transactions,
    required this.hidden,
    required this.amount,
  });

  final List<InvestmentTransaction> transactions;
  final bool hidden;
  final String Function(int minor, {String currency}) amount;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    if (transactions.isEmpty) {
      return FinGrowCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.trending_up_rounded, size: 28, color: fg.textMuted),
            const SizedBox(height: 8),
            Text(
              'No market transactions yet',
              style: FinGrowTypography.headingSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Add a holding or record a Buy, Sell, SIP, or Dividend order.',
              textAlign: TextAlign.center,
              style: FinGrowTypography.caption.copyWith(
                color: fg.textSecondary,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final tx in transactions) ...[
          FinGrowCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: fg.surfaceAlt,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: fg.border),
                  ),
                  child: Icon(
                    _typeIcon(tx.assetType),
                    size: 17,
                    color: fg.primaryText,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tx.action.toUpperCase()} · ${tx.symbol}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FinGrowTypography.labelMedium.copyWith(
                          color: fg.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${tx.quantity} units @ ${amount(tx.priceMinor, currency: tx.currency ?? 'INR')} · ${tx.source}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FinGrowTypography.caption.copyWith(
                          color: fg.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  hidden
                      ? '••••'
                      : amount(
                          (tx.quantity * tx.priceMinor).round(),
                          currency: tx.currency ?? 'INR',
                        ),
                  style: FinGrowTypography.financialSmall.copyWith(
                    color: fg.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _TaxSummary extends StatelessWidget {
  const _TaxSummary({
    required this.holdings,
    required this.hidden,
    required this.amount,
  });

  final List<InvestmentHolding> holdings;
  final bool hidden;
  final String Function(int minor, {String currency}) amount;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final now = DateTime.now();
    var stcg = 0;
    var ltcg = 0;
    var taxSaving = 0;
    for (final h in holdings) {
      if (h.hidden) continue;
      final gain = (h.quantity * (h.currentPriceMinor - h.averagePriceMinor))
          .round();
      final purchased = h.purchaseDate;
      if (purchased != null && now.difference(purchased).inDays >= 365) {
        ltcg += gain;
      } else {
        stcg += gain;
      }
      final label = '${h.name} ${h.symbol}'.toLowerCase();
      if (label.contains('elss') ||
          label.contains('tax') ||
          label.contains('nps') ||
          label.contains('ppf')) {
        taxSaving += (h.quantity * h.averagePriceMinor).round();
      }
    }
    return FinGrowCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TAX & CAPITAL GAINS SUMMARY',
            style: FinGrowTypography.labelSmall.copyWith(
              color: fg.primaryText,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Estimated unrealized STCG (< 12m) vs LTCG (≥ 12m) & 80C/NPS positions',
            style: FinGrowTypography.caption.copyWith(color: fg.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Text(
                'Unrealized STCG: ${hidden ? '••••' : amount(stcg)}',
                style: FinGrowTypography.caption.copyWith(
                  color: fg.textSecondary,
                ),
              ),
              Text(
                'Unrealized LTCG: ${hidden ? '••••' : amount(ltcg)}',
                style: FinGrowTypography.caption.copyWith(
                  color: fg.textSecondary,
                ),
              ),
              Text(
                '80C / NPS Cost: ${hidden ? '••••' : amount(taxSaving)}',
                style: FinGrowTypography.caption.copyWith(
                  color: fg.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoldingForm extends ConsumerStatefulWidget {
  const _HoldingForm({required this.profile, this.holding});

  final String profile;
  final InvestmentHolding? holding;

  @override
  ConsumerState<_HoldingForm> createState() => _HoldingFormState();
}

class _HoldingFormState extends ConsumerState<_HoldingForm> {
  final _form = GlobalKey<FormState>();
  late final String _currency =
      widget.holding?.currency ??
      ref.read(preferencesStreamProvider).value?.currency ??
      'INR';
  late String _kind = widget.holding?.assetType ?? 'Stock';
  late String _investMode = widget.holding?.investmentMode ?? 'onetime';
  late final _symbol = TextEditingController(
    text: widget.holding?.symbol ?? '',
  );
  late final _name = TextEditingController(text: widget.holding?.name ?? '');
  late final _exchange = TextEditingController(
    text: widget.holding?.exchange ?? 'NSE',
  );
  late final _folio = TextEditingController(
    text: widget.holding?.folioNumber ?? '',
  );
  late final _qty = TextEditingController(
    text: widget.holding?.quantity.toString() ?? '',
  );
  late final _avg = TextEditingController(
    text: widget.holding == null
        ? ''
        : _major(widget.holding!.averagePriceMinor),
  );
  late final _current = TextEditingController(
    text: widget.holding == null
        ? ''
        : _major(widget.holding!.currentPriceMinor),
  );
  late final _sip = TextEditingController(
    text: widget.holding?.sipAmountMinor == null
        ? ''
        : _major(widget.holding!.sipAmountMinor!),
  );
  late final _stepUp = TextEditingController(
    text: widget.holding?.stepUpPct?.toString() ?? '',
  );
  late final _sipDay = TextEditingController(
    text: widget.holding?.sipDay?.toString() ?? '',
  );
  late final _coupon = TextEditingController(
    text: widget.holding?.couponRatePct?.toString() ?? '',
  );
  late String _payoutMode = widget.holding?.payoutMode ?? 'cumulative';
  late String _goldPurity = widget.holding?.goldPurity ?? '24k';
  late DateTime? _purchaseDate = widget.holding?.purchaseDate;
  late DateTime? _sipStartDate = widget.holding?.sipStartDate;
  late DateTime? _maturityAt = widget.holding?.maturityAt;
  late String _priceSource = widget.holding?.priceSource ?? 'manual';
  String _searchTerm = '';
  List<({String symbol, String name, String exchange})> _suggestions = [];
  String? _searchStatus;
  bool _searching = false;
  bool _saving = false;
  String? _error;

  String _major(int minor) {
    final money = Money(minor, currency: _currency);
    return money.toMajor().toStringAsFixed(money.decimalDigits);
  }

  @override
  void dispose() {
    for (final c in [
      _symbol,
      _name,
      _exchange,
      _folio,
      _qty,
      _avg,
      _current,
      _sip,
      _stepUp,
      _sipDay,
      _coupon,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _searchMarket() async {
    final query = _searchTerm.trim();
    if (query.length < 2) {
      setState(() => _searchStatus = 'Enter at least two characters.');
      return;
    }
    setState(() {
      _searching = true;
      _searchStatus = null;
      _suggestions = [];
    });
    try {
      final rows = await FinGrowBackendClient.searchIndianMarket(
        query,
        _typeKey(_kind) == 'mutualfund' ? 'mf' : _typeKey(_kind),
      );
      if (!mounted) return;
      setState(() {
        _suggestions = rows.take(8).toList();
        _searchStatus = rows.isEmpty
            ? 'No instruments found. Enter manually.'
            : null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _searchStatus = 'Search unavailable. Manual entry available.',
        );
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _selectSuggestion(
    ({String symbol, String name, String exchange}) res,
  ) async {
    _symbol.text = res.symbol;
    _name.text = res.name;
    _exchange.text = res.exchange;
    setState(() {
      _suggestions = [];
      _searchStatus = null;
    });
    try {
      final q = await FinGrowBackendClient.fetchMarketQuotes(
        instruments: [
          {'symbol': res.symbol, 'assetType': _kind},
        ],
      );
      final quote = (q['quotes'] as Map?)?[res.symbol];
      if (quote is Map && quote['priceMinor'] is num) {
        final price = _major((quote['priceMinor'] as num).round());
        setState(() {
          _current.text = price;
          if (_avg.text.isEmpty) _avg.text = price;
          _priceSource = 'backend-live';
        });
      }
    } catch (_) {}
  }

  Future<void> _pickDate({
    required DateTime? value,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => onPicked(picked));
  }

  String _dateLabel(DateTime? value) =>
      value == null ? 'Select date' : value.toIso8601String().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final isBondOrCash = _typeKey(_kind) == 'bond' || _typeKey(_kind) == 'cash';
    final isMf = _typeKey(_kind) == 'mutualfund';
    final isGold = _typeKey(_kind) == 'gold';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Asset type'),
              items: [
                for (final type in _assetTypes)
                  DropdownMenuItem(value: type, child: Text(type)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _kind = value;
                  final key = _typeKey(value);
                  if (key == 'mutualfund') {
                    _exchange.text = 'AMFI';
                  } else if (key == 'gold' || key == 'silver') {
                    _exchange.text = 'MCX';
                  } else if (key == 'bond') {
                    _exchange.text = 'RBI / CORP';
                  } else if (key == 'cash') {
                    _exchange.text = 'BANK';
                  } else {
                    _exchange.text = 'NSE';
                  }
                  _suggestions = [];
                  _searchStatus = null;
                });
              },
            ),
            if (!isBondOrCash) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) => _searchTerm = value,
                      decoration: InputDecoration(
                        labelText: 'Search market',
                        hintText: isMf ? 'e.g. HDFC Mid-Cap' : 'e.g. RELIANCE',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _searchMarket(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _searching ? null : _searchMarket,
                    icon: _searching
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search_rounded),
                  ),
                ],
              ),
              if (_searchStatus != null) ...[
                const SizedBox(height: 6),
                Text(
                  _searchStatus!,
                  style: FinGrowTypography.caption.copyWith(
                    color: fg.textSecondary,
                  ),
                ),
              ],
              for (final res in _suggestions)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(res.symbol),
                  subtitle: Text('${res.name} · ${res.exchange}'),
                  onTap: () => _selectSuggestion(res),
                ),
            ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _symbol,
              decoration: InputDecoration(
                labelText: isMf ? 'Scheme code / symbol' : 'Symbol / code',
              ),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: isMf ? 'Mutual fund name' : 'Asset name',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _exchange,
              decoration: const InputDecoration(
                labelText: 'Exchange / registry',
              ),
            ),
            if (isGold) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _goldPurity,
                decoration: const InputDecoration(labelText: 'Gold purity'),
                items: const [
                  DropdownMenuItem(
                    value: '24k',
                    child: Text('24 Carat (99.9%)'),
                  ),
                  DropdownMenuItem(
                    value: '22k',
                    child: Text('22 Carat (91.6%)'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _goldPurity = value ?? '24k'),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qty,
                    decoration: InputDecoration(
                      labelText: isGold || _typeKey(_kind) == 'silver'
                          ? 'Weight (g) / units'
                          : isBondOrCash
                          ? 'Units (1 = lump sum)'
                          : 'Quantity / units',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) =>
                        (double.tryParse((v ?? '').trim()) ?? 0) > 0
                        ? null
                        : 'Positive value required',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _avg,
                    decoration: InputDecoration(
                      labelText: isMf
                          ? 'Average buy NAV'
                          : isBondOrCash
                          ? 'Invested amount'
                          : 'Average buy price',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) =>
                        (double.tryParse((v ?? '').trim()) ?? 0) >= 0 &&
                            (v ?? '').trim().isNotEmpty
                        ? null
                        : 'Required',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _current,
              decoration: InputDecoration(
                labelText: isMf ? 'Latest NAV' : 'Current price',
                hintText: 'Defaults to avg price',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 10),
            _DateTile(
              label: 'Purchase / start date',
              value: _dateLabel(_purchaseDate),
              onTap: () => _pickDate(
                value: _purchaseDate,
                onPicked: (date) => _purchaseDate = date,
              ),
            ),
            if (isMf) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _folio,
                decoration: const InputDecoration(
                  labelText: 'Folio number (optional)',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _investMode,
                decoration: const InputDecoration(labelText: 'Investment mode'),
                items: const [
                  DropdownMenuItem(
                    value: 'onetime',
                    child: Text('One-time / lump sum'),
                  ),
                  DropdownMenuItem(value: 'sip', child: Text('Monthly SIP')),
                ],
                onChanged: (value) =>
                    setState(() => _investMode = value ?? 'onetime'),
              ),
              if (_investMode == 'sip') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _sip,
                  decoration: const InputDecoration(
                    labelText: 'Monthly SIP amount',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stepUp,
                        decoration: const InputDecoration(
                          labelText: 'Annual step-up %',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _sipDay,
                        decoration: const InputDecoration(
                          labelText: 'SIP day (1-28)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _DateTile(
                  label: 'SIP start date',
                  value: _dateLabel(_sipStartDate),
                  onTap: () => _pickDate(
                    value: _sipStartDate,
                    onPicked: (date) => _sipStartDate = date,
                  ),
                ),
              ],
            ],
            if (isBondOrCash) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _coupon,
                decoration: const InputDecoration(
                  labelText: 'Coupon / interest rate %',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _payoutMode,
                decoration: const InputDecoration(labelText: 'Payout mode'),
                items: const [
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                  DropdownMenuItem(
                    value: 'quarterly',
                    child: Text('Quarterly'),
                  ),
                  DropdownMenuItem(
                    value: 'half-yearly',
                    child: Text('Half-Yearly'),
                  ),
                  DropdownMenuItem(value: 'annual', child: Text('Annual')),
                  DropdownMenuItem(
                    value: 'cumulative',
                    child: Text('Cumulative'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _payoutMode = value ?? 'cumulative'),
              ),
              const SizedBox(height: 10),
              _DateTile(
                label: 'Maturity date (optional)',
                value: _dateLabel(_maturityAt),
                onTap: () => _pickDate(
                  value: _maturityAt,
                  onPicked: (date) => _maturityAt = date,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: FinGrowTypography.caption.copyWith(color: fg.danger),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (widget.holding != null) ...[
                  TextButton(
                    onPressed: _saving ? null : _delete,
                    child: Text('Delete', style: TextStyle(color: fg.danger)),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving…' : 'Save holding'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  Future<void> _delete() async {
    final holding = widget.holding;
    if (holding == null) return;
    setState(() => _saving = true);
    try {
      final db = ref.read(databaseProvider);
      await (db.delete(
        db.investmentHoldings,
      )..where((t) => t.id.equals(holding.id))).go();
      await VaultSyncService.recordTombstone(
        db,
        profileId: holding.profileId,
        collectionName: 'investments',
        recordId: holding.id,
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (ref.read(activeProfileIdProvider) != widget.profile) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final db = ref.read(databaseProvider);
      final currency = _currency;
      final avgMinor = Money.fromMajor(
        double.parse(_avg.text.trim()),
        currency: currency,
      ).amountMinor;
      final currentMinor = _current.text.trim().isEmpty
          ? avgMinor
          : Money.fromMajor(
              double.parse(_current.text.trim()),
              currency: currency,
            ).amountMinor;
      final sipMinor = _sip.text.trim().isEmpty
          ? null
          : Money.fromMajor(
              double.parse(_sip.text.trim()),
              currency: currency,
            ).amountMinor;
      final coupon = double.tryParse(_coupon.text.trim());
      final stepUp = double.tryParse(_stepUp.text.trim());
      final sipDay = int.tryParse(_sipDay.text.trim());

      final existing = widget.holding;
      if (existing == null) {
        await db
            .into(db.investmentHoldings)
            .insert(
              InvestmentHoldingsCompanion.insert(
                id: const Uuid().v4(),
                profileId: widget.profile,
                symbol: _symbol.text.trim().toUpperCase(),
                name: drift.Value(_name.text.trim()),
                assetType: _kind,
                exchange: drift.Value(
                  _exchange.text.trim().isEmpty ? 'NSE' : _exchange.text.trim(),
                ),
                currency: drift.Value(currency),
                quantity: double.parse(_qty.text.trim()),
                averagePriceMinor: avgMinor,
                currentPriceMinor: currentMinor,
                folioNumber: drift.Value(
                  _folio.text.trim().isEmpty ? null : _folio.text.trim(),
                ),
                priceSource: drift.Value(_priceSource),
                investmentMode: drift.Value(_investMode),
                sipAmountMinor: drift.Value(sipMinor),
                stepUpPct: drift.Value(stepUp),
                sipDay: drift.Value(sipDay),
                sipStartDate: drift.Value(_sipStartDate),
                purchaseDate: drift.Value(_purchaseDate),
                goldPurity: drift.Value(_goldPurity),
                couponRatePct: drift.Value(coupon),
                payoutMode: drift.Value(_payoutMode),
                maturityAt: drift.Value(_maturityAt),
                updatedAt: drift.Value(DateTime.now()),
              ),
            );
      } else {
        await (db.update(
          db.investmentHoldings,
        )..where((t) => t.id.equals(existing.id))).write(
          InvestmentHoldingsCompanion(
            symbol: drift.Value(_symbol.text.trim().toUpperCase()),
            name: drift.Value(_name.text.trim()),
            assetType: drift.Value(_kind),
            exchange: drift.Value(_exchange.text.trim()),
            quantity: drift.Value(double.parse(_qty.text.trim())),
            averagePriceMinor: drift.Value(avgMinor),
            currentPriceMinor: drift.Value(currentMinor),
            folioNumber: drift.Value(
              _folio.text.trim().isEmpty ? null : _folio.text.trim(),
            ),
            priceSource: drift.Value(_priceSource),
            investmentMode: drift.Value(_investMode),
            sipAmountMinor: drift.Value(sipMinor),
            stepUpPct: drift.Value(stepUp),
            sipDay: drift.Value(sipDay),
            sipStartDate: drift.Value(_sipStartDate),
            purchaseDate: drift.Value(_purchaseDate),
            goldPurity: drift.Value(_goldPurity),
            couponRatePct: drift.Value(coupon),
            payoutMode: drift.Value(_payoutMode),
            maturityAt: drift.Value(_maturityAt),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save this holding.';
        });
      }
    }
  }
}

class _TradeForm extends ConsumerStatefulWidget {
  const _TradeForm({required this.profile, this.holding});

  final String profile;
  final InvestmentHolding? holding;

  @override
  ConsumerState<_TradeForm> createState() => _TradeFormState();
}

class _TradeFormState extends ConsumerState<_TradeForm> {
  final _form = GlobalKey<FormState>();
  final _symbol = TextEditingController(text: '');
  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  late final String _currency =
      ref.read(preferencesStreamProvider).value?.currency ?? 'INR';
  String _action = 'buy';
  String _assetType = 'Stock';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final h = widget.holding;
    if (h != null) {
      _symbol.text = h.symbol;
      _assetType = h.assetType;
      _price.text = Money(h.currentPriceMinor, currency: h.currency)
          .toMajor()
          .toStringAsFixed(
            Money(h.currentPriceMinor, currency: h.currency).decimalDigits,
          );
    }
  }

  @override
  void dispose() {
    _symbol.dispose();
    _qty.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Form(
        key: _form,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: _action,
              decoration: const InputDecoration(labelText: 'Action'),
              items: const [
                DropdownMenuItem(value: 'buy', child: Text('Buy')),
                DropdownMenuItem(value: 'sell', child: Text('Sell')),
                DropdownMenuItem(value: 'sip', child: Text('SIP installment')),
                DropdownMenuItem(value: 'dividend', child: Text('Dividend')),
              ],
              onChanged: (value) => setState(() => _action = value ?? 'buy'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _symbol,
              decoration: const InputDecoration(labelText: 'Symbol'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _qty,
              decoration: const InputDecoration(labelText: 'Quantity / units'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => (double.tryParse((v ?? '').trim()) ?? 0) > 0
                  ? null
                  : 'Positive units required',
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _price,
              decoration: InputDecoration(
                labelText: 'Price per unit ($_currency)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => (double.tryParse((v ?? '').trim()) ?? 0) > 0
                  ? null
                  : 'Positive price required',
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Record transaction'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final db = ref.read(databaseProvider);
      final symbol = _symbol.text.trim().toUpperCase();
      final qty = double.parse(_qty.text.trim());
      final priceMinor = Money.fromMajor(
        double.parse(_price.text.trim()),
        currency: _currency,
      ).amountMinor;
      final holding =
          widget.holding ??
          (await (db.select(db.investmentHoldings)..where(
                    (h) =>
                        h.profileId.equals(widget.profile) &
                        h.symbol.equals(symbol),
                  ))
                  .get())
              .firstOrNull;
      final holdingId = holding?.id;
      await db
          .into(db.investmentTransactions)
          .insert(
            InvestmentTransactionsCompanion.insert(
              id: const Uuid().v4(),
              profileId: widget.profile,
              holdingId: drift.Value(holdingId),
              symbol: symbol,
              assetType: holding?.assetType ?? _assetType,
              action: _action,
              quantity: qty,
              priceMinor: priceMinor,
              currency: drift.Value(_currency),
              occurredAt: DateTime.now(),
              notes: drift.Value(
                _note.text.trim().isEmpty ? null : _note.text.trim(),
              ),
            ),
          );
      if (holding != null) {
        final nextQty = _action == 'sell'
            ? math.max(0.0, holding.quantity - qty)
            : _action == 'buy' || _action == 'sip'
            ? holding.quantity + qty
            : holding.quantity;
        final nextAvg = (_action == 'buy' || _action == 'sip') && nextQty > 0
            ? ((holding.quantity * holding.averagePriceMinor) +
                      (qty * priceMinor)) /
                  nextQty
            : holding.averagePriceMinor;
        await (db.update(
          db.investmentHoldings,
        )..where((t) => t.id.equals(holding.id))).write(
          InvestmentHoldingsCompanion(
            quantity: drift.Value(nextQty),
            averagePriceMinor: drift.Value(nextAvg.round()),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
      }
      final allHoldings = await (db.select(
        db.investmentHoldings,
      )..where((h) => h.profileId.equals(widget.profile))).get();
      final totalValue = allHoldings.fold<int>(
        0,
        (sum, h) => sum + (h.quantity * h.currentPriceMinor).round(),
      );
      await db
          .into(db.valuationSnapshots)
          .insert(
            ValuationSnapshotsCompanion.insert(
              id: const Uuid().v4(),
              profileId: widget.profile,
              date: DateTime.now(),
              portfolioValueMinor: totalValue,
              netFlowMinor: drift.Value(
                _action == 'sell'
                    ? -(qty * priceMinor).round()
                    : (qty * priceMinor).round(),
              ),
            ),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(
            Icons.calendar_today_outlined,
            size: 18,
            color: fg.textMuted,
          ),
        ),
        child: Text(
          value,
          style: FinGrowTypography.bodySmall.copyWith(color: fg.textPrimary),
        ),
      ),
    );
  }
}
