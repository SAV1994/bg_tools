import 'package:bg_tools/core/database/app_database.dart';
import 'package:bg_tools/core/utils/get_duration.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/providers/database_providers.dart';

Future<void> handleSessions(
  BuildContext context,
  WidgetRef ref,
  bool mounted,
) async {
  final gamingSessionDao = ref.read(gamingSessionDaoProvider);
  final List<GamingSessionData> sessionsData = await gamingSessionDao.getAll();

  for (final GamingSessionData item in sessionsData) {
    final GamingSession session = item.gamingSession;
    final Duration duration =
        getDuration(session.startedAt, session.finishedAt, convertToStr: false)
            as Duration;
    await gamingSessionDao.updOnlyInstance(
      session.id,
      GamingSessionsCompanion(duration: Value(duration.inSeconds)),
    );
  }

  if (mounted) {
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Продолжительность заполнена')));
  }
}
