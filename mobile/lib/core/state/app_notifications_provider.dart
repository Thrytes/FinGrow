import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../database/database_providers.dart';
import 'vault_state.dart';

import '../money/money.dart';
import '../money/money_formatter.dart';
import '../native/local_notifications.dart';
import '../sync/backend_client.dart';
import '../sync/backend_sync_credentials.dart';

enum AppNotificationKind { receiptReview, aiInsight, money, document }

class ReceiptSuggestionPayload {
  const ReceiptSuggestionPayload({
    required this.merchant,
    required this.amountMinor,
    required this.category,
    required this.imagePath,
    this.occurredAt,
    this.usedCloudAi = false,
  });

  final String merchant;
  final int? amountMinor;
  final String category;
  final String imagePath;
  final DateTime? occurredAt;
  final bool usedCloudAi;
}

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.createdAt,
    this.isRead = false,
    this.isProcessing = false,
    this.receiptPayload,
    this.aiInsights = const [],
    this.routeTarget,
    this.documentReview,
  });

  final String id;
  final String title;
  final String subtitle;
  final AppNotificationKind kind;
  final DateTime createdAt;
  final bool isRead;
  final bool isProcessing;
  final ReceiptSuggestionPayload? receiptPayload;
  final List<FinGrowAiInsight> aiInsights;
  final String? routeTarget;
  final Map<String, dynamic>? documentReview;

  AppNotificationItem copyWith({
    String? title,
    String? subtitle,
    bool? isRead,
    bool? isProcessing,
    ReceiptSuggestionPayload? receiptPayload,
    List<FinGrowAiInsight>? aiInsights,
  }) {
    return AppNotificationItem(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      kind: kind,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      isProcessing: isProcessing ?? this.isProcessing,
      receiptPayload: receiptPayload ?? this.receiptPayload,
      aiInsights: aiInsights ?? this.aiInsights,
      routeTarget: routeTarget,
      documentReview: documentReview,
    );
  }
}

class AppNotificationsState {
  const AppNotificationsState({
    this.items = const [],
    this.activeBanner,
  });

  final List<AppNotificationItem> items;
  final AppNotificationItem? activeBanner;

  int get unreadCount => items.where((item) => !item.isRead).length;
}

class AppNotificationsNotifier extends Notifier<AppNotificationsState> {
  static const _validCategories = {
    'Food & Dining',
    'Groceries',
    'Shopping',
    'Fuel',
    'Medical',
    'Other',
  };

  @override
  AppNotificationsState build() {
    final session = ref.watch(
      vaultSessionProvider.select(
        (value) => (value.isUnlocked, value.activeProfileId),
      ),
    );
    if (session.$1 && (session.$2 ?? '').isNotEmpty) {
      Future<void>(_restore);
    }
    return const AppNotificationsState();
  }

  static const FlutterSecureStorage _notificationStorage =
      FlutterSecureStorage();

  final Set<String> _announcedKeys = <String>{};
  String? _loadedProfileId;
  Future<void>? _restoreInFlight;

  String? get _profileId => ref.read(vaultSessionProvider).activeProfileId;
  String _persistKey(String profileId) => 'fingrow.notifications.v1:$profileId';
  String _announcedPersistKey(String profileId) =>
      'fingrow.notifications.announced.v1:$profileId';

  bool get _osNotificationsEnabled =>
      ref.read(preferencesStreamProvider).value?.notificationsEnabled ?? true;

  bool get _isAppForeground {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  Future<void> _ensureRestored() {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) return Future<void>.value();
    if (_loadedProfileId == profileId && _restoreInFlight != null) {
      return _restoreInFlight!;
    }
    _loadedProfileId = profileId;
    _restoreInFlight = _restore();
    return _restoreInFlight!;
  }

