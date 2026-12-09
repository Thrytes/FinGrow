import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class VaultSessionState {
  const VaultSessionState({
    this.isUnlocked = false,
    this.activeUserId,
    this.activeProfileId,
    this.databaseKey,
    this.activeUserName = 'User',
    this.activeProfileName = 'Personal',
    this.isPrivacyMaskActive = false,
    this.autoLockMinutes = 3,
    required this.lastActivityTime,
  });

  final bool isUnlocked;
  final String? activeUserId;
  final String? activeProfileId;
  final String? databaseKey;
  final String activeUserName;
  final String activeProfileName;
  final bool isPrivacyMaskActive;
  final int autoLockMinutes;
  final DateTime lastActivityTime;

  VaultSessionState copyWith({
    bool? isUnlocked,
    String? activeUserId,
    String? activeProfileId,
    String? databaseKey,
    bool clearDatabaseKey = false,
    String? activeUserName,
    String? activeProfileName,
    bool? isPrivacyMaskActive,
    int? autoLockMinutes,
    DateTime? lastActivityTime,
  }) {
    return VaultSessionState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      activeUserId: activeUserId ?? this.activeUserId,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      databaseKey: clearDatabaseKey ? null : databaseKey ?? this.databaseKey,
      activeUserName: activeUserName ?? this.activeUserName,
      activeProfileName: activeProfileName ?? this.activeProfileName,
      isPrivacyMaskActive: isPrivacyMaskActive ?? this.isPrivacyMaskActive,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      lastActivityTime: lastActivityTime ?? this.lastActivityTime,
    );
  }
}

class VaultSessionNotifier extends Notifier<VaultSessionState> {
  Timer? _autoLockTimer;
  int _unlockGeneration = 0;
  int get unlockGeneration => _unlockGeneration;
  DateTime _lastActivityTime = DateTime.now();
  DateTime _lastTimerScheduledAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  VaultSessionState build() {
    ref.onDispose(() => _autoLockTimer?.cancel());
    _lastActivityTime = DateTime.now();
    return VaultSessionState(lastActivityTime: _lastActivityTime);
  }

  void unlock({
    required String userId,
    required String profileId,
    required String databaseKey,
    required String userName,
    required String profileName,
    int? autoLockMinutes,
    bool? isPrivacyMaskActive,
  }) {
    _unlockGeneration++;
    _lastActivityTime = DateTime.now();
    state = state.copyWith(
      isUnlocked: true,
      activeUserId: userId,
      activeProfileId: profileId,
      databaseKey: databaseKey,
      activeUserName: userName,
      activeProfileName: profileName,
      autoLockMinutes: autoLockMinutes,
      isPrivacyMaskActive: isPrivacyMaskActive,
      lastActivityTime: _lastActivityTime,
    );
    _scheduleAutoLock(force: true);
  }

  void lock() {
    _unlockGeneration++;
    _autoLockTimer?.cancel();
    _autoLockTimer = null;
    _lastActivityTime = DateTime.now();
    state = state.copyWith(
      isUnlocked: false,
      clearDatabaseKey: true,
      lastActivityTime: _lastActivityTime,
    );
  }

  bool get isUnlocked => state.isUnlocked;

  String? get currentProfileId => state.activeProfileId;

  void togglePrivacyMask() {
    _lastActivityTime = DateTime.now();
    state = state.copyWith(
      isPrivacyMaskActive: !state.isPrivacyMaskActive,
      lastActivityTime: _lastActivityTime,
    );
    _scheduleAutoLock(force: true);
  }

  void switchProfile({required String profileId, required String profileName}) {
    _lastActivityTime = DateTime.now();
    state = state.copyWith(
      activeProfileId: profileId,
      activeProfileName: profileName,
      lastActivityTime: _lastActivityTime,
    );
  }

  void recordActivity() {
    if (!state.isUnlocked) return;
    final now = DateTime.now();
    _lastActivityTime = now;


    if (now.difference(_lastTimerScheduledAt).inSeconds >= 5) {
      _scheduleAutoLock();
    }
  }

  void setAutoLockMinutes(int minutes) {
    if (![1, 3, 5, 10, 30].contains(minutes)) return;
    state = state.copyWith(autoLockMinutes: minutes);
    _scheduleAutoLock(force: true);
  }

  void _scheduleAutoLock({bool force = false}) {
    if (!force && !state.isUnlocked) return;
    _autoLockTimer?.cancel();
    if (!state.isUnlocked) return;
    _lastTimerScheduledAt = DateTime.now();
    _autoLockTimer = Timer(Duration(minutes: state.autoLockMinutes), lock);
  }

  bool checkAutoLockExpired() {
    if (!state.isUnlocked) return false;
    final diff = DateTime.now().difference(_lastActivityTime);
    if (diff.inMinutes >= state.autoLockMinutes) {
      lock();
      return true;
    }
    return false;
  }
}

final vaultSessionProvider =
    NotifierProvider<VaultSessionNotifier, VaultSessionState>(
      VaultSessionNotifier.new,
    );
