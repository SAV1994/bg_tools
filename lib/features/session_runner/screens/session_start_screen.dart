import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/utils/export.dart';
import 'package:bg_tools/core/widgets/datetime_card.dart';
import 'package:bg_tools/core/widgets/pulsing_buttom.dart';

class SessionStartScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final List<dynamic> counterData;
  final Function(VoidCallback) rootSetState;

  const SessionStartScreen({
    super.key,
    required this.data,
    required this.counterData,
    required this.rootSetState,
  });

  @override
  ConsumerState<SessionStartScreen> createState() => _SessionStartScreenState();
}

class _SessionStartScreenState extends ConsumerState<SessionStartScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Column(
          children: [
            if (widget.data['startedAt'] != null)
              DateTimeDisplay(
                dateTime: DateTime.parse(widget.data['startedAt']),
              ),
            Expanded(
              flex: 1,
              child: Center(
                child: PulsingButton(
                  title: widget.data['startedAt'] == null
                      ? 'Начать'
                      : widget.data['pausedAt'] == null
                      ? 'Приостановить'
                      : 'Возобновить',
                  icon: widget.data['startedAt'] == null
                      ? Icons.play_arrow
                      : widget.data['pausedAt'] == null
                      ? Icons.pause
                      : Icons.play_arrow_outlined,
                  onPressed: () {
                    widget.rootSetState(() {
                      if (widget.data['startedAt'] == null) {
                        widget.data['startedAt'] = DateTime.now()
                            .toIso8601String();
                      } else if (widget.data['pausedAt'] == null) {
                        widget.data['pausedAt'] = DateTime.now()
                            .toIso8601String();
                      } else {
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
