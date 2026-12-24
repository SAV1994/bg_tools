import 'package:flutter/material.dart';

import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/database/app_database.dart';
import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/widgets/export.dart';
import 'package:bg_tools/screens/gaming_session/form_widgets/team_select_widget.dart';

class GamingSessionGamerCard extends StatefulWidget {
  final GamingSessionGamerData gamerData;
  final Map<int, GamingSessionTeamData> selectedTeams;
  final Function(GamingSessionGamerData) onChanged;
  final VoidCallback onRemove;

  const GamingSessionGamerCard({
    super.key,
    required this.gamerData,
    required this.selectedTeams,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<GamingSessionGamerCard> createState() => _GamingSessionGamerCardState();
}

class _GamingSessionGamerCardState extends State<GamingSessionGamerCard> {
  late TextEditingController _scoreController;
  late TextEditingController _numWinRoundsController;
  late TextEditingController _numBestDrawRoundsController;
  late TextEditingController _placeController;
  late TextEditingController _turnOrderController;
  late TextEditingController _groupNameController;
  late TextEditingController _roleNameController;
  late TeamsEnum? _selectedTeam;
  late List<int> _scoreByrounds;

  @override
  void initState() {
    super.initState();
    _scoreController = TextEditingController(
      text: widget.gamerData.score?.toString(),
    );
    _numWinRoundsController = TextEditingController(
      text: widget.gamerData.data!['numWinRounds']?.toString() ?? '0',
    );
    _numBestDrawRoundsController = TextEditingController(
      text: widget.gamerData.data!['numBestDrawRounds']?.toString() ?? '0',
    );
    _placeController = TextEditingController(
      text: widget.gamerData.place?.toString(),
    );
    _turnOrderController = TextEditingController(
      text: widget.gamerData.turnOrder?.toString(),
    );
    _groupNameController = TextEditingController(
      text: widget.gamerData.data!['role']?['groupName'],
    );
    _roleNameController = TextEditingController(
      text: widget.gamerData.data!['role']?['roleName'],
    );
    _selectedTeam = (widget.gamerData.team != null)
        ? TeamsEnum.fromId(widget.gamerData.team!)
        : null;
    final List<int> scoreByrounds = List<int>.from(
      widget.gamerData.data!['scoreByrounds'] ?? const <int>[],
    );
    _scoreByrounds = scoreByrounds;

    _scoreController.addListener(_notifyParent);
    _numWinRoundsController.addListener(_notifyParent);
    _numBestDrawRoundsController.addListener(_notifyParent);
    _placeController.addListener(_notifyParent);
    _turnOrderController.addListener(_notifyParent);
    _groupNameController.addListener(_notifyParent);
    _roleNameController.addListener(_notifyParent);
  }

  void _handleTeamChange(TeamsEnum? team) {
    setState(() => _selectedTeam = team);
    _notifyParent();
  }

  void _notifyParent() {
    Map<String, dynamic>? data = {
      'scoreByrounds': _scoreByrounds,
      'numWinRounds': _numWinRoundsController.text.isNotEmpty
          ? int.tryParse(_numWinRoundsController.text)
          : 0,
      'numBestDrawRounds': _numBestDrawRoundsController.text.isNotEmpty
          ? int.tryParse(_numBestDrawRoundsController.text)
          : 0,
      'role': {
        'teamName': widget.gamerData.data!['role']?['teamName'],
        'groupName': _groupNameController.text.isEmpty
            ? null
            : _groupNameController.text,
        'roleName': _roleNameController.text.isEmpty
            ? null
            : _roleNameController.text,
      },
    };

    widget.onChanged(
      GamingSessionGamerData(
        gamer: widget.gamerData.gamer,
        score: _scoreController.text.isNotEmpty
            ? int.tryParse(_scoreController.text)
            : null,
        place: _placeController.text.isNotEmpty
            ? int.tryParse(_placeController.text)
            : null,
        turnOrder: _turnOrderController.text.isNotEmpty
            ? int.tryParse(_turnOrderController.text)
            : null,
        team: _selectedTeam?.id,
        data: data,
      ),
    );
  }

  @override
  void dispose() {
    _scoreController.removeListener(_notifyParent);
    _scoreController.dispose();
    _numWinRoundsController.dispose();
    _numBestDrawRoundsController.dispose();
    _placeController.removeListener(_notifyParent);
    _placeController.dispose();
    _turnOrderController.removeListener(_notifyParent);
    _turnOrderController.dispose();
    _groupNameController.dispose();
    _roleNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Gamer gamer = widget.gamerData.gamer;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            // Заголовок с ником игрока и кнопкой удаления
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Row(
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        backgroundColor: gamer.isOwner
                            ? Colors.blue.shade100
                            : Colors.grey.shade200,
                        child: Text(
                          gamer.username[0].toUpperCase(),
                          style: TextStyle(
                            color: gamer.isOwner ? Colors.blue : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gamer.username,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: widget.onRemove,
                  tooltip: 'Удалить',
                ),
              ],
            ),
            TeamSelector(
              selectedTeam: _selectedTeam,
              availableTeamIds: widget.selectedTeams.keys.toList(),
              onChanged: _handleTeamChange,
            ),
            TextFormField(
              controller: _scoreController,
              decoration: const InputDecoration(
                labelText: 'Количество набранных очков',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.exposure),
              ),
              keyboardType: TextInputType.number,
            ),
            IntArrayFormField(
              initialValue: _scoreByrounds,
              label: 'Очки по раундам',
              hint: 'Целое число',
              maxItems: 10,
              onChanged: (values) {
                setState(() => _scoreByrounds = values);
                _notifyParent();
              },
            ),
            TextFormField(
              controller: _numWinRoundsController,
              decoration: const InputDecoration(
                labelText: 'Побед в раундах',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.turned_in),
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _numBestDrawRoundsController,
              decoration: const InputDecoration(
                labelText: 'Количество ничьих в раундах',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.turned_in_not),
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _placeController,
              decoration: const InputDecoration(
                labelText: 'Занятое место',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.format_list_numbered),
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _turnOrderController,
              decoration: const InputDecoration(
                labelText: 'Порядок хода',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.arrow_upward),
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _groupNameController,
              decoration: const InputDecoration(
                labelText: 'Группа роли',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
            ),
            TextFormField(
              controller: _roleNameController,
              decoration: const InputDecoration(
                labelText: 'Роль',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
