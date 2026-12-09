import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_providers.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_text_field.dart';

int? _parseMinor(String value) {
  final text = value.trim().replaceAll(',', '');
  if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  final major = int.tryParse(parts.first);
  if (major == null) return null;
  final minor = parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0'));
  return major * 100 + minor;
}

class AddSubscriptionSheet extends ConsumerStatefulWidget {
  const AddSubscriptionSheet({super.key});

  @override
  ConsumerState<AddSubscriptionSheet> createState() =>
      _AddSubscriptionSheetState();
}

class _AddSubscriptionSheetState extends ConsumerState<AddSubscriptionSheet> {
  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  String _frequency = 'monthly';
  DateTime? _nextRenewalAt;
  bool _saving = false;

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _chooseRenewalDate() async {
    final today = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _nextRenewalAt ?? today,
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year + 10),
      helpText: 'Next renewal',
    );
    if (value != null) setState(() => _nextRenewalAt = value);
  }

  Future<void> _save() async {
    final profileId = ref.read(activeProfileIdProvider);
    final amountMinor = _parseMinor(_amountController.text);
    if (profileId == null ||
        _merchantController.text.trim().isEmpty ||
        amountMinor == null ||
        amountMinor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and valid amount.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .addSubscription(
            profileId: profileId,
            merchant: _merchantController.text,
            amountMinor: amountMinor,
            frequency: _frequency,
            nextRenewalAt: _nextRenewalAt,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this payment.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinGrowTextField(
            controller: _merchantController,
            label: 'NAME',
            hintText: 'Streaming, phone plan, rent…',
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _amountController,
            label: 'AMOUNT (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 14),
          Text('FREQUENCY', style: FinGrowTypography.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'monthly', label: Text('Monthly')),
              ButtonSegment(value: 'yearly', label: Text('Yearly')),
            ],
            selected: {_frequency},
            onSelectionChanged: (value) =>
                setState(() => _frequency = value.first),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _chooseRenewalDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              _nextRenewalAt == null
                  ? 'Add next renewal date'
                  : 'Next renewal · ${MaterialLocalizations.of(context).formatMediumDate(_nextRenewalAt!)}',
            ),
          ),
          const SizedBox(height: 18),
          FinGrowButton(
            text: 'Save payment',
            isLoading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class AddEmiSheet extends ConsumerStatefulWidget {
  const AddEmiSheet({super.key});

  @override
  ConsumerState<AddEmiSheet> createState() => _AddEmiSheetState();
}

class _AddEmiSheetState extends ConsumerState<AddEmiSheet> {
  final _nameController = TextEditingController();
  final _principalController = TextEditingController();
  final _outstandingController = TextEditingController();
  final _interestController = TextEditingController();
  final _monthlyController = TextEditingController();
  DateTime? _nextDueAt;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _principalController.dispose();
    _outstandingController.dispose();
    _interestController.dispose();
    _monthlyController.dispose();
    super.dispose();
  }

  Future<void> _chooseDueDate() async {
    final today = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _nextDueAt ?? today,
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year + 10),
      helpText: 'Next EMI date',
    );
    if (value != null) setState(() => _nextDueAt = value);
  }

  Future<void> _save() async {
    final profileId = ref.read(activeProfileIdProvider);
    final principalMinor = _parseMinor(_principalController.text);
    final outstandingMinor = _parseMinor(_outstandingController.text);
    final monthlyEmiMinor = _parseMinor(_monthlyController.text);
    final rate = double.tryParse(_interestController.text.trim());
    if (profileId == null ||
        _nameController.text.trim().isEmpty ||
        principalMinor == null ||
        outstandingMinor == null ||
        monthlyEmiMinor == null ||
        rate == null ||
        rate < 0 ||
        rate > 100 ||
        _nextDueAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete the loan details.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(ledgerServiceProvider)
          .addEmi(
            profileId: profileId,
            name: _nameController.text,
            principalMinor: principalMinor,
            outstandingMinor: outstandingMinor,
            annualInterestBps: (rate * 100).round(),
            monthlyEmiMinor: monthlyEmiMinor,
            nextDueAt: _nextDueAt!,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this loan.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinGrowTextField(controller: _nameController, label: 'LOAN NAME'),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _principalController,
            label: 'ORIGINAL PRINCIPAL (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _outstandingController,
            label: 'OUTSTANDING (₹)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinGrowTextField(
                  controller: _monthlyController,
                  label: 'MONTHLY EMI (₹)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FinGrowTextField(
                  controller: _interestController,
                  label: 'RATE (%/YR)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _chooseDueDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              _nextDueAt == null
                  ? 'Add next due date'
                  : 'Next due · ${MaterialLocalizations.of(context).formatMediumDate(_nextDueAt!)}',
            ),
          ),
          const SizedBox(height: 18),
          FinGrowButton(
            text: 'Save loan',
            isLoading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
