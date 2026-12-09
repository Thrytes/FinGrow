import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database_providers.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import 'search_index.dart';


class InlineSearchField extends ConsumerStatefulWidget {
  const InlineSearchField({super.key, this.hintText = 'Search'});

  final String hintText;

  @override
  ConsumerState<InlineSearchField> createState() => _InlineSearchFieldState();
}

class _InlineSearchFieldState extends ConsumerState<InlineSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _link = LayerLink();
  final _portal = OverlayPortalController();
  String _query = '';
  double _fieldWidth = 240;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_syncOverlay);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_syncOverlay);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _syncOverlay() {
    final shouldShow = _focusNode.hasFocus && _query.trim().length >= 2;
    if (shouldShow && !_portal.isShowing) _portal.show();
    if (!shouldShow && _portal.isShowing) _portal.hide();
  }

  void _onChanged(String value) {
    setState(() => _query = value);
    _syncOverlay();
  }

  void _clear() {
    _controller.clear();
    if (_query.isNotEmpty) setState(() => _query = '');
    _portal.hide();
    _focusNode.unfocus();
  }

  void _openHit(SearchHit hit) {
    final router = GoRouter.of(context);
    const shellTabs = {'/home', '/money', '/cards', '/investments', '/more'};
    if (shellTabs.contains(hit.route)) {
      router.go(hit.route);
    } else {
      router.push(hit.route);
    }
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth.isFinite) {
          _fieldWidth = constraints.maxWidth;
        }
        return OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (overlayContext) {
            return CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              offset: const Offset(0, 44),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: _fieldWidth,
                  child: _SearchResults(query: _query, onSelected: _openHit),
                ),
              ),
            );
          },
          child: CompositedTransformTarget(
            link: _link,
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                style: FinGrowTypography.bodySmall.copyWith(
                  color: fg.textPrimary,
                ),
                cursorColor: fg.primary,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: fg.surfaceAlt,
                  hintText: widget.hintText,
                  hintStyle: FinGrowTypography.bodySmall.copyWith(
                    color: fg.textMuted,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: fg.textSecondary,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: fg.textMuted,
                          ),
                          onPressed: _clear,
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: fg.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: fg.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: fg.primary.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query, required this.onSelected});

  final String query;
  final ValueChanged<SearchHit> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fg = FinGrowPalette.of(context);
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final cards = ref.watch(cardsStreamProvider).value ?? const [];
    final transactions =
        ref.watch(transactionsStreamProvider).value ?? const [];
    final documents = ref.watch(documentsStreamProvider).value ?? const [];

    final hits = collectSearchHits(
      rawQuery: query,
      accounts: accounts,
      cards: cards,
      transactions: transactions,
      documents: documents,
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 300),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fg.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.border),
          boxShadow: fg.elevatedShadow,
        ),
        child: hits.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No matches.',
                  style: FinGrowTypography.bodySmall.copyWith(
                    color: fg.textSecondary,
                  ),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: hits.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: fg.borderSubtle),
                itemBuilder: (context, index) {
                  final hit = hits[index];
                  return ListTile(
                    dense: true,
                    leading: Icon(hit.icon, size: 18, color: fg.primaryText),
                    title: Text(
                      hit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.labelMedium.copyWith(
                        color: fg.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      hit.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_outward_rounded,
                      size: 16,
                      color: fg.textMuted,
                    ),
                    onTap: () => onSelected(hit),
                  );
                },
              ),
      ),
    );
  }
}
