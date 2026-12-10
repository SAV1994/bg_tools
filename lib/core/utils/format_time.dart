String formatMinutes(int totalMinutes) {
  final hours = totalMinutes ~/ 60; // Целое количество часов
  final minutes = totalMinutes % 60; // Остаток минут
  if (hours > 0) {
    return '$hours ч $minutes мин';
  } else {
    return '$minutes мин';
  }
}

String formatDuration(int totalSeconds) {
  final duration = Duration(seconds: totalSeconds);
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);

  return '${hours.toString().padLeft(2, '0')}ч '
      '${minutes.toString().padLeft(2, '0')}м '
      '${seconds.toString().padLeft(2, '0')}с';
}
