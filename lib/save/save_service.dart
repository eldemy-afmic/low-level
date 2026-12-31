import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/game_state.dart';
import '../core/world.dart';

/// Abstract storage adapter so save/load logic stays unit-testable without platform channels.
abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Production [KeyValueStore] backed by `shared_preferences`.
class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore([Future<SharedPreferences>? prefs])
    : _prefsFuture = prefs ?? SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  @override
  Future<String?> getString(String key) async {
    final prefs = await _prefsFuture;
    return prefs.getString(key);
  }

  @override
  Future<void> setString(String key, String value) async {
    final prefs = await _prefsFuture;
    await prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await _prefsFuture;
    await prefs.remove(key);
  }
}

/// In-memory [KeyValueStore] for fast deterministic unit tests.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> getString(String key) async => _data[key];

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

/// Lightweight summary shown on the character select screen for each slot.
class SaveSlotSummary {
  const SaveSlotSummary({
    required this.characterId,
    required this.hasSave,
    this.summaryLabel,
    this.isCorrupted = false,
  });

  final CharacterId characterId;
  final bool hasSave;
  final String? summaryLabel;
  final bool isCorrupted;
}

/// Result of attempting to load a character's save slot.
class SaveLoadResult {
  const SaveLoadResult({
    this.snapshot,
    this.corruptedError,
  });

  final GameSnapshot? snapshot;
  final String? corruptedError;

  bool get hasSnapshot => snapshot != null;
}

/// Manages versioned per-character JSON save slots (`low_level.save.v1.<id>`).
class SaveService {
  SaveService(this._store);

  final KeyValueStore _store;

  static String slotKeyFor(CharacterId characterId) {
    return 'low_level.save.v1.${characterId.name}';
  }

  Future<void> save(GameSnapshot snapshot) async {
    final encoded = jsonEncode(snapshot.toJson());
    await _store.setString(slotKeyFor(snapshot.playerCharacterId), encoded);
  }

  Future<SaveLoadResult> load(CharacterId characterId) async {
    final raw = await _store.getString(slotKeyFor(characterId));
    if (raw == null || raw.isEmpty) {
      return const SaveLoadResult();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const SaveLoadResult(corruptedError: 'ملف الحفظ تالف');
      }
      final snapshot = GameSnapshot.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      return SaveLoadResult(snapshot: snapshot);
    } on FormatException {
      return const SaveLoadResult(corruptedError: 'ملف الحفظ تالف أو إصداره غير مدعوم');
    }
  }

  Future<SaveSlotSummary> loadSummary(CharacterId characterId) async {
    final result = await load(characterId);
    if (result.corruptedError != null) {
      return SaveSlotSummary(
        characterId: characterId,
        hasSave: false,
        isCorrupted: true,
        summaryLabel: 'ملف الحفظ تالف',
      );
    }
    final snap = result.snapshot;
    if (snap == null) {
      return SaveSlotSummary(characterId: characterId, hasSave: false);
    }
    return SaveSlotSummary(
      characterId: characterId,
      hasSave: true,
      summaryLabel: snap.summaryArabic(),
    );
  }

  Future<Map<CharacterId, SaveSlotSummary>> loadAllSummaries() async {
    final out = <CharacterId, SaveSlotSummary>{};
    for (final id in CharacterId.values) {
      out[id] = await loadSummary(id);
    }
    return out;
  }

  Future<void> deleteSlot(CharacterId characterId) async {
    await _store.remove(slotKeyFor(characterId));
  }
}

