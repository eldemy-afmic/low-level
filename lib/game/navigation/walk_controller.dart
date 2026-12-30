/// Pure Dart movement step helper supporting multi-waypoint routes.
library;

import 'dart:collection';

import '../../core/world.dart';

/// Walks smoothly through a queue of [WorldPoint] segments at constant speed.
class WalkController {
  WalkController({
    required WorldPoint initialPosition,
    this.speedUnitsPerSecond = 260,
  }) : _position = initialPosition;

  final double speedUnitsPerSecond;

  WorldPoint _position;
  final Queue<WorldPoint> _waypoints = Queue<WorldPoint>();
  double _facing = 1; // 1 = right, -1 = left

  WorldPoint get position => _position;
  WorldPoint? get target => _waypoints.isEmpty ? null : _waypoints.first;
  WorldPoint? get finalTarget => _waypoints.isEmpty ? null : _waypoints.last;
  bool get isWalking => _waypoints.isNotEmpty;
  double get facing => _facing;

  void walkTo(WorldPoint target) {
    followPath([target]);
  }

  /// Moves instantly to [point] and clears any pending route segments.
  void teleportTo(WorldPoint point) {
    _waypoints.clear();
    _position = point;
  }

  /// Replaces the active path with [points] and starts moving along segment 0.
  void followPath(List<WorldPoint> points) {
    _waypoints.clear();
    for (final point in points) {
      if (_waypoints.isEmpty && _position.distanceTo(point) <= 0.5) {
        _position = point;
        continue;
      }
      if (_waypoints.isNotEmpty && _waypoints.last.distanceTo(point) <= 0.5) {
        continue;
      }
      _waypoints.add(point);
    }
    _updateFacing();
  }

  /// Advances position by [dtSeconds]. Returns `true` on the tick the final
  /// destination in the path is reached.
  bool update(double dtSeconds) {
    if (_waypoints.isEmpty || dtSeconds <= 0) return false;

    var remaining = speedUnitsPerSecond * dtSeconds;
    while (_waypoints.isNotEmpty && remaining > 0) {
      final goal = _waypoints.first;
      final dx = goal.x - _position.x;
      final dy = goal.y - _position.y;
      final distance = _position.distanceTo(goal);

      if (distance <= remaining || distance <= 0.5) {
        _position = goal;
        _waypoints.removeFirst();
        remaining -= distance;
        _updateFacing();
        if (_waypoints.isEmpty) {
          return true;
        }
      } else {
        final ratio = remaining / distance;
        _position = WorldPoint(
          _position.x + dx * ratio,
          _position.y + dy * ratio,
        );
        return false;
      }
    }
    return false;
  }

  void _updateFacing() {
    if (_waypoints.isEmpty) return;
    final dx = _waypoints.first.x - _position.x;
    if (dx.abs() > 0.5) {
      _facing = dx >= 0 ? 1 : -1;
    }
  }
}
