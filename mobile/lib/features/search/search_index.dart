import 'package:flutter/material.dart' hide Card;

import '../../core/database/database.dart';


class SearchHit {
  const SearchHit({
    required this.title,
    required this.detail,
    required this.icon,
    required this.route,
  });

  final String title;
  final String detail;
  final IconData icon;
  final String route;
}


List<SearchHit> collectSearchHits({
  required String rawQuery,
  required Iterable<Account> accounts,
  required Iterable<Card> cards,
  required Iterable<Transaction> transactions,
  required Iterable<Document> documents,
}) {
  final query = rawQuery.trim().toLowerCase();
  final hits = <SearchHit>[];
  if (query.length < 2) return hits;

  for (final account in accounts) {
    if (_matches(query, [
      account.name,
      account.institution,
      account.lastFour,
    ])) {
      hits.add(
        SearchHit(
          title: account.name,
          detail: account.institution,
          icon: Icons.account_balance_wallet_outlined,
          route: '/money',
        ),
      );
    }
  }
  for (final card in cards) {
    if (_matches(query, [card.name, card.cardNetwork, card.lastFour])) {
      hits.add(
        SearchHit(
          title: card.name,
          detail: '${card.cardNetwork} · ${card.kind}',
          icon: Icons.credit_card_outlined,
          route: '/cards',
        ),
      );
    }
  }
  for (final transaction in transactions) {
    if (_matches(query, [
      transaction.merchant,
      transaction.category,
      transaction.subcategory,
      transaction.notes,
    ])) {
      hits.add(
        SearchHit(
          title: transaction.merchant?.trim().isNotEmpty == true
              ? transaction.merchant!.trim()
              : transaction.category,
          detail: transaction.category,
          icon: Icons.receipt_long_outlined,
          route: '/activity',
        ),
      );
    }
  }
  for (final document in documents) {
    if (_matches(query, [
      document.title,
      document.fileName,
      document.category,
    ])) {
      hits.add(
        SearchHit(
          title: document.title,
          detail: document.category,
          icon: Icons.description_outlined,
          route: '/documents',
        ),
      );
    }
  }

  return hits;
}

bool _matches(String query, Iterable<String?> values) => values
    .whereType<String>()
    .any((value) => value.toLowerCase().contains(query));
