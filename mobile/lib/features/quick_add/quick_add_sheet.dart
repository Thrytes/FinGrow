import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_chip.dart';

void showQuickAddSheet(BuildContext context) {
  showFinGrowBottomSheet(
    context: context,
    title: 'Quick Add',
    child: const QuickAddContent(),
  );
}

class QuickAddContent extends ConsumerStatefulWidget {
  const QuickAddContent({super.key});

  @override
  ConsumerState<QuickAddContent> createState() => _QuickAddContentState();
}

class _QuickAddContentState extends ConsumerState<QuickAddContent> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedType = 'expense';
  String _selectedCategory = 'Food';
  String? _selectedAccountId;
  String? _fromAccountId;
  String? _toAccountId;
  bool _isSaving = false;

  static const List<String> _quickCategories = [
    'Food',
    'Tea & Coffee',
    'Groceries',
    'Transport',
    'Fuel',
    'Shopping',
    'Bills & Utilities',
    'Entertainment',
    'Health',
    'Cash Withdrawal',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final text = _amountController.text.trim();
    final double? major = double.tryParse(text);
    if (major == null || major <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final accounts = ref.read(accountsStreamProvider).value ?? [];
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active account found. Set up vault first.')),
      );
      return;
    }

    final int minor = Money.fromMajor(
      major,
      currency: accounts.first.currency,
    ).amountMinor;

    final profileId = ref.read(activeProfileIdProvider) ?? accounts.first.profileId;
    final ledger = ref.read(ledgerServiceProvider);

    setState(() => _isSaving = true);

    try {
      if (_selectedType == 'transfer') {
        final fromId = _fromAccountId ?? accounts.first.id;
        final toId = _toAccountId ?? (accounts.length > 1 ? accounts[1].id : accounts.first.id);

        if (fromId == toId) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transfers require different From and To accounts.')),
          );
          return;
        }

        await ledger.recordTransfer(
          profileId: profileId,
          fromAccountId: fromId,
          toAccountId: toId,
          amountMinor: minor,
          notes: _noteController.text.trim().isNotEmpty
              ? _noteController.text.trim()
              : (_selectedCategory == 'Cash Withdrawal' ? 'ATM Cash Withdrawal' : 'Transfer'),
        );
      } else if (_selectedType == 'income') {
        final targetAccId = _selectedAccountId ?? accounts.first.id;

        await ledger.recordIncome(
          profileId: profileId,
          accountId: targetAccId,
          amountMinor: minor,
          category: _selectedCategory,
          merchant: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
          notes: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
        );
      } else {

        final targetAccId = _selectedAccountId ?? accounts.first.id;

        await ledger.recordExpense(
          profileId: profileId,
          accountId: targetAccId,
          amountMinor: minor,
          category: _selectedCategory,
          merchant: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
          notes: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Recorded: ${Money(minor).formatted} ($_selectedCategory)'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).value ?? [];

    if (accounts.isNotEmpty) {
      _selectedAccountId ??= accounts.first.id;
      _fromAccountId ??= accounts.first.id;
      if (_toAccountId == null) {
        if (accounts.length > 1) {
          _toAccountId = accounts[1].id;
        } else {
          _toAccountId = accounts.first.id;
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FinGrowChip(
                  key: const Key('quick_add_type_expense'),
                  label: 'Expense',
                  isSelected: _selectedType == 'expense',
                  onTap: () => setState(() => _selectedType = 'expense'),
                ),
                const SizedBox(width: 8),
                FinGrowChip(
                  key: const Key('quick_add_type_income'),
                  label: 'Income',
                  isSelected: _selectedType == 'income',
                  onTap: () => setState(() => _selectedType = 'income'),
                ),
                const SizedBox(width: 8),
                FinGrowChip(
                  key: const Key('quick_add_type_transfer'),
                  label: 'Transfer',
                  isSelected: _selectedType == 'transfer',
                  onTap: () => setState(() => _selectedType = 'transfer'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),


          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: FinGrowColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: FinGrowColors.border, width: 1),
            ),
            child: Row(
              children: [
                Text(
                  '₹',
                  style: FinGrowTypography.displayLarge.copyWith(
                    color: FinGrowColors.primaryRoyalBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('quick_add_amount_field'),
                    controller: _amountController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: FinGrowTypography.displayLarge.copyWith(
                      color: FinGrowColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),


          if (_selectedType != 'transfer') ...[
            Text(
              'CATEGORY',
              style: FinGrowTypography.labelSmall.copyWith(
                color: FinGrowColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickCategories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return FinGrowChip(
                  key: Key('quick_add_category_$cat'),
                  label: cat,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
          ],


          if (_selectedType == 'transfer') ...[

            if (accounts.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                key: const Key('quick_add_from_account_dropdown'),
                value: _fromAccountId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: FinGrowPalette.of(context).surface,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  labelText: 'From Account',
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text('${acc.name} (${Money(acc.balanceMinor).formatted})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _fromAccountId = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('quick_add_to_account_dropdown'),
                value: _toAccountId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: FinGrowPalette.of(context).surface,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  labelText: 'To Account',
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text('${acc.name} (${Money(acc.balanceMinor).formatted})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _toAccountId = val);
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
          ] else ...[

            if (accounts.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                key: const Key('quick_add_account_dropdown'),
                value: _selectedAccountId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: FinGrowPalette.of(context).surface,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  labelText: 'Account',
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text('${acc.name} (${Money(acc.balanceMinor).formatted})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedAccountId = val);
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
          ],


          TextField(
            key: const Key('quick_add_note_field'),
            controller: _noteController,
            style: FinGrowTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Optional note or merchant (e.g. Starbucks)',
              prefixIcon: Icon(Icons.edit_note_rounded, size: 20, color: FinGrowColors.textSecondary),
              filled: true,
              fillColor: FinGrowPalette.of(context).surface,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),


          FinGrowButton(
            key: const Key('quick_add_save_button'),
            text: _isSaving ? 'Recording...' : 'Save Transaction',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
