import 'package:bg_tools/core/app_data.dart';
import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/custom_exceptions.dart';
import 'package:bg_tools/core/utils/get_duration.dart';
import 'package:bg_tools/features/session_runner/categories.dart';
import 'package:bg_tools/features/session_runner/scenarios/structures.dart';
import 'package:bg_tools/features/session_runner/screens/export.dart';
import 'package:bg_tools/features/session_runner/utils/export.dart';

final rootSessionSelectStep = ScenarioStep(
  title: 'Базовые параметры',
  description:
      'Вы можете выбрать записанную ранее сессию для сохранения связи между '
      'серией игровых сессий. Может быть актуально для игр-компаний или если '
      'Вы были вынуждены прервать партию и хотите её доиграть',
  contentBuilder: (data, counterData, rootSetState) =>
      FirstScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['roundsType'] == RoundsTypeEnum.fix.id &&
        (data['totalRounds'] == null || data['totalRounds'] < 1)) {
      throw StepWizardException('Укажите количество раундов');
    } else if ([
      RoundsTypeEnum.dynamic.id,
      RoundsTypeEnum.condition.id,
    ].contains(data['roundsType'])) {
      data['totalRounds'] = pseudoInfNum;
    }

    if (data['gameHostType'] == GameHostTypeEnum.master.id &&
        data['master'] == null) {
      throw StepWizardException('Укажите ведущего');
    }
  },
);

final numberTeamsStep = ScenarioStep(
  title: 'Количество команд',
  description: 'Укажите количество команд',
  contentBuilder: (data, counterData, rootSetState) =>
      NumberTeamsScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['numberTeams'] == null) {
      throw StepWizardException('Укажите количество команд');
    }
  },
);

final teamManagementStep = ScenarioStep(
  title: 'Определение команд',
  description: 'Распределите игроков между командами',
  contentBuilder: (data, counterData, rootSetState) =>
      TeamManagementScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['gamers'].isEmpty) {
      throw StepWizardException('Добавте игроков');
    }

    Set<int> teamIds = {};
    for (final Map<String, dynamic> gamerData in data['gamers']) {
      teamIds.add(gamerData['team']);
    }

    if (data['numberTeams'] - teamIds.length > 0) {
      if (data['type'] == GameTypeEnum.secretTeams.id) {
        data['teamsData'].removeWhere(
          (key, value) => !teamIds.contains(int.parse(key)),
        );
      } else {
        throw StepWizardException('Не все команды заполненны');
      }
    }

    final List<dynamic> claenedGamersData = cleanGamersData(
      data['gamers'],
      saveTeam: true,
    );
    AppDataManager.saveLastSessionTeams(claenedGamersData);
  },
);

final gamersSelectStep = ScenarioStep(
  title: 'Игроки',
  description: 'Выбирать игроков лучше в том же порядке, как они сидят',
  contentBuilder: (data, counterData, rootSetState) =>
      GamersSelectScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['gamers'].isEmpty) {
      throw StepWizardException('Добавте игроков');
    } else if (data['type'] != GameTypeEnum.solo.id &&
        data['gamers'].length == 1) {
      throw StepWizardException('Недостаточно игроков для данного режима');
    }

    final List<dynamic> claenedGamersData = cleanGamersData(data['gamers']);
    if (data['type'] == GameTypeEnum.solo.id) {
      AppDataManager.saveLastSessionGamer(claenedGamersData);
    } else {
      AppDataManager.saveLastSessionGamers(claenedGamersData);
    }
  },
);

