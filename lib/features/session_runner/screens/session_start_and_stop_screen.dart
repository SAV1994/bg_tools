import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/utils/export.dart';
import 'package:bg_tools/core/widgets/export.dart';
import 'package:bg_tools/features/session_runner/utils/get_pause_duration.dart';

class SessionStartStopScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final List<dynamic> counterData;
  final Function(VoidCallback) rootSetState;

  const SessionStartStopScreen({
    super.key,
    required this.data,
    required this.counterData,
    required this.rootSetState,
  });

  @override
  ConsumerState<SessionStartStopScreen> createState() =>
      _SessionStopScreenState();
}

class _SessionStopScreenState extends ConsumerState<SessionStartStopScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Column(
          children: [
            if (widget.data['finishedAt'] != null)
              DateTimeDisplay(
                dateTime: DateTime.parse(widget.data['startedAt']),
                secondDateTime: DateTime.parse(widget.data['finishedAt']),
                pauseDuration: getPauseDuration(widget.data),
              ),

            if (widget.data['startedAt'] != null &&
                widget.data['finishedAt'] == null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Время начала сессии', style: TextStyle(fontSize: 20)),
                ],
              ),
              DateTimeDisplay(
                dateTime: DateTime.parse(widget.data['startedAt']),
              ),
              ElapsedTimeWidget(
                startDateTime: DateTime.parse(widget.data['startedAt']),
                pauseDuration: widget.data['pauseDuration'],
                onPausedFrom: widget.data['pausedAt'] == null
                    ? null
                    : DateTime.parse(widget.data['pausedAt']),
              ),
            ],

            Expanded(
              flex: 1,
              child: Center(
                child: PulsingButton(
                  title: widget.data['pausedAt'] != null
                      ? 'Возобновить'
                      : widget.data['startedAt'] == null
                      ? 'Начать'
                      : 'Закончить',
                  icon: widget.data['pausedAt'] != null
                      ? Icons.play_arrow_outlined
                      : widget.data['startedAt'] == null
                      ? Icons.play_arrow
                      : Icons.pan_tool,
                  onPressed: () {
                    widget.rootSetState(() {
                      if (widget.data['pausedAt'] != null) {
                        final Duration duration =
                            getDuration(
                                  DateTime.now(),
                                  DateTime.parse(widget.data['pausedAt']),
                                  convertToStr: false,
                                )
                                as Duration;
                        increaseEnsureCounter(
                          widget.data,
                          'pauseDuration',
                          duration.inSeconds,
                        );
                        widget.data['pausedAt'] = null;
                      } else if (widget.data['startedAt'] == null) {
                        widget.data['startedAt'] = DateTime.now()
                            .toIso8601String();
                      } else {
                        widget.data['finishedAt'] = DateTime.now()
                            .toIso8601String();
                      }
                    });
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
