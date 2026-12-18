import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/consts/export.dart';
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
                child: widget.data['pausedAt'] == null
                    ? PulsingButton(
                        title: widget.data['startedAt'] == null
                            ? 'Начать'
                            : 'Закончить',
                        icon: widget.data['startedAt'] == null
                            ? Icons.play_arrow
                            : Icons.pan_tool,
                        onPressed: () {
                          if (widget.data['startedAt'] == null) {
                            widget.rootSetState(
                              () => widget.data['startedAt'] = DateTime.now()
                                  .toIso8601String(),
                            );
                          } else {
                            widget.rootSetState(
                              () => widget.data['finishedAt'] = DateTime.now()
                                  .toIso8601String(),
                            );
                          }
                        },
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pause, color: goldColor, size: 40),
                          Text(
                            'Приостановлено',
                            style: TextStyle(fontSize: 25),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