final gamersTurnOrderStep = ScenarioStep(
  title: 'Порядок хода',
  description: 'Определие порядок вручную или воспользуйтесь рандомайзером',
  contentBuilder: (data, counterData, rootSetState) =>
      GamersTurnOrderScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final sessionStartStep = ScenarioStep(
  title: 'Запуск сессии',
  description: 'Установка времени начала сессии',
  contentBuilder: (data, counterData, rootSetState) => SessionStartScreen(
    data: data,
    counterData: counterData,
    rootSetState: rootSetState,
  ),
  validator: (data) {
    if (data['startedAt'] == null) {
      throw StepWizardException('Запустите сессию');
    }
  },
);

final sessionStartStopStep = ScenarioStep(
  title: 'Трекинг сессии',
  description: 'Фиксирование времени сессии',
  contentBuilder: (data, counterData, rootSetState) => SessionStartStopScreen(
    data: data,
    counterData: counterData,
    rootSetState: rootSetState,
  ),
  validator: (data) {
    if (data['startedAt'] == null) {
      throw StepWizardException('Запустите сессию');
    }
    if (data['finishedAt'] == null) {
      throw StepWizardException('Остановите сессию');
    }

    final Duration duration =
        getDuration(
              DateTime.parse(data['startedAt']),
              DateTime.parse(data['finishedAt']),
              convertToStr: false,
            )
            as Duration;
    data['duration'] = duration.inSeconds - data['pauseDuration'];
  },
);

final roundsStep = ScenarioStep(
  title: 'Подсчёт по раундами',
  description: 'Заполните результаты',
  contentBuilder: (data, counterData, rootSetState) =>
      ScoreRoundScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['roundsType'] == RoundsTypeEnum.fix.id) {
      if (data['round'] != data['totalRounds']) {
        throw StepWizardException('Нужно завершить все раунды');
      }
    } else if (data['roundsType'] == RoundsTypeEnum.condition.id) {
      final int roundsScoreLimit = data['roundsScoreLimit'];
      if (data['teamPointType'] == TeamPointTypeEnum.general.id) {
        final int? generalScore =
            data['teamsData'][TeamsEnum.red.id.toString()]['score'];
        if (generalScore == null ||
            (roundsScoreLimit < 0 && generalScore > roundsScoreLimit ||
                roundsScoreLimit >= 0 && generalScore < roundsScoreLimit)) {
          throw StepWizardException('Не выполнено граничное условие');
        }
      } else {
        bool isFinished = false;
        for (final Map<String, dynamic> gamerData in data['gamers']) {
          if (isFinished == false && gamerData['score'] != null) {
            isFinished =
                roundsScoreLimit < 0 &&
                    gamerData['score'] <= roundsScoreLimit ||
                roundsScoreLimit >= 0 && gamerData['score'] >= roundsScoreLimit;
          }
        }

        if (!isFinished) {
          throw StepWizardException('Не выполнено граничное условие');
        }
      }
    }
  },
);

final teamRoundsStep = ScenarioStep(
  title: 'Подсчёт по раундами',
  description: 'Заполните результаты',
  contentBuilder: (data, counterData, rootSetState) =>
      TeamScoreRoundScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['roundsType'] == RoundsTypeEnum.fix.id) {
      if (data['round'] != data['totalRounds']) {
        throw StepWizardException('Нужно завершить все раунды');
      }
    } else if (data['roundsType'] == RoundsTypeEnum.condition.id) {
      final int roundsScoreLimit = data['roundsScoreLimit'];
      if (data['teamPointType'] == TeamPointTypeEnum.general.id) {
        bool isFinished = false;
        for (final Map<String, dynamic> teamData in data['teamsData'].values) {
          if (isFinished == false) {
            isFinished =
                roundsScoreLimit < 0 &&
                    teamData['score'] != null &&
                    teamData['score'] <= roundsScoreLimit ||
                roundsScoreLimit >= 0 && teamData['score'] >= roundsScoreLimit;
          }
        }
      } else {
        bool isFinished = false;
        for (final Map<String, dynamic> gamerData in data['gamers']) {
          if (isFinished == false && gamerData['score'] != null) {
            isFinished =
                roundsScoreLimit < 0 &&
                    gamerData['score'] <= roundsScoreLimit ||
                roundsScoreLimit >= 0 && gamerData['score'] >= roundsScoreLimit;
          }
        }

        if (!isFinished) {
          throw StepWizardException('Не выполнено граничное условие');
        }
      }
    }
  },
);

final sessionStopStep = ScenarioStep(
  title: 'Конец сессии',
  description: 'Установка времени конца сессии',
  contentBuilder: (data, counterData, rootSetState) => SessionStopScreen(
    data: data,
    counterData: counterData,
    rootSetState: rootSetState,
  ),
  validator: (data) {
    if (data['finishedAt'] == null) {
      throw StepWizardException('Остановите сессию');
    }

    final Duration duration =
        getDuration(
              DateTime.parse(data['startedAt']),
              DateTime.parse(data['finishedAt']),
              convertToStr: false,
            )
            as Duration;
    data['duration'] = duration.inSeconds - data['pauseDuration'];
  },
);

final oneWinnerSelectStep = ScenarioStep(
  title: 'Выбор победителя',
  description: 'Выберите победителя',
  contentBuilder: (data, counterData, rootSetState) =>
      OneWinnerSelectScreen(data: data, counterData: counterData),
  validator: (data) {
    final Map<String, dynamic>? winner = data['gamers'].firstWhere(
      (gameData) => gameData['place'] == 1,
      orElse: () => null,
    );
    if (winner == null) {
      throw StepWizardException('Выберите победителя');
    }
  },
);

final teamOneWinnerSelectStep = ScenarioStep(
  title: 'Выбор победителя',
  description: 'Выберите победителя',
  contentBuilder: (data, counterData, rootSetState) =>
      TeamOneWinnerSelectScreen(data: data, counterData: counterData),
  validator: (data) {
    bool isSelected = false;
    for (final Map<String, dynamic> teamData in data['teamsData'].values) {
      if (teamData['place'] == 1) {
        isSelected = true;
        break;
      }
    }
    if (data['generalDefeatType'] != GeneralDefeatTypeEnum.yes.id &&
        !isSelected) {
      throw StepWizardException('Выберите победителя');
    }
  },
);

