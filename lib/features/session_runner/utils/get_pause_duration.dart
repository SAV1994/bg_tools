import 'package:bg_tools/core/utils/export.dart';

int getPauseDuration(Map<String, dynamic> data) {
  int duration = data['pauseDuration'];
  if (data['pausedAt'] != null) {
    final Duration currentPauseDuration =
        getDuration(
              DateTime.parse(data['pausedAt']),
              DateTime.now(),
              convertToStr: false,
            )
            as Duration;

    duration += currentPauseDuration.inSeconds;
  }

  return duration;
}
