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
}

