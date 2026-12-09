import 'package:flutter/material.dart' hide Card;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';
import 'widgets/fintech_3d_card.dart';

int? _parseCurrencyMinor(String raw) {
  final value = raw.trim().replaceAll(',', '');
  if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  final major = int.tryParse(parts.first);
  if (major == null) return null;
  final minor = parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0'));
  return major * 100 + minor;
}

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  int _currentCardIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.92);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showAddCardWizard(BuildContext context) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Safe Card Setup',
      child: const AddCardWizard(),
    );
  }

  void _showRecordPaymentModal(BuildContext context, Card card) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Record Card Payment',
      child: RecordCardPaymentModal(card: card),
    );
  }

  Widget _buildWalletCard(Card card, {bool hideAmount = false}) {
    return Fintech3DCard(
      bankName: card.name,
      cardNumber: card.lastFour != null && card.lastFour!.isNotEmpty
          ? '•••• •••• •••• ${card.lastFour}'
          : '•••• •••• •••• 4242',
      cardHolder: 'VALUED MEMBER',
      expiry: card.paymentDueAt != null
          ? '${card.paymentDueAt!.month.toString().padLeft(2, '0')}/${card.paymentDueAt!.year.toString().substring(2)}'
          : '12/28',
      cvv: '888',
      cardNetwork: card.cardNetwork,
      cardKind: card.kind,
      colorHex: card.colorHex,
      isMasked: hideAmount,
    );
  }

  Widget _walletMetric({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FinGrowTypography.labelSmall.copyWith(
            color: FgThemeScope.palette.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.35,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: FinGrowTypography.financialMedium.copyWith(fontSize: 18),
          ),
        ),
      ],
    );
  }

  Color _utilizationColor(double percent) {
    if (percent <= 30) return const Color(0xFF2E6F40);
    if (percent <= 50) return const Color(0xFFD97706);
    return const Color(0xFFCD1C18);
  }

  @override
  Widget build(BuildContext context) {
    final hideAmount = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final fg = FinGrowPalette.of(context);
    final cards = ref.watch(cardsStreamProvider).value ?? [];
    final transactionState = ref.watch(transactionsStreamProvider);
    final themeState = ref.watch(portfolioThemeStateProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            WorkspaceHeader(
              eyebrow: 'CARDS & BILLS',
              title: 'All your cards, one clear view.',
              actions: [
                const Spacer(),
                FinGrowButton(
                  text: '+ Add Card',
                  isCompact: true,
                  onPressed: () => _showAddCardWizard(context),
                ),
              ],
            ),
            Expanded(
              child: cards.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: FinGrowCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: themeState.tintWash,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.credit_card_rounded,
                                  size: 28,
                                  color: themeState.primaryAction,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No cards added',
                                style: FinGrowTypography.headingMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Store only issuer details and the last four digits—never a CVV or full number.',
                                style: FinGrowTypography.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              FinGrowButton(
                                text: '+ Add Your First Card',
                                onPressed: () => _showAddCardWizard(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          SizedBox(
                            height: 220,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: cards.length,
                              onPageChanged: (idx) =>
                                  setState(() => _currentCardIndex = idx),
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: _buildWalletCard(
                                    cards[index],
                                    hideAmount: hideAmount,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),


                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(cards.length, (idx) {
                                final isSelected =
                                    idx ==
                                    _currentCardIndex.clamp(
                                      0,
                                      cards.length - 1,
                                    );
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: isSelected ? 20 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? themeState.primaryAction
                                        : fg.border,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 20),


                          _buildCombinedSnapshot(cards, hideAmount, themeState),
                          const SizedBox(height: 18),


                          _buildActiveCardDetail(
                            cards[_currentCardIndex.clamp(0, cards.length - 1)],
                            hideAmount,
                            transactionState,
                            themeState,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCombinedSnapshot(
    List<Card> cards,
    bool hideAmount,
    PortfolioThemeState themeState,
  ) {
    final fg = FgThemeScope.palette;
    final creditCards = cards.where((c) => c.kind == 'credit').toList();
    final totalLimit = creditCards.fold<int>(0, (sum, c) => sum + c.limitMinor);
    final totalOutstanding = creditCards.fold<int>(
      0,
      (sum, c) => sum + c.outstandingMinor,
    );
    final totalAvailable = (totalLimit - totalOutstanding)
        .clamp(0, totalLimit)
        .toInt();
    final totalUtilPercent = totalLimit == 0
        ? 0.0
        : (totalOutstanding / totalLimit) * 100.0;

    return FinGrowCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: themeState.primaryAction,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('Wallet snapshot', style: FinGrowTypography.headingSmall),
              const Spacer(),
              Text(
                '${cards.length} ${cards.length == 1 ? 'card' : 'cards'}',
                style: FinGrowTypography.labelSmall.copyWith(
                  color: fg.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _walletMetric(
                  label: 'AVAILABLE CREDIT',
                  value: totalLimit == 0
                      ? '—'
                      : MoneyFormatter.format(
                          Money(totalAvailable),
                          hideAmount: hideAmount,
                        ),
                ),
              ),
              Container(
                width: 1,
                height: 38,
                color: fg.divider,
                margin: const EdgeInsets.symmetric(horizontal: 14),
              ),
              Expanded(
                child: _walletMetric(
                  label: 'TOTAL OUTSTANDING',
                  value: totalLimit == 0
                      ? 'No credit cards'
                      : MoneyFormatter.format(
                          Money(totalOutstanding),
                          hideAmount: hideAmount,
                        ),
                ),
              ),
            ],
          ),
          if (totalLimit > 0) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (totalUtilPercent / 100.0).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: fg.surfaceAlt,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _utilizationColor(totalUtilPercent),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${totalUtilPercent.round()}% of combined credit used across all cards',
              style: FinGrowTypography.labelSmall.copyWith(
                color: fg.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveCardDetail(
    Card activeCard,
    bool hideAmount,
    AsyncValue<List<Transaction>> transactionState,
    PortfolioThemeState themeState,
  ) {
    final Money limit = Money(activeCard.limitMinor);
    final Money outstanding = Money(activeCard.outstandingMinor);
    final Money available = limit - outstanding;
    final double utilization = limit.amountMinor > 0
        ? (outstanding.amountMinor / limit.amountMinor) * 100.0
        : 0.0;
    final utilColor = _utilizationColor(utilization);
    final fg = FgThemeScope.palette;

    final cardPayments = (transactionState.value ?? [])
        .where(
          (t) =>
              t.category == 'Credit Card Payment' &&
              t.merchant == activeCard.name,
        )
        .take(5)
        .toList();

    return Column(
      children: [
        FinGrowCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeCard.kind == 'credit'
                            ? 'CURRENT OUTSTANDING'
                            : 'CARD TYPE',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: fg.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activeCard.kind == 'credit'
                            ? MoneyFormatter.format(
                                outstanding,
                                hideAmount: hideAmount,
                              )
                            : activeCard.kind.toUpperCase(),
                        style: FinGrowTypography.financialLarge.copyWith(
                          color: activeCard.outstandingMinor > 0
                              ? fg.danger
                              : fg.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        activeCard.kind == 'credit'
                            ? 'TOTAL LIMIT'
                            : 'CARD NUMBER',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: fg.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activeCard.kind == 'credit'
                            ? MoneyFormatter.format(
                                limit,
                                hideAmount: hideAmount,
                              )
                            : '•••• ${activeCard.lastFour ?? '—'}',
                        style: FinGrowTypography.financialMedium,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              if (activeCard.kind == 'credit') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Credit Utilization: ${utilization.toStringAsFixed(1)}%',
                      style: FinGrowTypography.labelMedium.copyWith(
                        color: utilColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${MoneyFormatter.format(available, hideAmount: hideAmount)} left',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: (utilization / 100.0).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: fg.surfaceAlt,
                    valueColor: AlwaysStoppedAnimation<Color>(utilColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  utilization <= 30
                      ? '✓ Ideal: Utilization is within the recommended 30% threshold.'
                      : utilization <= 50
                      ? '⚠️ Moderate: Staying under 30% maintains optimal credit health.'
                      : '⚠️ High: Exceeding 50% utilization can impact credit score.',
                  style: FinGrowTypography.bodySmall.copyWith(color: utilColor),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.event_available_outlined,
                      color: Color(0xFF7A839E),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activeCard.paymentDueAt == null
                            ? 'Payment due date not set'
                            : 'Next payment due ${MaterialLocalizations.of(context).formatMediumDate(activeCard.paymentDueAt!)}',
                        style: FinGrowTypography.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FinGrowButton(
                  text: 'Record Card Payment',
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  onPressed: () => _showRecordPaymentModal(context, activeCard),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),


        FinGrowCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    color: themeState.primaryAction,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Recent payments',
                    style: FinGrowTypography.headingSmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (transactionState.isLoading && cardPayments.isEmpty)
                const LinearProgressIndicator(minHeight: 2)
              else if (cardPayments.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No payments recorded for this card yet.',
                    style: FinGrowTypography.bodySmall,
                  ),
                )
              else
                for (var index = 0; index < cardPayments.length; index++) ...[
                  if (index > 0) const Divider(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: fg.successLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          color: fg.success,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(cardPayments[index].occurredAt),
                          style: FinGrowTypography.bodySmall,
                        ),
                      ),
                      Text(
                        MoneyFormatter.format(
                          Money(cardPayments[index].amountMinor),
                          hideAmount: hideAmount,
                        ),
                        style: FinGrowTypography.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class AddCardWizard extends ConsumerStatefulWidget {
  const AddCardWizard({super.key});

  @override
  ConsumerState<AddCardWizard> createState() => _AddCardWizardState();
}

class _AddCardWizardState extends ConsumerState<AddCardWizard> {
  final _nicknameController = TextEditingController();
  final _issuerController = TextEditingController();
  final _cardUrlController = TextEditingController();
  bool _analyzingUrl = false;
  final _lastFourController = TextEditingController();
  final _limitController = TextEditingController();
  final _outstandingController = TextEditingController(text: '0');

  String _kind = 'credit';
  String _network = 'Visa';
  DateTime? _dueDate;
  Color _selectedColor = FinGrowColors.cardNavy;
  bool _isSaving = false;

  static final _colors = [
    FinGrowColors.cardNavy,
    FinGrowColors.cardRoyal,
    FinGrowColors.cardSlate,
    FinGrowColors.cardEmerald,
  ];

  @override
  void dispose() {
    _nicknameController.dispose();
    _issuerController.dispose();
    _cardUrlController.dispose();
    _lastFourController.dispose();
    _limitController.dispose();
    _outstandingController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3, now.month, now.day),
      helpText: 'Select payment due date',
    );
    if (selected != null) setState(() => _dueDate = selected);
  }

  Future<void> _handleSave() async {
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      _showMessage('Enter a card name or nickname.');
      return;
    }

    final lastFour = _lastFourController.text.trim();
    if (lastFour.isNotEmpty && !RegExp(r'^\d{4}$').hasMatch(lastFour)) {
      _showMessage('Last four digits must be exactly 4 numbers.');
      return;
    }

    final limitMinor = _kind == 'credit'
        ? (_parseCurrencyMinor(_limitController.text) ?? 0)
        : 0;
    final outstandingMinor = _kind == 'credit'
        ? (_parseCurrencyMinor(_outstandingController.text) ?? 0)
        : 0;

    if (_kind == 'credit') {
      if (limitMinor <= 0) {
        _showMessage('Enter a valid credit limit.');
        return;
      }
      if (outstandingMinor > limitMinor) {
        _showMessage('Outstanding balance cannot exceed credit limit.');
        return;
      }
    }

    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;

    setState(() => _isSaving = true);
    try {
      final issuer = _issuerController.text.trim();
      final displayName = issuer.isNotEmpty ? '$issuer · $nickname' : nickname;

      await ref
          .read(ledgerServiceProvider)
          .addCard(
            profileId: profileId,
            name: displayName,
            kind: _kind,
            lastFour: lastFour.isEmpty ? null : lastFour,
            limitMinor: limitMinor,
            outstandingMinor: outstandingMinor,
            paymentDueAt: _kind == 'credit' ? _dueDate : null,
            colorHex: '#${_selectedColor.value.toRadixString(16).substring(2)}',
            cardNetwork: _network,
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$displayName added securely to your cards.'),
          backgroundColor: FinGrowColors.primaryNavy,
        ),
      );
    } catch (e) {
      if (mounted) _showMessage('Could not save card: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F5FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD0E1FD)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 20,
                  color: FinGrowColors.primaryRoyalBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'FinGrow never stores or asks for your full card number, CVV, or PIN. Only metadata and the last four digits are stored locally.',
                    style: FinGrowTypography.caption.copyWith(
                      color: FinGrowColors.primaryNavy,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          FinGrowTextField(
            controller: _cardUrlController,
            label: 'CARD PRODUCT URL (OPTIONAL AI AUTO-FILL)',
            hintText: 'https://www.hdfcbank.com/...',
            suffixIcon: TextButton(
              onPressed: _analyzingUrl
                  ? null
                  : () async {
                      final url = _cardUrlController.text.trim();
                      if (url.isEmpty) return;
                      setState(() => _analyzingUrl = true);
                      try {
                        final creds = await BackendSyncCredentials.read();
                        final res = await FinGrowBackendClient.analyzeCardUrl(
                          token: creds?.accessToken,
                          url: url,
                          nickname: _nicknameController.text.trim(),
                          issuer: _issuerController.text.trim(),
                        );
                        final analysis = res['analysis'];
                        if (analysis is Map && mounted) {
                          setState(() {
                            if (analysis['nickname'] != null) {
                              _nicknameController.text = analysis['nickname']
                                  .toString();
                            }
                            if (analysis['issuer'] != null) {
                              _issuerController.text = analysis['issuer']
                                  .toString();
                            }
                            final net = analysis['network']
                                ?.toString()
                                .toLowerCase();
                            if (net == 'visa') _network = 'Visa';
                            if (net == 'mastercard') _network = 'Mastercard';
                            if (net == 'rupay') _network = 'RuPay';
                            if (net == 'amex') _network = 'Amex';
                            if (analysis['monthlyLimitInr'] is num) {
                              _limitController.text =
                                  analysis['monthlyLimitInr'].toString();
                            }
                          });
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('URL analysis failed: $e')),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _analyzingUrl = false);
                      }
                    },
              child: Text(_analyzingUrl ? '…' : 'Auto-fill'),
            ),
          ),
          const SizedBox(height: 12),

          FinGrowTextField(
            controller: _nicknameController,
            label: 'CARD NICKNAME / LABEL',
            hintText: 'e.g. Amazon Pay, Fuel Card, Everyday',
          ),
          const SizedBox(height: 12),

          FinGrowTextField(
            controller: _issuerController,
            label: 'ISSUER / BANK',
            hintText: 'e.g. HDFC, ICICI, SBI, Chase',
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _network,
                  decoration: const InputDecoration(labelText: 'NETWORK'),
                  items: const ['Visa', 'Mastercard', 'RuPay', 'Amex', 'Other']
                      .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _network = val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _kind,
                  decoration: const InputDecoration(labelText: 'CARD TYPE'),
                  items: const ['credit', 'debit', 'loyalty']
                      .map(
                        (k) => DropdownMenuItem(
                          value: k,
                          child: Text(k[0].toUpperCase() + k.substring(1)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _kind = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          FinGrowTextField(
            controller: _lastFourController,
            label: 'LAST 4 DIGITS (STRICTLY 4 NUMBERS)',
            hintText: '4821',
            keyboardType: TextInputType.number,
            maxLength: 4,
          ),
          const SizedBox(height: 12),

          if (_kind == 'credit') ...[
            FinGrowTextField(
              controller: _limitController,
              label: 'CREDIT LIMIT (₹)',
              hintText: 'e.g. 150000',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 12),
            FinGrowTextField(
              controller: _outstandingController,
              label: 'CURRENT OUTSTANDING (₹)',
              hintText: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _selectDueDate,
              icon: const Icon(Icons.event_available_outlined, size: 18),
              label: Text(
                _dueDate == null
                    ? 'Set Payment Due Date'
                    : 'Due: ${MaterialLocalizations.of(context).formatMediumDate(_dueDate!)}',
              ),
            ),
            const SizedBox(height: 14),
          ],

          Text('CARD COLOR', style: FinGrowTypography.labelSmall),
          const SizedBox(height: 8),
          Row(
            children: _colors.map((color) {
              final isSelected = color == _selectedColor;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: FinGrowColors.primaryNavy,
                              width: 3,
                            )
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          FinGrowButton(
            text: 'Validate and Save Card',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}

class RecordCardPaymentModal extends ConsumerStatefulWidget {
  const RecordCardPaymentModal({super.key, required this.card});

  final Card card;

  @override
  ConsumerState<RecordCardPaymentModal> createState() =>
      _RecordCardPaymentModalState();
}

class _RecordCardPaymentModalState
    extends ConsumerState<RecordCardPaymentModal> {
  final _amountController = TextEditingController();
  String? _selectedBankAccountId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = Money(widget.card.outstandingMinor)
        .toMajor()
        .toStringAsFixed(2);
  }

  Future<void> _handlePayment() async {
    final minor = _parseCurrencyMinor(_amountController.text);
    if (minor == null || minor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid payment amount')),
      );
      return;
    }

    final accounts = ref.read(accountsStreamProvider).value ?? [];
    final bankAccounts = accounts.where((a) => a.type == 'bank').toList();
    if (bankAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No bank account found to pay from')),
      );
      return;
    }

    final bankId = _selectedBankAccountId ?? bankAccounts.first.id;
    final profileId =
        ref.read(activeProfileIdProvider) ?? widget.card.profileId;

    setState(() => _isSaving = true);
    try {
      final ledger = ref.read(ledgerServiceProvider);
      await ledger.recordCardPayment(
        profileId: profileId,
        bankAccountId: bankId,
        cardId: widget.card.id,
        amountMinor: minor,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Card payment of ${Money(minor).formatted} recorded successfully.',
            ),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).value ?? [];
    final bankAccounts = accounts.where((a) => a.type == 'bank').toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pay to: ${widget.card.name} (•••• ${widget.card.lastFour ?? ""})',
            style: FinGrowTypography.headingSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Accounting: Deducts from chosen bank account and reduces card liability. Zero double-counting as an expense.',
            style: FinGrowTypography.bodySmall,
          ),
          const SizedBox(height: 16),
          FinGrowTextField(
            controller: _amountController,
            label: 'PAYMENT AMOUNT (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 14),
          if (bankAccounts.isNotEmpty)
            DropdownButtonFormField<String>(
              value: _selectedBankAccountId ?? bankAccounts.first.id,
              decoration: InputDecoration(
                filled: true,
                fillColor: FinGrowPalette.of(context).surface,
                labelText: 'PAY FROM BANK ACCOUNT',
              ),
              items: bankAccounts.map((b) {
                return DropdownMenuItem(
                  value: b.id,
                  child: Text('${b.name} (${Money(b.balanceMinor).formatted})'),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedBankAccountId = val),
            ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: _isSaving ? 'Processing...' : 'Confirm Card Repayment',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handlePayment,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
