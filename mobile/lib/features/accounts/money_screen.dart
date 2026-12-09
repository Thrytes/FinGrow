import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';
import 'activity_screen.dart';
import '../split/split_screen.dart';

int? _parseMinor(String value, [String currency = 'INR']) {
  final clean = value.replaceAll(RegExp(r'[^0-9.]'), '');
  if (clean.isEmpty) return null;
  final val = double.tryParse(clean);
  if (val == null) return null;
  return Money.fromMajor(val, currency: currency).amountMinor;
}

class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {

  String _activeTab = 'Accounts';
  bool _showArchived = false;

  void _showAddAccountModal(BuildContext context) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Add Account',
      child: const AddAccountSheet(),
    );
  }

  void _showAccountDetails(BuildContext context, Account account) {
    showFinGrowBottomSheet(
      context: context,
      title: account.name,
      child: AccountDetailsSheet(account: account),
    );
  }

  void _addForCurrentTab(BuildContext context) {
    _showAddAccountModal(context);
  }

  @override
  Widget build(BuildContext context) {
    final hideAmount = ref.watch(
      vaultSessionProvider.select((s) => s.isPrivacyMaskActive),
    );
    final fg = FinGrowPalette.of(context);
    final themeState = ref.watch(portfolioThemeStateProvider);
    final activeColor = themeState.visualTheme.color;
    final washColor = themeState.visualTheme.washColor;
    final borderColor = themeState.visualTheme.borderColor;

    final activeAccounts = ref.watch(accountsStreamProvider).value ?? [];
    final archivedAccounts =
        ref.watch(archivedAccountsStreamProvider).value ?? [];
    final accounts = _showArchived ? archivedAccounts : activeAccounts;

    int liquidMinor = 0;
    Account? cashAccount;
    for (final acc in activeAccounts) {
      if (acc.type == 'bank' || acc.type == 'cash') {
        liquidMinor += acc.balanceMinor;
      }
      if (acc.type == 'cash' && cashAccount == null) {
        cashAccount = acc;
      }
    }
    final totalBalance = Money(
      liquidMinor,
      currency: ref.watch(preferencesStreamProvider).value?.currency ?? 'INR',
    );

    final tabs = ['Accounts', 'Activity', 'Split'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            WorkspaceHeader(
              eyebrow: 'WORKSPACE',
              title: 'Money',
              actions: _activeTab == 'Accounts'
                  ? [
                      const Spacer(),
                      FinGrowButton(
                        text: '+ Add account',
                        isFullWidth: false,
                        height: 36,
                        onPressed: () => _addForCurrentTab(context),
                      ),
                    ]
                  : null,
            ),


            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: themeState.pagePadding.left,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: tabs.map((tab) {
                    final isSelected = _activeTab == tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _activeTab = tab),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? washColor : fg.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? borderColor : fg.borderSubtle,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            tab,
                            style: FinGrowTypography.labelSmall.copyWith(
                              color: isSelected
                                  ? activeColor
                                  : fg.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 12),


            Expanded(
              child: switch (_activeTab) {
                'Activity' => const ActivityScreen(isEmbedded: true),
                'Split' => const SplitScreen(isEmbedded: true),
                _ => _buildAccountsView(
                  context: context,
                  totalBalance: totalBalance,
                  accounts: accounts,
                  activeAccounts: activeAccounts,
                  archivedAccounts: archivedAccounts,
                  cashAccount: cashAccount,
                  hideAmount: hideAmount,
                  themeState: themeState,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountsView({
    required BuildContext context,
    required Money totalBalance,
    required List<Account> accounts,
    required List<Account> activeAccounts,
    required List<Account> archivedAccounts,
    required Account? cashAccount,
    required bool hideAmount,
    required PortfolioThemeState themeState,
  }) {
    final fg = FinGrowPalette.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        themeState.pagePadding.left,
        4,
        themeState.pagePadding.right,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          FinGrowCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL LIQUID BALANCE',
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: fg.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                if (hideAmount)
                  Text(
                    '••••••••',
                    style: FinGrowTypography.financialLarge.copyWith(
                      fontSize: 32,
                      color: fg.textPrimary,
                    ),
                  )
                else
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: totalBalance.amountMinor),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                      MoneyFormatter.format(Money(value), hideAmount: false),
                      style: FinGrowTypography.financialLarge.copyWith(
                        fontSize: 32,
                        color: fg.textPrimary,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  'Across active bank and cash accounts.',
                  style: FinGrowTypography.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),


          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _showArchived
                    ? 'Archived accounts (${archivedAccounts.length})'
                    : 'Active accounts (${activeAccounts.length})',
                style: FinGrowTypography.headingSmall,
              ),
              TextButton(
                onPressed: () => setState(() => _showArchived = !_showArchived),
                child: Text(_showArchived ? 'Show active' : 'Show archived'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (accounts.isEmpty)
            FinGrowCard(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance_outlined,
                      size: 36,
                      color: FinGrowColors.slate,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _showArchived
                          ? 'No archived accounts.'
                          : 'No active accounts connected.',
                      style: FinGrowTypography.labelMedium,
                    ),
                    if (!_showArchived) ...[
                      const SizedBox(height: 14),
                      FinGrowButton(
                        text: '+ Add Account',
                        isFullWidth: false,
                        onPressed: () => _showAddAccountModal(context),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            for (final acc in accounts) ...[
              _buildAccountRowCard(context, acc, hideAmount),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _buildAccountRowCard(
    BuildContext context,
    Account acc,
    bool hideAmount,
  ) {
    final isLiability = acc.balanceMinor < 0;
    final fg = FinGrowPalette.of(context);
    return FinGrowCard(
      onTap: () => _showAccountDetails(context, acc),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [fg.primarySoft, fg.accentLight],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              acc.type == 'cash'
                  ? Icons.wallet_rounded
                  : (acc.type == 'investment'
                        ? Icons.show_chart_rounded
                        : Icons.account_balance_rounded),
              color: fg.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  acc.name,
                  style: FinGrowTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fg.textPrimary,
                  ),
                ),
                Text(
                  '${acc.institution}${acc.lastFour != null ? " •• ${acc.lastFour}" : ""}',
                  style: FinGrowTypography.caption.copyWith(
                    color: fg.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            MoneyFormatter.format(
              Money(acc.balanceMinor),
              hideAmount: hideAmount,
            ),
            style: FinGrowTypography.financialSmall.copyWith(
              color: isLiability ? fg.danger : fg.textPrimary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class AddAccountSheet extends ConsumerStatefulWidget {
  const AddAccountSheet({super.key});

  @override
  ConsumerState<AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends ConsumerState<AddAccountSheet> {
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');
  String _type = 'bank';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an account name')),
      );
      return;
    }

    final balanceMinor =
        _parseMinor(
          _balanceController.text,
          ref.read(preferencesStreamProvider).value?.currency ?? 'INR',
        ) ??
        0;
    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .addAccount(
            profileId: profileId,
            name: name,
            type: _type,
            institution: _institutionController.text.trim().isEmpty
                ? name
                : _institutionController.text.trim(),
            balanceMinor: balanceMinor,
          );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Account "$name" created successfully.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not create account: $e')));
      }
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
          FinGrowTextField(
            controller: _nameController,
            label: 'ACCOUNT NICKNAME',
            hintText: 'e.g. Salary Account, Emergency Savings',
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _institutionController,
            label: 'FINANCIAL INSTITUTION',
            hintText: 'e.g. HDFC Bank, Zerodha, Cash Drawer',
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _type,
            decoration: const InputDecoration(labelText: 'ACCOUNT TYPE'),
            items: const [
              DropdownMenuItem(
                value: 'bank',
                child: Text('Bank Checking / Savings'),
              ),
              DropdownMenuItem(
                value: 'cash',
                child: Text('Cash Wallet / Drawer'),
              ),
              DropdownMenuItem(
                value: 'investment',
                child: Text('Investment Portfolio'),
              ),
              DropdownMenuItem(
                value: 'crypto',
                child: Text('Crypto / Digital Asset'),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _type = val);
            },
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _balanceController,
            label: 'STARTING BALANCE (₹)',
            hintText: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: 'Create Account',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}

class AccountDetailsSheet extends ConsumerWidget {
  const AccountDetailsSheet({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(vaultSessionProvider);
    final hideAmount = session.isPrivacyMaskActive;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Institution: ${account.institution}',
                style: FinGrowTypography.bodySmall,
              ),
              Text(
                account.type.toUpperCase(),
                style: FinGrowTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            MoneyFormatter.format(
              Money(account.balanceMinor),
              hideAmount: hideAmount,
            ),
            style: FinGrowTypography.financialLarge.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: account.isArchived ? 'Unarchive Account' : 'Archive Account',
            variant: account.isArchived
                ? FinGrowButtonVariant.primary
                : FinGrowButtonVariant.secondary,
            onPressed: () async {
              await ref
                  .read(ledgerServiceProvider)
                  .updateAccount(
                    accountId: account.id,
                    name: account.name,
                    institution: account.institution,
                    isArchived: !account.isArchived,
                  );
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class CashReconciliationModal extends ConsumerStatefulWidget {
  const CashReconciliationModal({super.key, required this.cashAccount});

  final Account cashAccount;

  @override
  ConsumerState<CashReconciliationModal> createState() =>
      _CashReconciliationModalState();
}

class _CashReconciliationModalState
    extends ConsumerState<CashReconciliationModal> {
  final _countedController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _countedController.text =
        Money(
          widget.cashAccount.balanceMinor,
          currency: widget.cashAccount.currency,
        ).toMajor().toStringAsFixed(
          Money(
            widget.cashAccount.balanceMinor,
            currency: widget.cashAccount.currency,
          ).decimalDigits,
        );
  }

  @override
  void dispose() {
    _countedController.dispose();
    super.dispose();
  }

  Future<void> _handleReconcile() async {
    final countedMinor = _parseMinor(
      _countedController.text,
      widget.cashAccount.currency,
    );
    if (countedMinor == null || countedMinor < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid cash amount')),
      );
      return;
    }

    final profileId =
        ref.read(activeProfileIdProvider) ?? widget.cashAccount.profileId;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .reconcileCash(
            accountId: widget.cashAccount.id,
            countedMinor: countedMinor,
            profileId: profileId,
            reason: 'Physical cash reconciliation',
          );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cash reconciled to ${Money(countedMinor, currency: widget.cashAccount.currency).formatted}.',
            ),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Reconciliation failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledgerMinor = widget.cashAccount.balanceMinor;
    final countedMinor =
        _parseMinor(_countedController.text, widget.cashAccount.currency) ??
        ledgerMinor;
    final variance = countedMinor - ledgerMinor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Physically count your banknotes and coins. FinGrow will generate an adjusting ledger entry for any variance so your records match reality.',
            style: FinGrowTypography.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current ledger balance:',
                style: FinGrowTypography.bodySmall,
              ),
              Text(
                MoneyFormatter.format(Money(ledgerMinor)),
                style: FinGrowTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FinGrowTextField(
            controller: _countedController,
            label: 'PHYSICALLY COUNTED CASH (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          if (variance != 0)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: variance > 0
                    ? FinGrowColors.successLight
                    : FinGrowColors.dangerLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    variance > 0
                        ? Icons.add_circle_outline_rounded
                        : Icons.remove_circle_outline_rounded,
                    size: 16,
                    color: variance > 0
                        ? const Color(0xFF2E6F40)
                        : const Color(0xFFCD1C18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Variance: ${variance > 0 ? '+' : ''}${MoneyFormatter.format(Money(variance))}',
                    style: TextStyle(
                      color: variance > 0
                          ? const Color(0xFF2E6F40)
                          : const Color(0xFFCD1C18),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          FinGrowButton(
            text: 'Reconcile Physical Cash',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleReconcile,
          ),
        ],
      ),
    );
  }
}
