import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import '../database/database.dart';
import '../database/database_providers.dart';
import '../../features/notifications_capture/notification_parser.dart';

class NativeNotificationService {
  NativeNotificationService(this._db);

  final AppDatabase _db;
  static const MethodChannel _methodChannel = MethodChannel('com.fingrow.app/notification_service');
  static const EventChannel _eventChannel = EventChannel('com.fingrow.app/notifications_stream');

  StreamSubscription? _subscription;

  Future<bool> isNotificationAccessGranted() async {
    try {
      final bool? isGranted = await _methodChannel.invokeMethod<bool>('isNotificationAccessGranted');
      return isGranted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openNotificationAccessSettings() async {
    try {
      await _methodChannel.invokeMethod('openNotificationAccessSettings');
    } catch (_) {}
  }

  Future<String?> checkSharedText() async {
    try {
      return await _methodChannel.invokeMethod<String>('getSharedText');
    } catch (_) {
      return null;
    }
  }

  void startListening() {
    _subscription?.cancel();
    _subscription = _eventChannel.receiveBroadcastStream().listen(
      (event) async {
        if (event is Map) {
          final packageName = event['packageName'] as String? ?? '';
          final title = event['title'] as String? ?? '';
          final body = event['body'] as String? ?? '';
          final postTimeMillis = event['postTime'] as int? ?? DateTime.now().millisecondsSinceEpoch;
          final postTime = DateTime.fromMillisecondsSinceEpoch(postTimeMillis);

          final parsed = NotificationParser.parse(
            title: title,
            body: body,
            packageName: packageName,
          );

          if (parsed != null) {


            final existingWithRef = parsed.referenceId != null
                ? await (_db.select(_db.notificationCandidates)
                      ..where((tbl) => tbl.refId.equals(parsed.referenceId!)))
                    .get()
                : <NotificationCandidate>[];

            final bool isExactDuplicate = existingWithRef.isNotEmpty;

            if (!isExactDuplicate) {

              final recentCandidates = await (_db.select(_db.notificationCandidates)
                    ..where((tbl) =>
                        tbl.extractedAmountMinor.equals(parsed.amountMinor) &
                        tbl.postTime.isBiggerThanValue(postTime.subtract(const Duration(minutes: 5)))))
                  .get();

              final isUncertain = recentCandidates.isNotEmpty &&
                  (parsed.referenceId == null || recentCandidates.any((c) => c.refId == null));

              await _db.into(_db.notificationCandidates).insert(
                    NotificationCandidatesCompanion.insert(
                      id: const Uuid().v4(),
                      packageName: packageName,
                      title: title,
                      body: body,
                      postTime: postTime,
                      extractedAmountMinor: drift.Value(parsed.amountMinor),
                      extractedMerchant: drift.Value(parsed.merchant),
                      extractedDirection: drift.Value(parsed.direction),
                      extractedAccountSuffix: drift.Value(parsed.accountSuffix),
                      refId: drift.Value(parsed.referenceId),
                      status: drift.Value(isUncertain ? 'review_flagged' : 'pending'),
                    ),
                  );
            }
          }
        }
      },
      onError: (err) {

      },
    );
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}

final nativeNotificationServiceProvider = Provider<NativeNotificationService>((ref) {
  final db = ref.watch(databaseProvider);
  final service = NativeNotificationService(db);
  service.startListening();
  ref.onDispose(service.stopListening);
  return service;
});

final notificationAccessStatusProvider = FutureProvider<bool>((ref) {
  return ref.watch(nativeNotificationServiceProvider).isNotificationAccessGranted();
});
