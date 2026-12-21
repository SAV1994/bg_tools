import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/utils/export.dart';
import 'package:bg_tools/core/widgets/export.dart';
import 'package:bg_tools/features/session_runner/utils/export.dart';

class SessionStopScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final List<dynamic> counterData;
  final Function(VoidCallback) rootSetState;

  const SessionStopScreen({
    super.key,
    required this.data,
    required this.counterData,
    required this.rootSetState,
  });

  @override
  ConsumerState<SessionStopScreen> createState() => _SessionStopScreenState();
}

class _SessionStopScreenState extends ConsumerState<SessionStopScreen> {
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

            if (widget.data['finishedAt'] == null)
              ElapsedTimeWidget(
                startDateTime: DateTime.parse(widget.data['startedAt']),
                pauseDuration: widget.data['pauseDuration'],
                onPausedFrom: widget.data['pausedAt'] == null
                    ? null
                    : DateTime.parse(widget.data['pausedAt']),
              ),

            Expanded(
              flex: 1,
              child: Center(
                child: PulsingButton(
                  title: widget.data['pausedAt'] == null
                      ? 'Закончить'
                      : 'Возобновить',
                  icon: widget.data['pausedAt'] == null
                      ? Icons.stop
                      : Icons.play_arrow_outlined,
                  onPressed: () {
                    widget.rootSetState(() {
                      if (widget.data['pausedAt'] == null) {
                        widget.data['finishedAt'] = DateTime.now()
                            .toIso8601String();
                      } else {
                        final Duration duration =
                            getDuration(
                                  DateTime.now(),
                                  DateTime.parse(widget.data['pausedAt']),
                                  convertToStr: false,
                                )
                                as Duration;
                        setState(() {
                          increaseEnsureCounter(
                            widget.data,
                            'pauseDuration',
                            duration.inSeconds,
                          );
                          widget.data['pausedAt'] = null;
                        });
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
