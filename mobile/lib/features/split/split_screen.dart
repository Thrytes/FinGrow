import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/money/split_calculator.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/encryption/vault_backup_channel.dart';
import '../../core/widgets/fin_grow_backdrop.dart';

class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key, this.isEmbedded = false});

  final bool isEmbedded;

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  String? _selectedGroupId;

  Future<void> _createGroup() async {
    final profileId = ref.read(activeProfileIdProvider);
    if (profileId == null) return;
    final groupId = await showFinGrowBottomSheet<String>(
      context: context,
      title: 'Create a group',
      child: CreateSplitGroupSheet(
        profileId: profileId,
        ownerName: ref.read(vaultSessionProvider).activeUserName,
      ),
    );
    if (groupId != null && mounted) setState(() => _selectedGroupId = groupId);
  }

  Future<void> _addExpense(SplitGroup group, List<String> members) async {
    await showFinGrowBottomSheet<void>(
      context: context,
      title: 'Add shared expense',
      child: AddSplitExpenseSheet(
        members: members,
        onExpenseAdded:
            (title, amountMinor, category, paidBy, participants) async {
              final allocations = SplitCalculator.divide(
                amountMinor: amountMinor,
                participants: participants
                    .map((name) => SplitParticipant(name: name))
                    .toList(),
              );
              final db = ref.read(databaseProvider);
              await db
                  .into(db.splitExpenses)
                  .insert(
                    SplitExpensesCompanion.insert(
                      id: const Uuid().v4(),
                      groupId: group.id,
                      title: title,
                      amountMinor: amountMinor,
                      category: drift.Value(category),
                      paidByName: paidBy,
                      occurredAt: DateTime.now(),
                      sharesJson: drift.Value(
                        jsonEncode([
                          for (final share in allocations)
                            {
                              'name': share.name,
                              'amountMinor': share.allocatedMinor,
                            },
                        ]),
                      ),
                    ),
                  );
            },
      ),
    );
  }

  Future<void> _markSettled(List<SplitExpense> openExpenses) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark this group settled?'),
        content: const Text(
          'This records that all transfers in the settlement plan have been completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not yet'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mark settled'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final db = ref.read(databaseProvider);
    final settledAt = DateTime.now();
    await db.transaction(() async {
      for (final expense in openExpenses) {
        await (db.update(db.splitExpenses)
              ..where((row) => row.id.equals(expense.id)))
            .write(SplitExpensesCompanion(settledAt: drift.Value(settledAt)));
      }
    });
  }

  Future<void> _exportCsv(SplitGroup group, List<SplitExpense> expenses) async {
    final buffer = StringBuffer();
    buffer.writeln('Date,Title,Category,Paid By,Amount,Settled');
    for (final exp in expenses) {
      final date = '${exp.occurredAt.year}-${exp.occurredAt.month.toString().padLeft(2, '0')}-${exp.occurredAt.day.toString().padLeft(2, '0')}';
      final title = _sanitizeCsvCell(exp.title);
      final category = _sanitizeCsvCell(exp.category);
      final paidBy = _sanitizeCsvCell(exp.paidByName);
      final amount = (exp.amountMinor / 100.0).toStringAsFixed(2);
      final settled = exp.settledAt != null ? 'Yes' : 'No';
      buffer.writeln('$date,$title,$category,$paidBy,$amount,$settled');
    }
    final content = buffer.toString();
    final fileName = 'split_${group.name.replaceAll(RegExp(r'\s+'), '_')}_expenses.csv';
    try {
      final saved = await VaultBackupChannel.save(fileName: fileName, content: content);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(saved == null ? 'Export cancelled.' : 'Exported $saved.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    }
  }

  String _sanitizeCsvCell(String value) {
    var val = value.trim();

    if (val.startsWith('=') || val.startsWith('+') || val.startsWith('-') || val.startsWith('@')) {
      val = "'$val";
    }
    if (val.contains(',') || val.contains('"') || val.contains('\n')) {
      val = '"${val.replaceAll('"', '""')}"';
    }
    return val;
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(splitGroupsStreamProvider);
    final session = ref.watch(vaultSessionProvider);

    final content = groupsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _SplitMessage(
        icon: Icons.sync_problem_rounded,
        title: 'Groups could not load',
        detail: 'Your local records are safe. Reopen this screen to try again.',
      ),
      data: (groups) {
        if (groups.isEmpty) return _emptyGroups();
        final group = groups.firstWhere(
          (item) => item.id == _selectedGroupId,
          orElse: () => groups.first,
        );
        final members = _membersFor(group);
        final expensesAsync = ref.watch(
          splitExpensesStreamProvider(group.id),
        );
        return expensesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _SplitMessage(
            icon: Icons.sync_problem_rounded,
            title: 'Group expenses could not load',
            detail: 'Your local records are safe. Reopen this group to try again.',
          ),
          data: (expenses) => _groupContent(
            group: group,
            groups: groups,
            members: members,
            expenses: expenses,
            hideAmount: session.isPrivacyMaskActive,
            ownerName: session.activeUserName,
          ),
        );
      },
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: FinGrowPalette.of(context).background,
      appBar: AppBar(
        title: const Text('Split expenses'),
        actions: [
          IconButton(
            tooltip: 'Create group',
            icon: const Icon(Icons.group_add_outlined),
            onPressed: _createGroup,
          ),
        ],
      ),
      body: FinGrowBackdrop(
        style: FinGrowBackdropStyle.split,
        child: SafeArea(child: content),
      ),
    );
  }

  Widget _emptyGroups() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
    children: [
      _SplitHero(
        title: 'Good plans stay simple.',
        subtitle: 'Keep trip, home and dinner expenses together, then see the fewest transfers needed to settle up.',
      ),
      const SizedBox(height: 16),
      FinGrowCard(
        padding: const EdgeInsets.all(26),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: FinGrowColors.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups_2_outlined,
                color: FinGrowColors.primaryRoyalBlue,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Start your first group',
              style: FinGrowTypography.headingMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Create a private group on this device, add the people sharing costs and log the first bill.',
              style: FinGrowTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FinGrowButton(
              text: 'Create a group',
              icon: const Icon(Icons.add_rounded),
              onPressed: _createGroup,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _groupContent({
    required SplitGroup group,
    required List<SplitGroup> groups,
    required List<String> members,
    required List<SplitExpense> expenses,
    required bool hideAmount,
    required String ownerName,
  }) {
    final openExpenses = expenses
        .where((expense) => expense.settledAt == null)
        .toList();
    final totalAllTime = expenses.fold<int>(
      0,
      (sum, expense) => sum + expense.amountMinor,
    );
    final balances = {for (final member in members) member: 0};
    for (final expense in openExpenses) {
      balances[expense.paidByName] =
          (balances[expense.paidByName] ?? 0) + expense.amountMinor;
      final shares = _savedShares(expense, members);
      for (final share in shares) {
        balances[share.name] =
            (balances[share.name] ?? 0) - share.allocatedMinor;
      }
    }
    final settlements = SplitCalculator.simplifyDebts(balances);
    final perPerson = members.isEmpty ? 0 : totalAllTime ~/ members.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        _SplitHero(
          title: 'Shared costs, sorted.',
          subtitle: 'See who paid, each person’s exact share, and a clear path to settle.',
          memberCount: members.length,
          groupName: group.name,
        ),
        const SizedBox(height: 14),
        if (groups.length > 1)
          DropdownButtonFormField<String>(
            value: group.id,
            decoration: InputDecoration(
              labelText: 'GROUP',
              filled: true,
              fillColor: FinGrowPalette.of(context).surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            items: groups
                .map(
                  (item) =>
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                )
                .toList(),
            onChanged: (id) => setState(() => _selectedGroupId = id),
          ),
        if (groups.length > 1) const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SplitMetric(
                label: 'TOTAL LOGGED',
                value: MoneyFormatter.format(
                  Money(totalAllTime),
                  hideAmount: hideAmount,
                ),
                tint: FinGrowColors.surfaceSecondary,
                accent: FinGrowColors.primaryRoyalBlue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SplitMetric(
                label: 'EQUAL SHARE AVG.',
                value: MoneyFormatter.format(
                  Money(perPerson),
                  hideAmount: hideAmount,
                ),
                tint: FinGrowColors.pastelAquaBg,
                accent: FinGrowColors.pastelAquaText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FinGrowCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: FinGrowColors.primaryRoyalBlue,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Balances to settle',
                    style: FinGrowTypography.headingSmall,
                  ),
                  const Spacer(),
                  Text(
                    '${openExpenses.length} open',
                    style: FinGrowTypography.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < members.length; index++) ...[
                if (index > 0) const Divider(height: 18),
                _MemberBalanceRow(
                  name: members[index],
                  isYou:
                      members[index].toLowerCase() == ownerName.toLowerCase(),
                  amountMinor: balances[members[index]] ?? 0,
                  hideAmount: hideAmount,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        FinGrowCard(
          backgroundColor: FinGrowColors.pastelAquaBg,
          borderColor: FinGrowColors.pastelAquaBorder,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.handshake_outlined,
                    color: FinGrowColors.pastelAquaText,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Settlement plan',
                      style: FinGrowTypography.headingSmall.copyWith(
                        color: FinGrowColors.pastelAquaText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (settlements.isEmpty)
                Text(
                  openExpenses.isEmpty
                      ? 'You’re all settled. Add a bill when the next one comes in.'
                      : 'Everyone is even so far.',
                  style: FinGrowTypography.bodyMedium,
                )
              else
                for (final settlement in settlements)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${settlement.fromName} pays ${MoneyFormatter.format(Money(settlement.amountMinor), hideAmount: hideAmount)} to ${settlement.toName}',
                      style: FinGrowTypography.bodyMedium.copyWith(
                        color: FinGrowColors.textPrimary,
                      ),
                    ),
                  ),
              if (settlements.isNotEmpty) ...[
                const SizedBox(height: 8),
                FinGrowButton(
                  text: 'I’ve completed these transfers',
                  variant: FinGrowButtonVariant.secondary,
                  onPressed: () => _markSettled(openExpenses),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text('Expenses', style: FinGrowTypography.headingMedium),
            ),
            if (expenses.isNotEmpty) ...[
              IconButton(
                icon: const Icon(Icons.file_download_outlined, size: 20),
                tooltip: 'Export CSV',
                onPressed: () => _exportCsv(group, expenses),
              ),
              const SizedBox(width: 4),
            ],
            TextButton.icon(
              onPressed: () => _addExpense(group, members),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add expense'),
            ),
          ],
        ),
        if (expenses.isEmpty)
          FinGrowCard(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No shared bills yet. Add one and choose who took part.',
              style: FinGrowTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final expense in expenses)
            _SplitExpenseRow(
              expense: expense,
              hideAmount: hideAmount,
              members: members,
            ),
        const SizedBox(height: 8),
        Text(
          'Split groups are stored privately in this vault. Member names and balances are not shared automatically.',
          style: FinGrowTypography.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  List<String> _membersFor(SplitGroup group) {
    try {
      final values = (jsonDecode(group.membersJson) as List<dynamic>)
          .map(
            (member) => member is String
                ? member
                : (member as Map)['name'] as String? ?? '',
          )
          .map((name) => name.trim())
          .where((name) => name.isNotEmpty)
          .toList();
      return values.isEmpty ? ['You'] : values;
    } catch (_) {
      return ['You'];
    }
  }

  List<SplitResult> _savedShares(SplitExpense expense, List<String> members) {
    final json = expense.sharesJson;
    if (json != null) {
      try {
        final values = jsonDecode(json) as List<dynamic>;
        return values.map((value) {
          final share = value as Map<String, dynamic>;
          return SplitResult(
            name: share['name'] as String,
            allocatedMinor: share['amountMinor'] as int,
          );
        }).toList();
      } catch (_) {

      }
    }
    return SplitCalculator.divide(
      amountMinor: expense.amountMinor,
      participants: members
          .map((name) => SplitParticipant(name: name))
          .toList(),
    );
  }
}

class CreateSplitGroupSheet extends ConsumerStatefulWidget {
  const CreateSplitGroupSheet({
    super.key,
    required this.profileId,
    required this.ownerName,
  });
  final String profileId;
  final String ownerName;

  @override
  ConsumerState<CreateSplitGroupSheet> createState() =>
      _CreateSplitGroupSheetState();
}

class _CreateSplitGroupSheetState extends ConsumerState<CreateSplitGroupSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _membersController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _membersController = TextEditingController(text: widget.ownerName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _membersController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final members = _membersController.text
        .split(RegExp(r'[,\n]'))
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    if (name.isEmpty || members.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a group name and at least two members.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final id = const Uuid().v4();
      await ref
          .read(databaseProvider)
          .into(ref.read(databaseProvider).splitGroups)
          .insert(
            SplitGroupsCompanion.insert(
              id: id,
              profileId: widget.profileId,
              name: name,
              membersJson: jsonEncode(
                members.map((member) => {'name': member}).toList(),
              ),
            ),
          );
      if (mounted) Navigator.of(context).pop(id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create group: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinGrowTextField(
          controller: _nameController,
          label: 'GROUP NAME',
          hintText: 'Weekend in Goa',
        ),
        const SizedBox(height: 14),
        FinGrowTextField(
          controller: _membersController,
          label: 'MEMBERS',
          hintText: 'Your name, then add names separated by commas',
          maxLines: 3,
        ),
        const SizedBox(height: 8),
        Text(
          'This creates a local group in your private vault. You can add expenses after saving.',
          style: FinGrowTypography.bodySmall,
        ),
        const SizedBox(height: 18),
        FinGrowButton(
          text: 'Create group',
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

class AddSplitExpenseSheet extends StatefulWidget {
  const AddSplitExpenseSheet({
    super.key,
    required this.members,
    required this.onExpenseAdded,
  });
  final List<String> members;
  final Future<void> Function(
    String title,
    int amountMinor,
    String category,
    String paidBy,
    List<String> participants,
  )
  onExpenseAdded;

  @override
  State<AddSplitExpenseSheet> createState() => _AddSplitExpenseSheetState();
}

class _AddSplitExpenseSheetState extends State<AddSplitExpenseSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  late String _paidBy;
  late Set<String> _participants;
  String _category = 'Other';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _paidBy = widget.members.first;
    _participants = widget.members.toSet();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final amountMinor = _parseAmount(_amountController.text);
    if (title.isEmpty ||
        amountMinor == null ||
        amountMinor <= 0 ||
        _participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add a description, a valid amount and at least one participant.',
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onExpenseAdded(
        title,
        amountMinor,
        _category,
        _paidBy,
        _participants.toList(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save expense: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  int? _parseAmount(String input) {
    final value = input.trim().replaceAll(',', '');
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    final major = int.tryParse(parts.first);
    if (major == null) return null;
    final minor = parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0'));
    return major * 100 + minor;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FinGrowTextField(
            controller: _titleController,
            label: 'WHAT WAS IT FOR?',
            hintText: 'Dinner, cab, groceries',
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _amountController,
            label: 'TOTAL AMOUNT',
            hintText: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _paidBy,
            decoration: InputDecoration(
              labelText: 'PAID BY',
              filled: true,
              fillColor: FinGrowPalette.of(context).surface,
            ),
            items: widget.members
                .map(
                  (member) =>
                      DropdownMenuItem(value: member, child: Text(member)),
                )
                .toList(),
            onChanged: (name) {
              if (name != null) setState(() => _paidBy = name);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: InputDecoration(
              labelText: 'CATEGORY',
              filled: true,
              fillColor: FinGrowPalette.of(context).surface,
            ),
            items:
                const [
                      'Other',
                      'Food & dining',
                      'Transport',
                      'Stay',
                      'Shopping',
                      'Utilities',
                    ]
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
            onChanged: (category) {
              if (category != null) setState(() => _category = category);
            },
          ),
          const SizedBox(height: 14),
          Text(
            'SPLIT WITH',
            style: FinGrowTypography.labelMedium.copyWith(
              color: FinGrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: widget.members
                .map(
                  (member) => FilterChip(
                    label: Text(member),
                    selected: _participants.contains(member),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _participants.add(member);
                      } else if (_participants.length > 1) {
                        _participants.remove(member);
                      }
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'Equal shares are allocated down to the exact paisa. Your original bill amount is preserved.',
            style: FinGrowTypography.bodySmall,
          ),
          const SizedBox(height: 18),
          FinGrowButton(
            text: 'Save shared expense',
            isLoading: _saving,
            onPressed: _saving ? null : _submit,
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _SplitHero extends StatelessWidget {
  const _SplitHero({
    required this.title,
    required this.subtitle,
    this.memberCount,
    this.groupName,
  });
  final String title;
  final String subtitle;
  final int? memberCount;
  final String? groupName;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      color: FinGrowColors.primaryNavy,
      boxShadow: [
        BoxShadow(
          color: FinGrowColors.primaryRoyalBlue.withValues(alpha: 0.16),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: FinGrowContourLines(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_2_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  groupName ?? 'SPLIT SMARTER',
                  style: FinGrowTypography.labelSmall.copyWith(
                    color: Colors.white70,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              if (memberCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$memberCount members',
                    style: FinGrowTypography.labelSmall.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: FinGrowTypography.headingLarge.copyWith(
              color: Colors.white,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: FinGrowTypography.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    ),
  );
}

class _SplitMetric extends StatelessWidget {
  const _SplitMetric({
    required this.label,
    required this.value,
    required this.tint,
    required this.accent,
  });
  final String label;
  final String value;
  final Color tint;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: accent.withValues(alpha: 0.15)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FinGrowTypography.labelSmall.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FinGrowTypography.financialMedium.copyWith(color: accent),
        ),
      ],
    ),
  );
}

class _MemberBalanceRow extends StatelessWidget {
  const _MemberBalanceRow({
    required this.name,
    required this.isYou,
    required this.amountMinor,
    required this.hideAmount,
  });
  final String name;
  final bool isYou;
  final int amountMinor;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final text = amountMinor == 0
        ? 'even'
        : amountMinor > 0
        ? 'gets ${MoneyFormatter.format(Money(amountMinor), hideAmount: hideAmount)}'
        : 'owes ${MoneyFormatter.format(Money(amountMinor.abs()), hideAmount: hideAmount)}';
    final color = amountMinor == 0
        ? FinGrowColors.textSecondary
        : amountMinor > 0
        ? FinGrowColors.success
        : FinGrowColors.danger;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: FinGrowColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: FinGrowTypography.labelLarge.copyWith(
                color: FinGrowColors.primaryRoyalBlue,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            isYou ? '$name · you' : name,
            style: FinGrowTypography.labelLarge,
          ),
        ),
        Text(
          text,
          style: FinGrowTypography.labelMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SplitExpenseRow extends StatelessWidget {
  const _SplitExpenseRow({
    required this.expense,
    required this.hideAmount,
    required this.members,
  });
  final SplitExpense expense;
  final bool hideAmount;
  final List<String> members;

  @override
  Widget build(BuildContext context) {
    final isSettled = expense.settledAt != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FinGrowCard(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSettled
                    ? FinGrowColors.pastelAquaBg
                    : FinGrowColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isSettled ? Icons.check_rounded : Icons.receipt_long_outlined,
                color: isSettled
                    ? FinGrowColors.pastelAquaText
                    : FinGrowColors.primaryRoyalBlue,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinGrowTypography.labelLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Paid by ${expense.paidByName} · ${expense.category} · ${expense.occurredAt.day}/${expense.occurredAt.month}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinGrowTypography.labelSmall,
                  ),
                  if (isSettled)
                    Text(
                      'Settled ${expense.settledAt!.day}/${expense.settledAt!.month}',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: FinGrowColors.success,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              MoneyFormatter.format(
                Money(expense.amountMinor),
                hideAmount: hideAmount,
              ),
              style: FinGrowTypography.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitMessage extends StatelessWidget {
  const _SplitMessage({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: FinGrowColors.primaryRoyalBlue, size: 38),
          const SizedBox(height: 12),
          Text(
            title,
            style: FinGrowTypography.headingSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: FinGrowTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