final soloResultStep = ScenarioStep(
  title: 'Результаты',
  description: 'Отметьте результаты партии',
  contentBuilder: (data, counterData, rootSetState) =>
      SoloResultScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final coopResultStep = ScenarioStep(
  title: 'Результаты',
  description: 'Отметьте результаты партии',
  contentBuilder: (data, counterData, rootSetState) =>
      CoopResultScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final teamResultStep = ScenarioStep(
  title: 'Результаты',
  description: 'Отметьте результаты партии',
  contentBuilder: (data, counterData, rootSetState) =>
      TeamResultScreen(data: data, counterData: counterData),
  validator: (data) {
    bool isSelected = false;
    for (final Map<String, dynamic> teamData in data['teamsData'].values) {
      if (teamData['place'] == 1) {
        isSelected = true;
        break;
      }
    }
    if (data['generalDefeatType'] != GeneralDefeatTypeEnum.yes.id &&
        !isSelected) {
      throw StepWizardException('Выберите победителя');
    }
  },
);

final scoreInputStep = ScenarioStep(
  title: 'Результаты',
  description: 'Отметьте результаты партии',
  contentBuilder: (data, counterData, rootSetState) =>
      ScoreInputScreen(data: data, counterData: counterData),
  validator: (data) {
    if (data['teamPointType'] == TeamPointTypeEnum.general.id) {
      for (int i = 1; i <= data['numberTeams']; i++) {
        if (data['teamsData'][i.toString()]?['score'] == null) {
          throw StepWizardException('Отметьте результаты каждой команды');
        }
      }
    } else {
      for (final Map<String, dynamic> gamerData in data['gamers']) {
        if (gamerData['score'] == null) {
          throw StepWizardException('Отметьте результаты каждого игрока');
        }
      }
    }
  },
);

final resultStep = ScenarioStep(
  title: 'Результаты',
  description:
      'Итоги партии. Если в игре есть возможность альтернативной победы - определите места.',
  contentBuilder: (data, counterData, rootSetState) =>
      ResultScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final secretRoleManagementStep = ScenarioStep(
  title: 'Набор ролей',
  description: 'Выберети роли, которые будут участвовать в партии',
  contentBuilder: (data, counterData, rootSetState) =>
      SecretRolesManagementScreen(data: data, counterData: counterData),
  validator: (data) {
    int playersCount = data['gamers'].length;
    if (data['master'] != null) {
      playersCount--;
    }

    if (data['secretRoles'].length < playersCount) {
      throw StepWizardException(
        'Количество ролей не может быть меньше количества игроков.',
      );
    }

    if (data['secretRoles'].where((role) => role['isRequired'] == true).length >
        playersCount) {
      throw StepWizardException(
        'Количество обязательных ролей не может быть больше количества игроков.',
      );
    }

    AppDataManager.saveLastSessionSecretRoles(data['secretRoles']);

    if (data['secretRolesDistributionType'] ==
        SecretRolesDistributionTypeEnum.auto.id) {
      distributeSecretRoles(data);
    }
  },
);

final playerRolesViewStep = ScenarioStep(
  title: 'Ознакомление с ролью',
  description: 'Посмотри и запомни роль, затем передай следующему игроку',
  contentBuilder: (data, counterData, rootSetState) =>
      PlayerRolesViewScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final secretRolesViewStep = ScenarioStep(
  title: 'Ознакомление ведущим',
  description: 'Ведущий ознакамливается с ролями игроков',
  contentBuilder: (data, counterData, rootSetState) =>
      SecretRolesViewScreen(data: data, counterData: counterData),
  validator: (data) {},
);

final roleAssignmentStep = ScenarioStep(
  title: 'Распределение ролей',
  description: 'Укажите роли игроков',
  contentBuilder: (data, counterData, rootSetState) =>
      RoleAssignmentScreen(data: data, counterData: counterData),
  validator: (data) {
    final int masterId = data['master'] ?? 0;
    final List<dynamic> playesrWithoutRole = data['gamers']
        .where((player) => player['team'] == null && player['id'] != masterId)
        .toList();
    if (playesrWithoutRole.isNotEmpty) {
      throw StepWizardException('Нужно закрепить роли за всеми игроками');
    }

    data['teamsData'] = {};
    for (final Map<String, dynamic> playerData in data['gamers']) {
      if (playerData['team'] != null &&
          data['teamsData'][playerData['team'].toString()] == null) {
        setIniialTeamData(data['teamsData'], playerData['team']);
        data['teamsData'][playerData['team'].toString()]['name'] =
            playerData['role']['teamName'];
      }
    }
    data['numberTeams'] = data['teamsData'].length;
  },
);

final finalStep = ScenarioStep(
  title: 'Комментарий',
  description: 'Можете добавить кооментарий к партии',
  contentBuilder: (data, counterData, rootSetState) =>
      FinalScreen(data: data, counterData: counterData),
  validator: (data) {},
);
