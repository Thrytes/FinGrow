import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/native/notification_listener_channel.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import 'notification_parser.dart';

class CaptureInboxScreen extends ConsumerStatefulWidget {
  const CaptureInboxScreen({super.key});

  @override
  ConsumerState<CaptureInboxScreen> createState() => _CaptureInboxScreenState();
}

class _CaptureInboxScreenState extends ConsumerState<CaptureInboxScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationAccessStatusProvider);
    }
  }

  Future<void> _openNotificationSettings() async {
    await ref
        .read(nativeNotificationServiceProvider)
        .openNotificationAccessSettings();
  }

  Future<void> _importSharedText() async {
    final service = ref.read(nativeNotificationServiceProvider);
    final text = (await service.checkSharedText())?.trim();
    if (text == null || text.isEmpty) {
      _showMessage(
        'No shared text is waiting. Share a transaction alert into FinGrow first.',
      );
      return;
    }
    final parsed = NotificationParser.parse(
      title: 'Shared transaction message',
      body: text,
      packageName: 'shared.text',
    );
    if (parsed == null) {
      _showMessage(
        'This message did not look like a supported payment alert. The text was not saved.',
      );
      return;
    }
    final db = ref.read(databaseProvider);
    await db
        .into(db.notificationCandidates)
        .insert(
          NotificationCandidatesCompanion.insert(
            id: const Uuid().v4(),
            packageName: 'Shared message',
            title: 'Shared transaction message',
            body: text,
            postTime: DateTime.now(),
            extractedAmountMinor: drift.Value(parsed.amountMinor),
            extractedMerchant: drift.Value(parsed.merchant),
            extractedDirection: drift.Value(parsed.direction),
            extractedAccountSuffix: drift.Value(parsed.accountSuffix),
            refId: drift.Value(parsed.referenceId),
          ),
        );
    _showMessage(
      'Added to review. Check the amount and account before saving.',
    );
  }

  Future<void> _reviewCandidate(NotificationCandidate candidate) async {
    final accounts =
        ref.read(accountsStreamProvider).value ?? const <Account>[];
    if (accounts.isEmpty) {
      _showMessage('Add an account before recording a captured transaction.');
      return;
    }
    Account? matchedAccount;
    for (final account in accounts) {
      if (candidate.extractedAccountSuffix != null &&
          account.lastFour == candidate.extractedAccountSuffix) {
        matchedAccount = account;
        break;
      }
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CandidateReviewSheet(
        candidate: candidate,
        accounts: accounts,
        initialAccountId: matchedAccount?.id ?? accounts.first.id,
        hideAmount: ref.read(vaultSessionProvider).isPrivacyMaskActive,
        onSave: (accountId, amountMinor, type, category, merchant) async {
          final account = accounts.firstWhere((item) => item.id == accountId);
          await ref
              .read(ledgerServiceProvider)
              .confirmCandidate(
                candidateId: candidate.id,
                profileId:
                    ref.read(activeProfileIdProvider) ?? account.profileId,
                accountId: accountId,
                amountMinor: amountMinor,
                type: type,
                category: category,
                merchant: merchant,
              );
        },
      ),
    );
    if (saved == true) {
      _showMessage('Transaction reviewed and added to your ledger.');
    }
  }

  Future<void> _dismissCandidate(String candidateId) async {
    try {
      await ref.read(ledgerServiceProvider).dismissCandidate(candidateId);
    } catch (error) {
      _showMessage('Could not dismiss this item: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(vaultSessionProvider);
    final candidatesAsync = ref.watch(notificationCandidatesStreamProvider);
    final accessAsync = ref.watch(notificationAccessStatusProvider);
    final transactions =
        ref.watch(transactionsStreamProvider).value ?? const <Transaction>[];
    final accessGranted = accessAsync.value ?? false;

    return Scaffold(
      backgroundColor: FinGrowPalette.of(context).background,
      appBar: AppBar(title: const Text('Capture inbox')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: FinGrowColors.primaryNavy,
                boxShadow: [
                  BoxShadow(
                    color: FinGrowColors.primaryRoyalBlue.withValues(
                      alpha: 0.15,
                    ),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PRIVATE CAPTURE',
                    style: FinGrowTypography.labelSmall.copyWith(
                      color: Colors.white70,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Review first. Save when it’s right.',
                    style: FinGrowTypography.headingLarge.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Payment alerts become drafts. You choose the account and category before anything enters your ledger.',
                    style: FinGrowTypography.bodySmall.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _CaptureBadge(
                        label: accessAsync.isLoading
                            ? 'Checking access…'
                            : accessGranted
                            ? 'Notification access on'
                            : 'Notification access off',
                      ),
                      _CaptureBadge(
                        label:
                            '${candidatesAsync.value?.length ?? 0} drafts waiting',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FinGrowButton(
                    text: accessGranted
                        ? 'Manage notification access'
                        : 'Enable notification access',
                    icon: const Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                    ),
                    onPressed: _openNotificationSettings,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed: _importSharedText,
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text('Review shared transaction text'),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PENDING REVIEW',
                    style: FinGrowTypography.labelSmall.copyWith(
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${candidatesAsync.value?.length ?? 0}',
                  style: FinGrowTypography.labelMedium.copyWith(
                    color: FinGrowColors.primaryRoyalBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            candidatesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => FinGrowCard(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'The review queue could not load. Your encrypted records are safe.',
                  style: FinGrowTypography.bodySmall,
                ),
              ),
              data: (candidates) {
                if (candidates.isEmpty) {
                  return FinGrowCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.mark_email_read_outlined,
                          size: 36,
                          color: FinGrowColors.primaryRoyalBlue,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Nothing waiting for review',
                          style: FinGrowTypography.headingSmall,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          accessGranted
                              ? 'Supported payment alerts will be added here while the vault is open.'
                              : 'Turn on notification access or share a transaction message to create a review draft.',
                          style: FinGrowTypography.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final candidate in candidates)
                      _CandidateCard(
                        candidate: candidate,
                        hideAmount: session.isPrivacyMaskActive,
                        isDuplicate: transactions.any((transaction) {
                          final direction =
                              candidate.extractedDirection == 'credit'
                              ? 'income'
                              : 'expense';
                          final minutes = transaction.occurredAt
                              .difference(candidate.postTime)
                              .inMinutes
                              .abs();
                          return transaction.amountMinor ==
                                  candidate.extractedAmountMinor &&
                              transaction.type == direction &&
                              minutes <= 10;
                        }),
                        onReview: () => _reviewCandidate(candidate),
                        onDismiss: () => _dismissCandidate(candidate.id),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidateReviewSheet extends StatefulWidget {
  const _CandidateReviewSheet({
    required this.candidate,
    required this.accounts,
    required this.initialAccountId,
    required this.hideAmount,
    required this.onSave,
  });
  final NotificationCandidate candidate;
  final List<Account> accounts;
  final String initialAccountId;
  final bool hideAmount;
  final Future<void> Function(
    String accountId,
    int amountMinor,
    String type,
    String category,
    String merchant,
  )
  onSave;

  @override
  State<_CandidateReviewSheet> createState() => _CandidateReviewSheetState();
}

class _CandidateReviewSheetState extends State<_CandidateReviewSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late String _accountId;
  late String _type;
  String _category = 'Other';
  bool _saving = false;
  bool _showAmount = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: ((widget.candidate.extractedAmountMinor ?? 0) / 100)
          .toStringAsFixed(2),
    );
    _merchantController = TextEditingController(
      text: widget.candidate.extractedMerchant ?? '',
    );
    _accountId = widget.initialAccountId;
    _type = widget.candidate.extractedDirection == 'credit'
        ? 'income'
        : 'expense';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    super.dispose();
  }

  int? _parseAmount(String input) {
    final value = input.trim().replaceAll(',', '');
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    final major = int.tryParse(parts.first);
    if (major == null) return null;
    return major * 100 +
        (parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0')));
  }

  Future<void> _save() async {
    final amountMinor = _parseAmount(_amountController.text);
    final merchant = _merchantController.text.trim();
    if (amountMinor == null || amountMinor <= 0 || merchant.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check the merchant and enter a valid amount.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(_accountId, amountMinor, _type, _category, merchant);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save review: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Review transaction', style: FinGrowTypography.headingMedium),
            const SizedBox(height: 4),
            Text(
              'Captured from ${widget.candidate.packageName}',
              style: FinGrowTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              obscureText: widget.hideAmount && !_showAmount,
              decoration: InputDecoration(
                labelText: 'AMOUNT',
                prefixText: '₹ ',
                filled: true,
                suffixIcon: widget.hideAmount
                    ? IconButton(
                        tooltip: _showAmount ? 'Hide amount' : 'Show amount',
                        onPressed: () =>
                            setState(() => _showAmount = !_showAmount),
                        icon: Icon(
                          _showAmount
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _merchantController,
              decoration: const InputDecoration(
                labelText: 'MERCHANT / SOURCE',
                filled: true,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'TRANSACTION TYPE',
                filled: true,
              ),
              items: const [
                DropdownMenuItem(value: 'expense', child: Text('Expense')),
                DropdownMenuItem(
                  value: 'income',
                  child: Text('Income / refund'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _accountId,
              decoration: const InputDecoration(
                labelText: 'ACCOUNT',
                filled: true,
              ),
              items: widget.accounts
                  .map(
                    (account) => DropdownMenuItem(
                      value: account.id,
                      child: Text(account.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _accountId = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'CATEGORY',
                filled: true,
              ),
              items:
                  const [
                        'Other',
                        'Food & dining',
                        'Shopping',
                        'Transport',
                        'Bills',
                        'Income',
                      ]
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            if (widget.candidate.extractedAccountSuffix != null) ...[
              const SizedBox(height: 8),
              Text(
                'Alert references account ending ${widget.candidate.extractedAccountSuffix}. Confirm the account above.',
                style: FinGrowTypography.labelSmall,
              ),
            ],
            const SizedBox(height: 18),
            FinGrowButton(
              text: 'Confirm and add',
              isLoading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    ),
  );
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.candidate,
    required this.hideAmount,
    required this.isDuplicate,
    required this.onReview,
    required this.onDismiss,
  });
  final NotificationCandidate candidate;
  final bool hideAmount;
  final bool isDuplicate;
  final VoidCallback onReview;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final isCredit = candidate.extractedDirection == 'credit';
    final amount = candidate.extractedAmountMinor ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FinGrowCard(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDuplicate) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: FinGrowColors.warningLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: FinGrowColors.warningBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 15,
                      color: FinGrowColors.warning,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Similar transaction exists nearby',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: FinGrowColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isCredit
                        ? FinGrowColors.successLight
                        : FinGrowColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isCredit
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: isCredit
                        ? FinGrowColors.success
                        : FinGrowColors.primaryRoyalBlue,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate.extractedMerchant ?? candidate.title,
                        style: FinGrowTypography.headingSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${candidate.packageName} · ${candidate.postTime.day}/${candidate.postTime.month} ${candidate.postTime.hour.toString().padLeft(2, '0')}:${candidate.postTime.minute.toString().padLeft(2, '0')}',
                        style: FinGrowTypography.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  MoneyFormatter.format(Money(amount), hideAmount: hideAmount),
                  style: FinGrowTypography.financialSmall.copyWith(
                    color: isCredit
                        ? FinGrowColors.success
                        : FinGrowColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: FinGrowButton(
                    text: 'Review',
                    height: 42,
                    onPressed: onReview,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FinGrowButton(
                    text: 'Ignore',
                    variant: FinGrowButtonVariant.outlined,
                    height: 42,
                    onPressed: onDismiss,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptureBadge extends StatelessWidget {
  const _CaptureBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white24),
    ),
    child: Text(
      label,
      style: FinGrowTypography.labelSmall.copyWith(color: Colors.white),
    ),
  );
}
