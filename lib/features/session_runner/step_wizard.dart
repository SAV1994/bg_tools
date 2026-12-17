import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bg_tools/core/app_data.dart';
import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/providers/data_providers.dart';
import 'package:bg_tools/core/providers/paginated_providers/export.dart';
import 'package:bg_tools/core/utils/export.dart';
import 'package:bg_tools/core/widgets/export.dart';
import 'package:bg_tools/features/session_runner/scenario_mapping.dart';
import 'package:bg_tools/features/session_runner/scenarios/structures.dart';

class StepWizardScreen extends ConsumerStatefulWidget {
  const StepWizardScreen({super.key});

  @override
  ConsumerState<StepWizardScreen> createState() => _StepWizardScreenState();
}

class _StepWizardScreenState extends ConsumerState<StepWizardScreen> {
  late Map<String, dynamic> sessionData;
  late List<dynamic> counterData;
  late Scenario scenario;
  int _currentStep = 0;
  late ScenarioStep _currentScenarioStep;
  late bool isLastStep;
  // Загрузка
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);

    final Map<String, dynamic> newSessionData =
        await AppDataManager.loadActiveSession() ??
        json.decode(json.encode(sessionInitialData)) as Map<String, dynamic>;
    final int totalSteps = newSessionData['totalSteps'] ?? 1;

    counterData = await AppDataManager.loadCounters();

    setState(() {
      sessionData = newSessionData;
      scenario = scenarioMapping[newSessionData['selector']];
      _currentStep = newSessionData['step'];
      _currentScenarioStep = scenario.steps[_currentStep];
      isLastStep = totalSteps - 1 > _currentStep;
      _isLoading = false;
    });
  }

  Future<void> _saveProgress() async {
    await AppDataManager.saveActiveSession(sessionData);
  }

  Future<void> _nextStep() async {
    try {
      // Валидация текущего шага
      await _saveProgress();
      _currentScenarioStep.validator(sessionData);
      sessionData['step']++;
      await _saveProgress();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '! ${e.toString()}',
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight(800),
              ),
            ),
            backgroundColor: redColor,
          ),
        );
      }
    }
    _loadProgress();
  }

  Future<void> _previousStep() async {
    if (_currentStep > 0) {
      sessionData['step']--;
      await _saveProgress();
      _loadProgress();
    }
  }

  Future<void> _openCounter() async {
    await context.pushNamed('counters');

    final List<dynamic> countData = await AppDataManager.loadCounters();

    setState(() {
      counterData = countData;
    });
  }

  Future<void> _openRolesManagement() async {
    await _saveProgress();

    await context.pushNamed('roles');

    final Map<String, dynamic>? newSessionData =
        await AppDataManager.loadActiveSession();

    setState(() {
      sessionData = newSessionData!;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return LoadingScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            HomeBtn(context: context, advAction: _saveProgress),
            Tooltip(
              message: 'Сессия',
              child: Icon(Icons.play_arrow, color: goldColor),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            await _saveProgress();
            ref.invalidate(sessionDataProvider);

            Navigator.pop(context);
          },
        ),
        actions: [
          if (sessionData['startedAt'] != null &&
              sessionData['finishedAt'] == null)
            IconButton(
              icon: sessionData['pausedAt'] != null
                  ? Icon(Icons.pause)
                  : Icon(Icons.play_arrow_rounded),
              onPressed: () async {
                if (sessionData['pausedAt'] != null) {
                  final Duration duration =
                      getDuration(
                            DateTime.now(),
                            DateTime.parse(sessionData['pausedAt']),
                            convertToStr: false,
                          )
                          as Duration;
                  setState(() {
                    increaseEnsureCounter(
                      sessionData,
                      'pauseDuration',
                      duration.inSeconds,
                    );
                    sessionData['pausedAt'] = null;
                  });
                } else {
                  setState(
                    () => sessionData['pausedAt'] = DateTime.now()
                        .toIso8601String(),
                  );
                }

                await _saveProgress();
              },
              tooltip: sessionData['pausedAt'] == null
                  ? 'Приостановить'
                  : 'Возобновить',
            ),

          IconButton(
            icon: Icon(countersIcon),
            onPressed: () => _openCounter(),
            tooltip: 'Каунтеры',
          ),

          if (sessionData['gamers'].isNotEmpty &&
              sessionData['roles'].isNotEmpty)
            IconButton(
              icon: Icon(rolesManagementIcon),
              onPressed: () => _openRolesManagement(),
              tooltip: 'Назначение роли/персонажа ',
            ),

          PopupMenuButton(
            icon: Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(randomIcon, size: 18),
                  title: const Text('Рандомайзер'),
                  dense: true,
                ),
                onTap: () async {
                  await _saveProgress();

                  context.pushNamed('randomizer');
                },
              ),

              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(notesIcon, size: 18),
                  title: const Text('Заметки'),
                  dense: true,
                ),
                onTap: () async {
                  await _saveProgress();

                  final notifier = ref.read(notesPaginatedProvider.notifier);
                  notifier.filterByGame(sessionData['gameId']);
                  context.pushNamed(
                    'notes-list',
                    pathParameters: {
                      'gameId': sessionData['gameId'].toString(),
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Прогресс
          LinearProgressIndicator(
            value: (_currentStep + 1) / scenario.steps.length,
          ),

          // Уведомление об остановке таймера
          if (sessionData['pausedAt'] != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pause, color: goldColor, size: 40),
                Text('Сессия на паузе', style: TextStyle(fontSize: 25)),
              ],
            ),

          // Заголовок
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: (_currentStep >= 1)
                    ? Icon(Icons.arrow_back_ios, color: goldColor)
                    : Icon(Icons.do_not_disturb, color: redColor),
                onPressed: () {
                  if (_currentStep >= 1) {
                    _previousStep();
                  }
                },
              ),
              Row(
                spacing: 5,
                children: [
                  Text(
                    _currentScenarioStep.title,
                    style: TextStyle(fontSize: 16, color: titleColor),
                  ),
                  Tooltip(
                    message: _currentScenarioStep.description,
                    child: const Icon(
                      Icons.info_outline,
                      size: 25,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: (isLastStep)
                    ? Icon(Icons.arrow_forward_ios, color: goldColor)
                    : Icon(Icons.do_not_disturb, color: redColor),
                onPressed: () {
                  if (isLastStep) {
                    _nextStep();
                  }
                },
              ),
            ],
          ),

          // Основной контент
          Expanded(
            child: _currentScenarioStep.contentBuilder(
              sessionData,
              counterData,
              setState,
            ),
          ),
        ],
      ),
    );
  }
}
