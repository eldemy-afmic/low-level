/// Pure Dart event scheduler for meals and future delayed consequences (steal traces).
library;

import 'world.dart';

/// Types of scheduled future events persisted with the game.
enum ScheduledEventType {
  mealPrep,
  mealStart,
  stealTrace,
}

/// A single future event triggered once `clock.totalMinutes >= triggerAtMinute`.
class ScheduledEvent {
  const ScheduledEvent({
    required this.id,
    required this.triggerAtMinute,
    required this.type,
    this.actorId,
    this.targetId,
    this.payload = const {},
  });

  final String id;
  final int triggerAtMinute;
  final ScheduledEventType type;
  final CharacterId? actorId;
  final CharacterId? targetId;
  final Map<String, Object?> payload;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'triggerAtMinute': triggerAtMinute,
      'type': type.name,
      'actorId': actorId?.name,
      'targetId': targetId?.name,
      'payload': payload,
    };
  }

  static ScheduledEvent? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final triggerAt = json['triggerAtMinute'];
    final typeName = json['type'];
    if (id is! String || triggerAt is! num || typeName is! String) return null;

    final type = ScheduledEventType.values.where((t) => t.name == typeName);
    if (type.isEmpty) return null;

    CharacterId? parseChar(Object? raw) {
      if (raw is! String) return null;
      for (final c in CharacterId.values) {
        if (c.name == raw) return c;
      }
      return null;
    }

    final rawPayload = json['payload'];
    final payload = <String, Object?>{};
    if (rawPayload is Map) {
      for (final entry in rawPayload.entries) {
        if (entry.key is String) {
          payload[entry.key as String] = entry.value;
        }
      }
    }

    return ScheduledEvent(
      id: id,
      triggerAtMinute: triggerAt.toInt(),
      type: type.first,
      actorId: parseChar(json['actorId']),
      targetId: parseChar(json['targetId']),
      payload: payload,
    );
  }
}

/// Ordered queue of pending [ScheduledEvent]s.
class EventScheduler {
  final List<ScheduledEvent> _events = [];

  List<ScheduledEvent> get pending => List.unmodifiable(_events);

  void schedule(ScheduledEvent event) {
    // Avoid duplicating an event with the same ID.
    if (_events.any((e) => e.id == event.id)) return;
    _events.add(event);
    _events.sort((a, b) => a.triggerAtMinute.compareTo(b.triggerAtMinute));
  }

  /// Removes and returns all events due at or before [nowMinute].
  List<ScheduledEvent> drainDue(int nowMinute) {
    final due = <ScheduledEvent>[];
    _events.removeWhere((event) {
      if (event.triggerAtMinute <= nowMinute) {
        due.add(event);
        return true;
      }
      return false;
    });
    return due;
  }

  void clear() {
    _events.clear();
  }

  List<Map<String, dynamic>> toJsonList() {
    return _events.map((e) => e.toJson()).toList();
  }

  void loadFromJsonList(List<dynamic> rawList) {
    _events.clear();
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        final parsed = ScheduledEvent.fromJson(item);
        if (parsed != null) schedule(parsed);
      } else if (item is Map) {
        final parsed = ScheduledEvent.fromJson(Map<String, dynamic>.from(item));
        if (parsed != null) schedule(parsed);
      }
    }
  }
}

