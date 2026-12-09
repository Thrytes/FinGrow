import 'dart:convert';

typedef SyncRecord = Map<String, dynamic>;
typedef SyncDataset = Map<String, dynamic>;

const String syncTombstoneKey = '__deleted';

bool isSyncTombstone(SyncRecord? record) =>
    record != null && record[syncTombstoneKey] == true;

SyncRecord syncTombstone(SyncRecord record) => <String, dynamic>{
  'id': record['id'],
  syncTombstoneKey: true,
};

SyncDataset mergeSyncDatasets(
  SyncDataset? baseline,
  SyncDataset local,
  SyncDataset? remote,
) {
  final baseCollections = _collections(baseline);
  final localCollections = _collections(local);
  final remoteCollections = _collections(remote);
  final names = <String>{
    ...baseCollections.keys,
    ...localCollections.keys,
    ...remoteCollections.keys,
  };
  final collections = <String, List<SyncRecord>>{};

  for (final name in names) {
    final base = _index(baseCollections[name] ?? const []);
    final mine = _index(localCollections[name] ?? const []);
    final theirs = _index(remoteCollections[name] ?? const []);
    final ids = <String>{...base.keys, ...mine.keys, ...theirs.keys};
    final result = <SyncRecord>[];
    for (final id in ids) {
      final before = base[id];
      final localItem = mine[id];
      final remoteItem = theirs[id];
      final localDeleted = isSyncTombstone(localItem);
      final remoteDeleted = isSyncTombstone(remoteItem);

      if (localDeleted && remoteDeleted) continue;
      if (localDeleted && remoteItem != null) {
        result.add(
          _same(remoteItem, before) ? syncTombstone(remoteItem) : _copy(remoteItem),
        );
        continue;
      }
      if (remoteDeleted && localItem != null) {
        if (!_same(localItem, before)) result.add(_copy(localItem));
        continue;
      }
      if (localItem == null &&
          remoteItem != null &&
          before != null &&
          _same(remoteItem, before)) {
        result.add(syncTombstone(remoteItem));
        continue;
      }
      if (localItem == null) {
        if (remoteItem != null) result.add(_copy(remoteItem));
        continue;
      }
      if (remoteItem == null) {
        result.add(_copy(localItem));
        continue;
      }


      final hasConcurrentBalanceChange = before != null &&
          ((before['balanceMinor'] != null &&
                  (localItem['balanceMinor'] != before['balanceMinor'] ||
                      remoteItem['balanceMinor'] != before['balanceMinor'])) ||
              (before['outstandingMinor'] != null &&
                  (localItem['outstandingMinor'] != before['outstandingMinor'] ||
                      remoteItem['outstandingMinor'] != before['outstandingMinor'])));

      if (_same(localItem, remoteItem) && !hasConcurrentBalanceChange) {
        result.add(_copy(localItem));
      } else if (_same(localItem, before) && !hasConcurrentBalanceChange) {
        result.add(_copy(remoteItem));
      } else if (_same(remoteItem, before) && !hasConcurrentBalanceChange) {
        result.add(_copy(localItem));
      } else {
        result.add(_mergeRecord(before, localItem, remoteItem));
      }
    }
    collections[name] = result;
  }
  return {'formatVersion': 1, 'collections': collections};
}

Map<String, dynamic> _collections(SyncDataset? dataset) {
  final value = dataset?['collections'];
  return value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
}

Map<String, SyncRecord> _index(dynamic value) {
  if (value is! List) return {};
  return {
    for (final entry in value.whereType<Map>())
      if (entry['id'] != null)
        '${entry['id']}': Map<String, dynamic>.from(entry),
  };
}

SyncRecord _mergeRecord(
  SyncRecord? baseline,
  SyncRecord local,
  SyncRecord remote,
) {
  final keys = <String>{...?baseline?.keys, ...local.keys, ...remote.keys};
  final result = <String, dynamic>{'id': local['id']};
  for (final key in keys) {
    if (key == 'id' || key == syncTombstoneKey) continue;
    final baseValue = baseline?[key];
    final localValue = local[key];
    final remoteValue = remote[key];
    if ((key == 'balanceMinor' || key == 'outstandingMinor') &&
        baseValue is num &&
        localValue is num &&
        remoteValue is num) {
      result[key] =
          baseValue + (localValue - baseValue) + (remoteValue - baseValue);
    } else if (_same(localValue, remoteValue)) {
      if (localValue != null || local.containsKey(key)) {
        result[key] = localValue;
      }
    } else if (_same(localValue, baseValue)) {
      if (remoteValue != null || remote.containsKey(key)) {
        result[key] = remoteValue;
      }
    } else if (_same(remoteValue, baseValue)) {
      if (localValue != null || local.containsKey(key)) {
        result[key] = localValue;
      }
    } else if (localValue is Map && remoteValue is Map) {
      result[key] = {...remoteValue, ...localValue};
    } else {


      if (localValue != null || local.containsKey(key)) {
        result[key] = localValue;
      } else if (remoteValue != null || remote.containsKey(key)) {
        result[key] = remoteValue;
      }
    }
  }
  return result;
}

bool _same(Object? left, Object? right) =>
    jsonEncode(_sort(left)) == jsonEncode(_sort(right));

Object? _sort(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return {for (final key in keys) key: _sort(value[key])};
  }
  if (value is List) return value.map(_sort).toList();
  return value;
}

SyncRecord _copy(SyncRecord value) => Map<String, dynamic>.from(value);
