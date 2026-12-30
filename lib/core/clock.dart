/// Pure Dart game clock starting Day 1 at 06:00 AM with 12-hour AM/PM display.
library;

/// Tracks elapsed in-game minutes since Day 1, 00:00 AM.
class GameClock {
  GameClock({int totalMinutes = defaultStartMinutes})
    : _totalMinutes = totalMinutes < 0 ? 0 : totalMinutes;

  /// Day 1, 06:00 AM (`6 * 60 = 360`).
  static const int defaultStartMinutes = 360;
  static const int minutesPerDay = 1440;
  static const int minutesPerHour = 60;

  int _totalMinutes;

  int get totalMinutes => _totalMinutes;

  /// 1-indexed day number (Day 1 starts at minute 0).
  int get day => (_totalMinutes ~/ minutesPerDay) + 1;

  /// Minutes elapsed since midnight (`0..1439`).
  int get minuteOfDay => _totalMinutes % minutesPerDay;

  int get hour24 => minuteOfDay ~/ minutesPerHour;

  int get minute => minuteOfDay % minutesPerHour;

  int get hour12 {
    final h = hour24 % 12;
    return h == 0 ? 12 : h;
  }

  bool get isPm => hour24 >= 12;

  /// Advances the clock forward by [minutes] (negative values ignored).
  void advanceMinutes(int minutes) {
    if (minutes <= 0) return;
    _totalMinutes += minutes;
  }

  /// Formats time in Egyptian Arabic 12-hour format, e.g. `اليوم 1 · 06:00 ص`.
  String formatArabic() {
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    final period = isPm ? 'م' : 'ص';
    return 'اليوم $day · $hh:$mm $period';
  }

  /// Formats just the clock portion in 12-hour format, e.g. `06:00 ص`.
  String formatTimeArabic() {
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    final period = isPm ? 'م' : 'ص';
    return '$hh:$mm $period';
  }

  /// Formats in English AM/PM (useful for logs/tests).
  String formatEnglish() {
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    final period = isPm ? 'PM' : 'AM';
    return 'Day $day · $hh:$mm $period';
  }

  GameClock copy() => GameClock(totalMinutes: _totalMinutes);
}

