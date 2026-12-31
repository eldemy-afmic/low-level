/// Pure Dart pairwise relationship scores and chat cooldown tracker.
library;

import 'character.dart';
import 'world.dart';

/// Stores symmetric pairwise relationships (`-100..100`) and 1-hour chat cooldowns.
class RelationshipBook {
  final Map<String, int> _scores = {};
  final Map<String, int> _chatReadyAtMinute = {};

  /// Canonical unordered pair key so `(omar, sara)` == `(sara, omar)`.
  static String pairKey(CharacterId a, CharacterId b) {
    return a.name.compareTo(b.name) <= 0
        ? '${a.name}:${b.name}'
        : '${b.name}:${a.name}';
  }

  int score(CharacterId a, CharacterId b) {
    if (a == b) return 0;
    return _scores[pairKey(a, b)] ?? 0;
  }

  /// Mutually shifts both directions of the relationship and clamps to `-100..100`.
  int addMutual(CharacterId a, CharacterId b, int delta) {
    if (a == b) return 0;
    final key = pairKey(a, b);
    final updated = CharacterState.clampRelationship((_scores[key] ?? 0) + delta);
    _scores[key] = updated;
    return updated;
  }

  void setScore(CharacterId a, CharacterId b, int value) {
    if (a == b) return;
    _scores[pairKey(a, b)] = CharacterState.clampRelationship(value);
  }

  int chatCooldownRemaining(CharacterId a, CharacterId b, int nowMinute) {
    final readyAt = _chatReadyAtMinute[pairKey(a, b)] ?? 0;
    final remaining = readyAt - nowMinute;
    return remaining > 0 ? remaining : 0;
  }

  bool canChat(CharacterId a, CharacterId b, int nowMinute) {
    return a != b && chatCooldownRemaining(a, b, nowMinute) == 0;
  }

  void markChatted(CharacterId a, CharacterId b, int nowMinute, int cooldownMinutes) {
    _chatReadyAtMinute[pairKey(a, b)] = nowMinute + cooldownMinutes;
  }

  Map<String, dynamic> toJson() {
    return {
      'scores': _scores,
      'chatReadyAtMinute': _chatReadyAtMinute,
    };
  }

  void loadFromJson(Map<String, dynamic> json) {
    _scores.clear();
    _chatReadyAtMinute.clear();

    final rawScores = json['scores'];
    if (rawScores is Map) {
      for (final entry in rawScores.entries) {
        final value = entry.value;
        if (entry.key is String && value is num) {
          _scores[entry.key as String] = CharacterState.clampRelationship(
            value.toInt(),
          );
        }
      }
    }

    final rawCooldowns = json['chatReadyAtMinute'];
    if (rawCooldowns is Map) {
      for (final entry in rawCooldowns.entries) {
        final value = entry.value;
        if (entry.key is String && value is num) {
          _chatReadyAtMinute[entry.key as String] = value.toInt();
        }
      }
    }
  }
}

