import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/database/app_database.dart';
import 'package:bg_tools/core/database/tables/gaming_session.dart';
import 'package:bg_tools/core/database/tables/gaming_sessions_expansions.dart';
import 'package:bg_tools/core/database/tables/gaming_sessions_gamers.dart';
import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/utils/export.dart';

part 'gaming_session_dao.g.dart';

@DriftAccessor(
  tables: [GamingSessions, GamingSessionsGamers, GamingSessionsExpansions],
)
class GamingSessionDao extends DatabaseAccessor<AppDatabase>
    with _$GamingSessionDaoMixin {
  GamingSessionDao(super.db);

  // Создание новой записи
  Future<int> create(
    GamingSessionsCompanion gamingSession,
    List<GamingSessionGamerData?> gamersData,
    Set<int> expansionIds,
  ) async {
    GamingSession? rootGamingSession;
    final int? rootSessionId = gamingSession.rootSessionId.value;
    if (rootSessionId != null) {
      final GamingSession? rootSession = await getSingle(rootSessionId);
      if (!rootSession!.isFinished) {
        gamingSession = gamingSession.copyWith(
          isRoot: Value(rootSession.isRoot),
        );
      }

      if (gamingSession.isFinished.value) {
        if (!rootSession.isFinished) {
          gamingSession = gamingSession.copyWith(
            rootSessionId: Value(rootSession.rootSessionId),
            isRoot: Value(rootSession.isRoot),
          );
          rootGamingSession = rootSession;
        }
      }
    }

    int gamingSessionId = await into(gamingSessions).insert(gamingSession);

    for (final gamerData in gamersData) {
      await into(gamingSessionsGamers).insert(
        GamingSessionsGamersCompanion(
          gamingSessionId: Value(gamingSessionId),
          gamerId: Value(gamerData!.gamer.id),
          score: Value(gamerData.score),
          place: Value(gamerData.place),
          turnOrder: Value(gamerData.turnOrder),
          team: Value(gamerData.team),
          data: Value(
            (gamerData.data != null) ? jsonEncode(gamerData.data) : null,
          ),
        ),
      );
    }

    for (final expansionId in expansionIds) {
      await into(gamingSessionsExpansions).insert(
        GamingSessionsExpansionsCompanion(
          gamingSessionId: Value(gamingSessionId),
          gameId: Value(expansionId),
        ),
      );
    }

    if (rootGamingSession != null) {
      final GamingSession? newGamingSession = await getSingle(gamingSessionId);
      final List<int> unfinishedSessionsList = [];
      unfinishedSessionsList.add(rootGamingSession.id);

      final List<GamingSession> unfinishedSessions = await getBySession(
        rootGamingSession.id,
        isRoot: rootGamingSession.isRoot,
      );
      if (unfinishedSessions.isNotEmpty) {
        unfinishedSessionsList.addAll(
          unfinishedSessions.map((gs) => gs.id).toList(),
        );
      }

      await (update(
        gamingSessions,
      )..where((gs) => gs.id.isIn(unfinishedSessionsList))).write(
        GamingSessionsCompanion(
          rootSessionId: Value(newGamingSession!.id),
          isRoot: Value(newGamingSession.isRoot),
        ),
      );
    }

    return gamingSessionId;
  }

  // Редактирование
  Future<bool> updInstance(
    int gamingSessionId,
    GamingSessionsCompanion gamingSession,
    List<GamingSessionGamerData?> gamersData,
    Set<int> expansionIds,
  ) async {
    // 1. Обновляем
    final updateResult = await (update(
      gamingSessions,
    )..where((gs) => gs.id.equals(gamingSessionId))).write(gamingSession);
    // 2. Удаляем старые связи
    await (delete(
      gamingSessionsGamers,
    )..where((gg) => gg.gamingSessionId.equals(gamingSessionId))).go();
    await (delete(
      gamingSessionsExpansions,
    )..where((ge) => ge.gamingSessionId.equals(gamingSessionId))).go();
    // 3. Добавляем новые связи
    for (final gamerData in gamersData) {
      await into(gamingSessionsGamers).insert(
        GamingSessionsGamersCompanion(
          gamingSessionId: Value(gamingSessionId),
          gamerId: Value(gamerData!.gamer.id),
          score: Value(gamerData.score),
          place: Value(gamerData.place),
          turnOrder: Value(gamerData.turnOrder),
          team: Value(gamerData.team),
          data: Value(
            (gamerData.data != null) ? jsonEncode(gamerData.data) : null,
          ),
        ),
      );
    }

    for (final expansionId in expansionIds) {
      await into(gamingSessionsExpansions).insert(
        GamingSessionsExpansionsCompanion(
          gamingSessionId: Value(gamingSessionId),
          gameId: Value(expansionId),
        ),
      );
    }

    final GamingSession? updatedGamingSession = await getSingle(
      gamingSessionId,
    );
    await (update(gamingSessions)..where(
          (gs) =>
              gs.rootSessionId.equals(updatedGamingSession!.id) &
              gs.isFinished.isValue(false),
        ))
        .write(
          GamingSessionsCompanion(isRoot: Value(updatedGamingSession!.isRoot)),
        );

    return updateResult > 0;
  }

  // Редактирование (только сессия)
  Future<bool> updOnlyInstance(
    int gamingSessionId,
    GamingSessionsCompanion gamingSession,
  ) async {
    final updateResult = await (update(
      gamingSessions,
    )..where((gs) => gs.id.equals(gamingSessionId))).write(gamingSession);

    return updateResult > 0;
  }

  // Удаление
  Future<int> delInstance(int gamingSessionId) async {
    return await (delete(
      gamingSessions,
    )..where((g) => g.id.equals(gamingSessionId))).go();
  }

  // Удаление всех записей
  Future<int> delAll() async {
    return await delete(gamingSessions).go();
  }

  // Игровые сессии
  Future<List<GamingSessionData>> getFinished({
    int? gameId,
    DateTime? periodStart,
    DateTime? periodEnd,
  }) async {
    SimpleSelectStatement query = _getFilteredQuery(
      query: _getBaseQuery(),
      isFinished: true,
      gameId: gameId,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    final joinedQuery = query.join([
      innerJoin(games, games.id.equalsExp(gamingSessions.gameId)),
    ]);

    final rows = await joinedQuery.get();
    final List<GamingSessionData> gamingSessionsData = [];
    for (final row in rows) {
      final GamingSessionData gamingSessionData = await _getGamingSessionData(
        row,
      );
      gamingSessionsData.add(gamingSessionData);
    }

    return gamingSessionsData;
  }

  // Игровые сессии (полная информация)
  Future<List<GamingSessionFullData>> getFinishedFullData({
    int? gameId,
    DateTime? periodStart,
    DateTime? periodEnd,
  }) async {
    SimpleSelectStatement query = _getFilteredQuery(
      query: _getBaseQuery(),
      isFinished: true,
      gameId: gameId,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    final joinedQuery = query.join([
      innerJoin(games, games.id.equalsExp(gamingSessions.gameId)),
      innerJoin(
        gamingSessionsGamers,
        gamingSessionsGamers.gamingSessionId.equalsExp(gamingSessions.id),
      ),
      innerJoin(gamers, gamers.id.equalsExp(gamingSessionsGamers.gamerId)),
    ]);

    final rows = await joinedQuery.get();

    final Map<int, dynamic> sessionsData = {};
    for (TypedResult row in rows) {
      final Game game = row.readTable(games);
      final GamingSession gamingSession = row.readTable(gamingSessions);
      final GamingSessionsGamer gamingSessionsGamer = row.readTable(
        gamingSessionsGamers,
      );
      final Gamer gamer = row.readTable(gamers);
      final GamingSessionGamerData gamerData = GamingSessionGamerData(
        gamer: gamer,
        score: gamingSessionsGamer.score,
        place: gamingSessionsGamer.place,
        turnOrder: gamingSessionsGamer.turnOrder,
        team: gamingSessionsGamer.team,
      );
      if (sessionsData[gamingSession.id] == null) {
        sessionsData[gamingSession.id] = {
          'gamingSession': gamingSession,
          'game': game,
          'gamers': [gamerData],
        };
      } else {
        sessionsData[gamingSession.id]['gamers'].add(gamerData);
      }
    }

    final List<GamingSessionFullData> sessionsFullData = [];
    for (final entry in sessionsData.entries) {
      entry.value['gamers'].sort((a, b) {
        final placeA = a.place as int? ?? pseudoInfNum;
        final placeB = b.place as int? ?? pseudoInfNum;

        return placeA.compareTo(placeB);
      });

      final GamingSession session = entry.value['gamingSession'];
      final int duration = await _getDuration(session);

      sessionsFullData.add(
        GamingSessionFullData(
          gamingSession: session,
          game: entry.value['game'],
          expansions: [],
          selectedExpansionIds: {},
          gamers: entry.value['gamers'],
          sessionParts: [],
          linkedSessions: [],
          totalDuration: duration,
        ),
      );
    }

    return sessionsFullData;
  }

  // Игровые сессии
  Future<List<GamingSessionData>> getAll() async {
    SimpleSelectStatement query = _getBaseQuery();
    final joinedQuery = query.join([
      innerJoin(games, games.id.equalsExp(gamingSessions.gameId)),
    ]);

    final rows = await joinedQuery.get();
    final List<GamingSessionData> gamingSessionsData = [];
    for (final row in rows) {
      final GamingSessionData gamingSessionData = await _getGamingSessionData(
        row,
      );
      gamingSessionsData.add(gamingSessionData);
    }

    return gamingSessionsData;
  }

  // Игровые сессии с пагинацией
  Future<List<GamingSessionData>> getPaginated({
    required int page,
    required int pageSize,
    required bool reverseOrdering,
    bool? isFinished,
    int? gameId,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? gameTypeId,
    String? searchQuery,
  }) async {
    final offset = page * pageSize;

    SimpleSelectStatement query = _getFilteredQuery(
      query: _getBaseQuery(reverse: reverseOrdering),
      isFinished: isFinished,
      gameId: gameId,
      periodStart: periodStart,
      periodEnd: periodEnd,
      gameTypeId: gameTypeId,
      searchQuery: searchQuery,
    )..limit(pageSize, offset: offset);
    final joinedQuery = query.join([
      innerJoin(games, games.id.equalsExp(gamingSessions.gameId)),
    ]);

    final rows = await joinedQuery.get();
    final List<GamingSessionData> gamingSessionsData = [];
    for (final row in rows) {
      final GamingSessionData gamingSessionData = await _getGamingSessionData(
        row,
      );
      gamingSessionsData.add(gamingSessionData);
    }

    return gamingSessionsData;
  }

  // Общее число игровых сессий, соответствующих условию
  Future<int> getTotalCount({
    bool? isFinished,
    int? gameId,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? gameTypeId,
    String? searchQuery,
  }) async {
    SimpleSelectStatement<$GamingSessionsTable, GamingSession> query = select(
      gamingSessions,
    );
    query = _getFilteredQuery(
      query: query,
      isFinished: isFinished,
      gameId: gameId,
      periodStart: periodStart,
      periodEnd: periodEnd,
      gameTypeId: gameTypeId,
      searchQuery: searchQuery,
    );

    return await query.get().then((list) => list.length);
  }

  // Дополнения, использованные в игровой сессии
  Future<List<Game>> getExpansions(int gamingSessionId) async {
    final query = select(games).join([
      innerJoin(
        gamingSessionsExpansions,
        gamingSessionsExpansions.gameId.equalsExp(games.id),
      ),
    ])..where(gamingSessionsExpansions.gamingSessionId.equals(gamingSessionId));

    final results = await query.get();
    return results.map((row) => row.readTable(games)).toList();
  }

  // Игроки, участвовавшие в игровой сессии
  Future<List<GamingSessionGamerData>> getPlayers(int gamingSessionId) async {
    final query =
        select(gamingSessionsGamers).join([
            innerJoin(
              gamers,
              gamers.id.equalsExp(gamingSessionsGamers.gamerId),
            ),
          ])
          ..where(gamingSessionsGamers.gamingSessionId.equals(gamingSessionId))
          ..orderBy([
            OrderingTerm(
              expression: gamingSessionsGamers.turnOrder,
              mode: OrderingMode.asc,
            ),
          ]);

    final rows = await query.get();

    return rows.map((row) {
      final Gamer gamer = row.readTable(gamers);
      final GamingSessionsGamer gamerInfo = row.readTable(gamingSessionsGamers);
      return GamingSessionGamerData(
        gamer: gamer,
        score: gamerInfo.score,
        place: gamerInfo.place,
        turnOrder: gamerInfo.place,
        team: gamerInfo.team,
        data: (gamerInfo.data != null)
            ? jsonDecode(gamerInfo.data!)
            : getPlayerInitialData(),
      );
    }).toList();
  }

  // Игровая сессия
  Future<GamingSession?> getSingle(int gamingSessionId) async {
    return await (select(
      gamingSessions,
    )..where((g) => g.id.equals(gamingSessionId))).getSingleOrNull();
  }

  // Последняя сессия
  Future<GamingSessionData?> getLast() async {
    SimpleSelectStatement query = _getFilteredQuery(
      query: _getBaseQuery(reverse: true),
      isFinished: true,
    )..limit(1);
    final joinedQuery = query.join([
      innerJoin(games, games.id.equalsExp(gamingSessions.gameId)),
    ]);

    final rows = await joinedQuery.get();
    final GamingSessionData gamingSessionData = await _getGamingSessionData(
      rows.first,
    );
    return gamingSessionData;
  }

  // Игровая сессия со всеми игроками
  Future<GamingSessionFullData?> getFullInfo(int gamingSessionId) async {
    final gamingSession = await getSingle(gamingSessionId);

    if (gamingSession == null) return null;

    // Получаем игроков с дополнительной информацией из связующей таблицы
    final query =
        select(gamers).join([
            innerJoin(
              gamingSessionsGamers,
              gamingSessionsGamers.gamerId.equalsExp(gamers.id),
            ),
          ])
          ..where(gamingSessionsGamers.gamingSessionId.equals(gamingSessionId))
          ..orderBy([
            OrderingTerm.asc(
              gamingSessionsGamers.place,
              nulls: NullsOrder.last,
            ),
          ]);

    final Game? game = await (select(
      games,
    )..where((g) => g.id.equals(gamingSession.gameId))).getSingleOrNull();

    final rows = await query.get();
    final gamersInfo = rows.map((row) {
      final Gamer gamer = row.readTable(gamers);
      final GamingSessionsGamer gamerInfo = row.readTable(gamingSessionsGamers);

      return GamingSessionGamerData(
        gamer: gamer,
        score: gamerInfo.score,
        place: gamerInfo.place,
        turnOrder: gamerInfo.turnOrder,
        team: gamerInfo.team,
        data: (gamerInfo.data != null)
            ? jsonDecode(gamerInfo.data!)
            : getPlayerInitialData(),
      );
    }).toList();

    final expansions = await getExpansions(gamingSessionId);
    final selectedExpansionIds = expansions.map((g) => g.id).toSet();
    final List<GamingSession> sessionParts = await getBySession(
      gamingSessionId,
      isRoot: gamingSession.isRoot,
    );
    final List<GamingSession> linkedSessions = await getBySession(
      gamingSessionId,
      isFinished: true,
    );

    GamingSession? rootSession;
    if (gamingSession.rootSessionId != null) {
      rootSession = await getSingle(gamingSession.rootSessionId!);
    }

    final int duration = await _getDuration(gamingSession);

    return GamingSessionFullData(
      gamingSession: gamingSession,
      game: game!,
      expansions: expansions,
      selectedExpansionIds: selectedExpansionIds,
      gamers: gamersInfo,
      rootSession: rootSession,
      sessionParts: sessionParts,
      linkedSessions: linkedSessions,
      totalDuration: duration,
    );
  }

  // Все корневые сессии по игре
  Future<List<GamingSession>> getByGame(
    int gameId,
    int gameTypeId, {
    int? excludeId,
  }) async {
    final root = alias(gamingSessions, 'root');

    final query = select(gamingSessions).join([
      leftOuterJoin(root, root.id.equalsExp(gamingSessions.rootSessionId)),
    ]);

    query.where(
      gamingSessions.gameId.equals(gameId) &
          gamingSessions.gameType.equals(gameTypeId) &
          ((gamingSessions.isRoot.isValue(true) &
                  gamingSessions.rootSessionId.isNull()) |
              (gamingSessions.isFinished.isValue(false) &
                  (gamingSessions.rootSessionId.isNull() |
                      gamingSessions.isRoot.isValue(false) &
                          root.isRoot.isValue(true) &
                          root.isFinished.isValue(true)))),
    );

    if (excludeId != null) {
      query.where(gamingSessions.id.isNotValue(excludeId));
    }

    query.orderBy([
      OrderingTerm(
        expression: gamingSessions.startedAt,
        mode: OrderingMode.desc,
      ),
    ]);

    final rows = await query.get();

    return rows.map((row) => row.readTable(gamingSessions)).toList();
  }

  // Все дочерние сессии
  Future<List<GamingSession>> getBySession(
    int gamingSessionId, {
    bool isFinished = false,
    bool isRoot = false,
  }) async {
    final sessions =
        await (select(gamingSessions)..where(
              (gs) =>
                  gs.rootSessionId.equals(gamingSessionId) &
                  gs.isFinished.equals(isFinished) &
                  gs.isRoot.equals(isRoot),
            ))
            .get();

    return sessions.toList();
  }

  Future<GamingSessionData> _getGamingSessionData(TypedResult row) async {
    final Game game = row.readTable(games);
    final GamingSession gamingSession = row.readTable(gamingSessions);

    final int duration = await _getDuration(gamingSession);

    return GamingSessionData(
      gamingSession: gamingSession,
      game: game,
      totalDuration: duration,
    );
  }

  Future<int> _getDuration(GamingSession gamingSession) async {
    final durationQ = gamingSessions.duration.sum();
    final query = selectOnly(gamingSessions)
      ..addColumns([durationQ])
      ..where(
        gamingSessions.rootSessionId.equals(gamingSession.id) &
            gamingSessions.isFinished.isValue(false),
      );

    final sumRow = await query.getSingle();
    int duration = sumRow.read(durationQ) ?? 0;
    duration += gamingSession.duration;

    return duration;
  }

  SimpleSelectStatement<$GamingSessionsTable, GamingSession> _getBaseQuery({
    bool reverse = false,
  }) {
    return select(gamingSessions)..orderBy([
      (gs) => OrderingTerm(
        expression: gs.startedAt,
        mode: reverse ? OrderingMode.desc : OrderingMode.asc,
      ),
    ]);
  }

  SimpleSelectStatement<$GamingSessionsTable, GamingSession> _getFilteredQuery({
    required SimpleSelectStatement<$GamingSessionsTable, GamingSession> query,
    bool? isFinished,
    int? gameId,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? gameTypeId,
    String? searchQuery,
  }) {
    if (isFinished != null) {
      query = query..where((gs) => gs.isFinished.equals(isFinished));
    }

    if (gameId != null) {
      query = query..where((gs) => gs.gameId.equals(gameId));
    }

    if (periodStart != null) {
      query = query
        ..where((gs) => gs.finishedAt.isBiggerOrEqualValue(periodStart));
    }

    if (periodEnd != null) {
      query = query
        ..where((gs) => gs.finishedAt.isSmallerOrEqualValue(periodEnd));
    }

    if (gameTypeId != null) {
      query = query..where((gs) => gs.gameType.equals(gameTypeId));
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query..where((gs) => gs.comment.contains(searchQuery));
    }

    return query;
  }
}
