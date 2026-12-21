import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bg_tools/core/app_data.dart';
import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/widgets/loading_screen.dart';

class RoleManagementScreen extends ConsumerStatefulWidget {
  const RoleManagementScreen({super.key});

  @override
  ConsumerState<RoleManagementScreen> createState() =>
      _RoleManagementScreenState();
}

class _RoleManagementScreenState extends ConsumerState<RoleManagementScreen> {
  late final Map<String, dynamic>? _sessionData;
  final Map<String, int?> _rolesPool = {};
  // Загрузка
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _sessionData = await AppDataManager.loadActiveSession();
    for (Map<String, dynamic> role in _sessionData!['roles']) {
      _rolesPool[role['name']] =
          role['count'] - _getRemainingCount(role['name']);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveData() async {
    await AppDataManager.saveActiveSession(_sessionData!);
  }

  int _getAssignmentsCount(String roleName) {
    return _sessionData!['gamers'].where((player) {
      if (player['role']['roleName'] == null) {
        return false;
      }
      final String rolesStr = player['role']['roleName'];
      final List<String> roles = roleName.isNotEmpty
          ? rolesStr.split(', ')
          : [];
      return roles.contains(roleName);
    }).length;
  }

  // Получить оставшееся количество для роли
  int _getRemainingCount(String roleName) {
    final Map<String, dynamic> role = _sessionData!['roles'].firstWhere(
      (role) => role['name'] == roleName,
    );

    return role['count'] - _getAssignmentsCount(roleName);
  }

  List<dynamic> _getAvailableRoles(List<String> currentRoles) {
    return _sessionData!['roles'].where((role) {
      if (currentRoles.contains(role['name'])) return true;

      final remaining = _getRemainingCount(role['name']);
      return remaining > 0;
    }).toList();
  }

  void _assignRole(Map<String, dynamic> playerData, List<String> roleNames) {
    setState(() {
      playerData['role'] = {'roleName': roleNames.join(', ')};
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? LoadingScreen()
        : Scaffold(
            appBar: AppBar(
              title: Icon(rolesManagementIcon, color: blueColor),
              backgroundColor: secondColor,
              foregroundColor: textColor,
              actions: [
                // Счётчик назначенных
                Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${_sessionData!['gamers'].where((player) => player['role']?['roleName'] != null).length}/${_sessionData['gamers'].length}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // Статистика по ролям
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: firstColor,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sessionData['roles'].map<Widget>((role) {
                      final remaining = _getRemainingCount(role['name']);
                      final isComplete = remaining == 0;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isComplete ? goldColor : secondColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          spacing: 4,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              role['name'],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isComplete
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isComplete ? firstColor : textColor,
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: isComplete ? firstColor : textColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$remaining/${role['count']}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isComplete
                                      ? textColor
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Список игроков
                Expanded(
                  child: Scrollbar(
                    thumbVisibility: true,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _sessionData['gamers'].length,
                      itemBuilder: (context, index) {
                        final player = _sessionData['gamers'][index];
                        final String roleName =
                            player['role']?['roleName'] ?? '';
                        final List<String> currentRoles = roleName.isNotEmpty
                            ? roleName.split(', ')
                            : [];
                        final availableRoles = _getAvailableRoles(currentRoles);

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          elevation: currentRoles.isNotEmpty ? 2 : 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Аватар игрока
                                CircleAvatar(
                                  backgroundColor: currentRoles.isNotEmpty
                                      ? goldColor
                                      : textColor,
                                  radius: 24,
                                  child: Text(
                                    player['username'][0].toUpperCase(),
                                    style: const TextStyle(
                                      color: firstColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Имя игрока
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        player['username'],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (currentRoles.isNotEmpty)
                                        Text(
                                          currentRoles.join(', '),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: goldColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        )
                                      else
                                        Text(
                                          'Роль не назначена',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: textColor,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                // Селект роли
                                IntrinsicWidth(
                                  child: InkWell(
                                    onTap: availableRoles.isEmpty
                                        ? null
                                        : () async {
                                            await showMenu<Set<String>>(
                                              context: context,
                                              position: RelativeRect.fromLTRB(
                                                0,
                                                0,
                                                0,
                                                0,
                                              ),
                                              items: [
                                                PopupMenuItem<Set<String>>(
                                                  enabled: false,
                                                  child: StatefulBuilder(
                                                    builder: (context, setMenuState) {
                                                      return Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: availableRoles.map((
                                                          role,
                                                        ) {
                                                          final name =
                                                              role['name']
                                                                  as String;
                                                          final remaining =
                                                              _getRemainingCount(
                                                                name,
                                                              );
                                                          final checked =
                                                              currentRoles
                                                                  .contains(
                                                                    name,
                                                                  );
                                                          return CheckboxListTile(
                                                            value: checked,
                                                            title: Text(
                                                              '$name ($remaining)',
                                                            ),
                                                            onChanged: (v) {
                                                              setMenuState(() {
                                                                if (v == true) {
                                                                  currentRoles
                                                                      .add(
                                                                        name,
                                                                      );
                                                                } else {
                                                                  currentRoles
                                                                      .remove(
                                                                        name,
                                                                      );
                                                                }
                                                              });
                                                            },
                                                          );
                                                        }).toList(),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                            _assignRole(player, currentRoles);
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: availableRoles.isEmpty
                                            ? firstColor
                                            : null,
                                        border: Border.all(
                                          color: availableRoles.isEmpty
                                              ? Colors.grey.shade200
                                              : Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsetsGeometry.only(
                                                right: 5,
                                              ),
                                              child: Text(
                                                currentRoles.length.toString(),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: currentRoles.isEmpty
                                                      ? Colors.grey
                                                      : textColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.assignment_ind,
                                            color: textColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: firstColor,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Кнопка
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _saveData();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: goldColor,
                            foregroundColor: firstColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Сохранить',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
  }
}
