import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';

class PortfolioDraftSheet extends ConsumerStatefulWidget {
  const PortfolioDraftSheet({super.key});
  @override
  ConsumerState<PortfolioDraftSheet> createState() =>
      _PortfolioDraftSheetState();
}

class _PortfolioDraftSheetState extends ConsumerState<PortfolioDraftSheet> {
  final input = TextEditingController();
  Map<String, dynamic>? draft;
  String? error;
  bool busy = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null || busy || input.text.trim().isEmpty) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final entry = draft;
      if (entry == null) {
        final creds = await BackendSyncCredentials.read();
        if (creds == null) {
          throw StateError('Sign in online to use portfolio drafts.');
        }
        final result = await FinGrowBackendClient.draftPurchase(
          creds.accessToken,
          input.text.trim(),
        );
        if (mounted) setState(() => draft = result);
        return;
      }
      if (ref.read(vaultSessionProvider).databaseKey == null) return;
      final db = ref.read(databaseProvider);
      final symbol = entry['symbol'] as String;
      final exchange = entry['exchange'] as String;
      final currency = entry['currency'] as String;
      final quantity = (entry['quantity'] as num).toDouble();
      final price = Money.fromMajor(
        entry['price'] as num,
        currency: currency,
      ).amountMinor;
      if (price <= 0) throw StateError('The price is below the smallest unit of $currency.');
      final date = DateTime.parse(entry['date'] as String);
      await db.transaction(() async {
        final matches =
            await (db.select(db.investmentHoldings)..where(
                  (row) =>
                      row.profileId.equals(profileId) &
                      row.symbol.equals(symbol) &
                      row.exchange.equals(exchange) &
                      row.currency.equals(currency),
                ))
                .get();
        if (matches.length > 1) {
          throw StateError(
            'Multiple holdings match. Record the purchase on the intended holding.',
          );
        }
        final holding = matches.firstOrNull;
        final holdingId = holding?.id ?? const Uuid().v4();
        if (holding == null) {
          await db
              .into(db.investmentHoldings)
              .insert(
                InvestmentHoldingsCompanion.insert(
                  id: holdingId,
                  profileId: profileId,
                  symbol: symbol,
                  assetType: 'stock',
                  exchange: drift.Value(exchange),
                  currency: drift.Value(currency),
                  quantity: quantity,
                  averagePriceMinor: price,
                  currentPriceMinor: price,
                ),
              );
        } else {
          final total = holding.quantity + quantity;
          final average =
              ((holding.quantity * holding.averagePriceMinor +
                          quantity * price) /
                      total)
                  .round();
          await (db.update(
            db.investmentHoldings,
          )..where((row) => row.id.equals(holding.id))).write(
            InvestmentHoldingsCompanion(
              quantity: drift.Value(total),
              averagePriceMinor: drift.Value(average),
              updatedAt: drift.Value(DateTime.now()),
            ),
          );
        }
        await db
            .into(db.investmentTransactions)
            .insert(
              InvestmentTransactionsCompanion.insert(
                id: const Uuid().v4(),
                profileId: profileId,
                symbol: symbol,
                assetType: 'stock',
                holdingId: drift.Value(holdingId),
                currency: drift.Value(currency),
                action: 'buy',
                quantity: quantity,
                priceMinor: price,
                occurredAt: date,
                source: const drift.Value('manual'),
              ),
            );
      });
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is StateError
              ? e.message
              : 'Unable to prepare or save the purchase.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = draft;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: input,
            enabled: !busy,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ticker, exchange, units, unit price and date',
            ),
            onChanged: (_) => setState(() => draft = null),
          ),
          if (entry != null)
            Text(
              '${entry['quantity']} × ${entry['symbol']} (${entry['exchange']}) at ${entry['currency']} ${entry['price']} · ${entry['date']}',
            ),
          if (error != null) Text(error!),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              busy
                  ? 'Working…'
                  : entry == null
                  ? 'Preview purchase'
                  : 'Confirm portfolio update',
            ),
          ),
        ],
      ),
    );
  }
}
