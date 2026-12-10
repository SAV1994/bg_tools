import 'package:drift/drift.dart';

import 'package:bg_tools/core/database/tables/game.dart';

/// Таблица Файлы игры
class GameFiles extends Table {
  IntColumn get id => integer().autoIncrement()(); // ID
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)(); // Игра
  TextColumn get filePath => text()(); // Путь к файлу
  TextColumn get name => text().withLength(min: 1, max: 255)(); // Название
  TextColumn get comment => text().nullable()(); // Комментарий
  DateTimeColumn get createdAt => dateTime()(); // Время создания
}