  Future<void> _restore() async {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) return;
    _loadedProfileId = profileId;
    try {
      final announcedRaw = await _notificationStorage.read(
        key: _announcedPersistKey(profileId),
      );
      if (announcedRaw != null && announcedRaw.isNotEmpty) {
        final decodedKeys = jsonDecode(announcedRaw);
        if (decodedKeys is List) {
          _announcedKeys
            ..clear()
            ..addAll(decodedKeys.map((e) => e.toString()));
        }
      }

      final raw = await _notificationStorage.read(key: _persistKey(profileId));
      if (raw == null || raw.isEmpty) return;
      if (!ref.read(vaultSessionProvider).isUnlocked) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final items = decoded
          .whereType<Map>()
          .map((row) => _itemFromJson(Map<String, dynamic>.from(row)))
          .whereType<AppNotificationItem>()
          .toList();
      for (final item in items) {
        _announcedKeys.add(item.id);
      }
      if (items.isEmpty || state.items.isNotEmpty) return;
      state = AppNotificationsState(items: items);
    } catch (_) {

    }
  }

  void _persist() {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) return;
    final encoded = jsonEncode([

      for (final item in state.items
          .where((item) => item.kind != AppNotificationKind.receiptReview)
          .take(30))
        _itemToJson(item),
    ]);
    unawaited(
      _notificationStorage.write(key: _persistKey(profileId), value: encoded),
    );
    final recentKeys = _announcedKeys.length > 200
        ? _announcedKeys.skip(_announcedKeys.length - 200).toList()
        : _announcedKeys.toList();
    unawaited(
      _notificationStorage.write(
        key: _announcedPersistKey(profileId),
        value: jsonEncode(recentKeys),
      ),
    );
  }

  static Map<String, dynamic> _itemToJson(AppNotificationItem item) => {
    'id': item.id,    'title': item.title,
    'subtitle': item.subtitle,
    'kind': item.kind.name,
    'createdAt': item.createdAt.toIso8601String(),
    'isRead': item.isRead,
    if (item.routeTarget != null) 'routeTarget': item.routeTarget,
    if (item.documentReview != null) 'documentReview': item.documentReview,
  };

  static AppNotificationItem? _itemFromJson(Map<String, dynamic> row) {
    try {
      final kind = AppNotificationKind.values.firstWhere(
        (value) => value.name == row['kind'],
        orElse: () => AppNotificationKind.money,
      );
      return AppNotificationItem(
        id: row['id'] as String,
        title: row['title'] as String? ?? '',
        subtitle: row['subtitle'] as String? ?? '',
        kind: kind,
        createdAt:
            DateTime.tryParse(row['createdAt'] as String? ?? '') ??
            DateTime.now(),
        isRead: row['isRead'] == true,
        routeTarget: row['routeTarget'] as String?,
        documentReview: row['documentReview'] is Map
            ? Map<String, dynamic>.from(row['documentReview'] as Map)
            : null,
      );
    } catch (_) {
      return null;
    }
  }


  Future<void> processReceiptInBackground({
    required String imagePath,
    required String ocrText,
    required String fallbackMerchant,
    required int? fallbackAmountMinor,
    required String fallbackCategory,
    DateTime? fallbackDate,
  }) async {
    final id = const Uuid().v4();
    final pendingItem = AppNotificationItem(
      id: id,
      title: 'Analyzing receipt with FinGrow AI…',
      subtitle: 'You can browse other tabs. We will notify you when ready.',
      kind: AppNotificationKind.receiptReview,
      createdAt: DateTime.now(),
      isRead: false,
      isProcessing: true,
      receiptPayload: ReceiptSuggestionPayload(
        merchant: fallbackMerchant,
        amountMinor: fallbackAmountMinor,
        category: fallbackCategory,
        imagePath: imagePath,
        occurredAt: fallbackDate,
        usedCloudAi: false,
      ),
    );

    state = AppNotificationsState(
      items: [pendingItem, ...state.items],
      activeBanner: pendingItem,
    );

    var merchant = fallbackMerchant;
    var amountMinor = fallbackAmountMinor;
    var category = fallbackCategory;
    var occurredAt = fallbackDate;
    var usedCloudAi = false;

    try {
      final file = File(imagePath);
      final creds = await BackendSyncCredentials.read();
      if (creds != null && await file.exists()) {
        final bytes = await file.readAsBytes();
        final ext = p.extension(imagePath).toLowerCase();
        final mimeType = ext == '.png' ? 'image/png' : 'image/jpeg';


        try {
          final scanRes = await FinGrowBackendClient.scanDocument(
            token: creds.accessToken,
            fileName: p.basename(imagePath),
            mimeType: mimeType,
            bytes: bytes,
            extractReceipt: true,
            ocrText: ocrText,
          );
          final ai = scanRes.extracted;
          if (ai != null) {
            if (ai.merchant != null && ai.merchant!.trim().isNotEmpty) {
              merchant = ai.merchant!.trim();
              usedCloudAi = true;
            }
            if (ai.amountMinor != null && ai.amountMinor! > 0) {
              amountMinor = ai.amountMinor;
              usedCloudAi = true;
            }
            if (ai.category != null && _validCategories.contains(ai.category)) {
              category = ai.category!;
            }
            if (ai.occurredAt != null) {
              occurredAt = DateTime.tryParse(ai.occurredAt!) ?? occurredAt;
            }
          }
        } catch (_) {}


        if (!usedCloudAi) {
          try {
            final analyzed = await FinGrowBackendClient.analyzeDocument(
              token: creds.accessToken,
              fileName: p.basename(imagePath),
              mimeType: mimeType,
              docKind: 'receipt',
              bytes: bytes,
            );
            final txs = analyzed['transactions'];
            if (txs is List && txs.isNotEmpty && txs.first is Map) {
              final tx = Map<String, dynamic>.from(txs.first as Map);
              final note = tx['note']?.toString().trim();
              final amt = (tx['amountMinor'] as num?)?.round();
              final cat = tx['category']?.toString();
              if (note != null && note.isNotEmpty) {
                merchant = note;
                usedCloudAi = true;
              }
              if (amt != null && amt > 0) {
                amountMinor = amt;
                usedCloudAi = true;
              }
              if (cat != null && _validCategories.contains(cat)) {
                category = cat;
              }
            }
          } catch (_) {}
        }
      }
    } catch (_) {

    }

    final amountLabel = amountMinor != null
        ? MoneyFormatter.format(Money(amountMinor))
        : 'Amount needed';
    final displayMerchant = merchant.isEmpty ? 'Scanned receipt' : merchant;
    final completed = pendingItem.copyWith(
      title: usedCloudAi
          ? 'AI Receipt Ready to Review'
          : 'Receipt Ready to Review (OCR)',
      subtitle: '$displayMerchant · $amountLabel · Tap to review & save',
      isProcessing: false,
      isRead: false,
      receiptPayload: ReceiptSuggestionPayload(
        merchant: displayMerchant,
        amountMinor: amountMinor,
        category: category,
        imagePath: imagePath,
        occurredAt: occurredAt,
        usedCloudAi: usedCloudAi,
      ),
    );

    final inForeground = _isAppForeground;
    state = AppNotificationsState(
      items: [
        for (final item in state.items)
          if (item.id == id) completed else item,
      ],
      activeBanner: inForeground ? completed : state.activeBanner,
    );
    final receiptOsKey = 'receipt_done_$id';
    if (!inForeground &&
        !_announcedKeys.contains(receiptOsKey) &&
        _osNotificationsEnabled) {
      _announcedKeys.add(receiptOsKey);
      _persist();
      unawaited(
        FinGrowLocalNotifications.show(
          title: completed.title,
          body: completed.subtitle,
          route: '/receipt-scanner',
          id: receiptOsKey.hashCode & 0x7fffffff,
        ),
      );
    }
  }


  Future<void> refreshAiInsightsInBackground({
    required Map<String, dynamic> metrics,
  }) async {
    try {
      await _ensureRestored();
      final creds = await BackendSyncCredentials.read();
      final insights = await FinGrowBackendClient.fetchAiInsights(
        token: creds?.accessToken,
        metrics: metrics,
      );
      if (insights.isEmpty) return;

      final top = insights.first;
      final slug = top.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
      final now = DateTime.now();
      final stableId = 'ai_${slug}_${now.year}_${now.month}_${now.day}';
      if (_announcedKeys.contains(stableId) ||
          state.items.any((e) => e.id == stableId)) {
        return;
      }

      final item = AppNotificationItem(
        id: stableId,
        title: 'AI Insight: ${top.title}',
        subtitle: top.summary,
        kind: AppNotificationKind.aiInsight,
        createdAt: now,
        isRead: false,
        aiInsights: insights,
        routeTarget: '/insights',
      );
      _publishOnce(
        item,
        dedupeKey: stableId,
        showBanner: true,
        sendOsNotification: true,
      );
    } catch (_) {

    }
  }


  void postMoneyNotification({
    required String title,
    required String subtitle,
    String routeTarget = '/money',
    String? id,
    Map<String, dynamic>? documentReview,
    bool showBanner = true,
    bool sendOsNotification = true,
    bool lifecycleAware = true,
  }) {
    if (!ref.read(vaultSessionProvider).isUnlocked) return;
    final resolvedId =
        id ?? 'money_${title.toLowerCase().hashCode}_${subtitle.toLowerCase().hashCode}';
    final inForeground = _isAppForeground;
    final effectiveBanner = lifecycleAware ? (showBanner && inForeground) : showBanner;
    final effectiveOs = lifecycleAware
        ? (sendOsNotification && !inForeground)
        : sendOsNotification;
    final item = AppNotificationItem(
      id: resolvedId,
      title: title,
      subtitle: subtitle,
      kind: AppNotificationKind.money,
      createdAt: DateTime.now(),
      isRead: false,
      routeTarget: routeTarget,
      documentReview: documentReview,
    );
    _publishOnce(
      item,
      dedupeKey: resolvedId,
      showBanner: effectiveBanner,
      sendOsNotification: effectiveOs,
    );
  }


  Future<void> notifyReminderOnce({
    required String key,
    required String title,
    required String body,
    required String route,
  }) async {
    if (!ref.read(vaultSessionProvider).isUnlocked) return;
    await _ensureRestored();
    if (_announcedKeys.contains(key)) return;
    _announcedKeys.add(key);
    _persist();
    if (_osNotificationsEnabled) {
      unawaited(
        FinGrowLocalNotifications.show(
          title: title,
          body: body,
          route: route,
          id: key.hashCode & 0x7fffffff,
        ),
      );
    }
  }

  void _publishOnce(
    AppNotificationItem item, {
    required String dedupeKey,
    required bool showBanner,
    required bool sendOsNotification,
  }) {
    final alreadyNotified =
        _announcedKeys.contains(dedupeKey) ||
        state.items.any((e) => e.id == item.id);
    if (alreadyNotified) return;

    _announcedKeys.add(dedupeKey);
    final remaining = state.items.where((e) => e.id != item.id);
    state = AppNotificationsState(
      items: [item, ...remaining.take(20)],
      activeBanner: showBanner ? item : state.activeBanner,
    );

    if (sendOsNotification && _osNotificationsEnabled) {
      unawaited(
        FinGrowLocalNotifications.show(
          title: item.title,
          body: item.subtitle,
          route: item.routeTarget ?? '/money',
          id: dedupeKey.hashCode & 0x7fffffff,
        ),
      );
    }
    _persist();
  }

  void markRead(String id) {
    state = AppNotificationsState(
      items: [
        for (final item in state.items)
          if (item.id == id) item.copyWith(isRead: true) else item,
      ],
      activeBanner: state.activeBanner?.id == id ? null : state.activeBanner,
    );
    _persist();
  }

  void dismiss(String id) {
    state = AppNotificationsState(
      items: state.items.where((item) => item.id != id).toList(),
      activeBanner: state.activeBanner?.id == id ? null : state.activeBanner,
    );
    _persist();
  }

  void clearBanner() {
    if (state.activeBanner == null) return;
    state = AppNotificationsState(items: state.items, activeBanner: null);
  }

  Future<void> reportSyncError(String rawMessage) async {
    await _ensureRestored();
    const syncId = 'sync-status-error';
    if (_announcedKeys.contains(syncId) ||
        state.items.any((e) => e.id == syncId)) {
      return;
    }

    final lower = rawMessage.toLowerCase();
    final minimal = (lower.contains('expired') ||
            lower.contains('401') ||
            lower.contains('403') ||
            lower.contains('sign in'))
        ? 'Session expired. Sign in again to sync.'
        : (lower.contains('decrypt') || lower.contains('password'))
        ? 'Check your master password to sync.'
        : 'Cloud sync paused. Will retry automatically.';
    final item = AppNotificationItem(
      id: syncId,
      title: 'Cloud sync paused',
      subtitle: minimal,
      kind: AppNotificationKind.money,
      createdAt: DateTime.now(),
      routeTarget: '/settings',
    );
    _publishOnce(
      item,
      dedupeKey: syncId,
      showBanner: true,
      sendOsNotification: false,
    );
  }

  void clearSyncError() {
    const syncId = 'sync-status-error';
    final hadItem = state.items.any((e) => e.id == syncId);
    final hadKey = _announcedKeys.remove(syncId);
    if (!hadItem && !hadKey && state.activeBanner?.id != syncId) return;
    if (hadItem || state.activeBanner?.id == syncId) {
      state = AppNotificationsState(
        items: state.items.where((e) => e.id != syncId).toList(),
        activeBanner:
            state.activeBanner?.id == syncId ? null : state.activeBanner,
      );
    }
    _persist();
  }
}

final appNotificationsProvider =
    NotifierProvider<AppNotificationsNotifier, AppNotificationsState>(
      AppNotificationsNotifier.new,
    );
