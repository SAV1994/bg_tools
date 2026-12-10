import 'package:bg_tools/core/database/tables/gaming_session.dart';
import 'package:drift/drift.dart';

import 'package:bg_tools/core/database/tables/game.dart';

/// Таблица Фотографии игры
class GamePhotos extends Table {
  IntColumn get id => integer().autoIncrement()(); // ID
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)(); // Игра
  IntColumn get sessionId => integer().nullable().references(
    GamingSessions,
    #id,
    onDelete: KeyAction.setNull,
  )(); // Игровая сессия
  TextColumn get photoPath => text()(); // Путь к фотографии
  TextColumn get comment => text().nullable()(); // Комментарий
  DateTimeColumn get createdAt => dateTime()(); // Время создания
}
