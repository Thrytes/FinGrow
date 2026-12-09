import 'package:flutter/material.dart' hide Card;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import 'search_index.dart';

void showLocalSearchSheet(BuildContext context) {
  showFinGrowBottomSheet(
    context: context,
    title: 'Search',
    child: const LocalSearchSheet(),
  );
}

class LocalSearchSheet extends ConsumerStatefulWidget {
  const LocalSearchSheet({super.key});

  @override
  ConsumerState<LocalSearchSheet> createState() => _LocalSearchSheetState();
}

class _LocalSearchSheetState extends ConsumerState<LocalSearchSheet> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts =
        ref.watch(accountsStreamProvider).value ?? const <Account>[];
    final cards = ref.watch(cardsStreamProvider).value ?? const <Card>[];
    final transactions =
        ref.watch(transactionsStreamProvider).value ?? const <Transaction>[];
    final documents =
        ref.watch(documentsStreamProvider).value ?? const <Document>[];
    final query = _query.trim();
    final hits = collectSearchHits(
      rawQuery: query,
      accounts: accounts,
      cards: cards,
      transactions: transactions,
      documents: documents,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Accounts, cards, activity or documents',
              prefixIcon: Icon(Icons.search_rounded),
              filled: true,
              fillColor: FinGrowColors.surfaceSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 390),
            child: query.length < 2
                ? Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Search your local records.',
                        style: FinGrowTypography.bodySmall,
                      ),
                    ),
                  )
                : hits.isEmpty
                ? Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No matches.',
                        style: FinGrowTypography.bodySmall,
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: hits.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final hit = hits[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          hit.icon,
                          color: FinGrowColors.primaryRoyalBlue,
                        ),
                        title: Text(
                          hit.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FinGrowTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(hit.detail),
                        trailing: const Icon(Icons.arrow_outward_rounded),
                        onTap: () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          const shellTabs = {
                            '/home',
                            '/money',
                            '/cards',
                            '/investments',
                            '/more',
                          };
                          if (shellTabs.contains(hit.route)) {
                            router.go(hit.route);
                          } else {
                            router.push(hit.route);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
