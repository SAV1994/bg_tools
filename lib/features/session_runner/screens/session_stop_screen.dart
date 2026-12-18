import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/consts/export.dart';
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
                child: widget.data['pausedAt'] == null
                    ? PulsingButton(
                        title: 'Закончить',
                        icon: Icons.pan_tool,
                        onPressed: () {
                          widget.rootSetState(
                            () => widget.data['finishedAt'] = DateTime.now()
                                .toIso8601String(),
                          );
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
