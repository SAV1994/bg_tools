import 'package:flutter/material.dart';

import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/database/app_database.dart';
import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/widgets/export.dart';
import 'package:bg_tools/screens/gaming_session/form_widgets/team_select_widget.dart';

class AddGamerDetailsForm extends StatefulWidget {
  final Gamer gamer;
  final Map<int, GamingSessionTeamData> selectedTeams;
  final Function(GamingSessionGamerData) onSave;

  const AddGamerDetailsForm({
    super.key,
    required this.gamer,
    required this.selectedTeams,
    required this.onSave,
  });

  @override
  State<AddGamerDetailsForm> createState() => _AddGamerDetailsFormState();
}

class _AddGamerDetailsFormState extends State<AddGamerDetailsForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _scoreController = TextEditingController();
  final TextEditingController _numWinRoundsController = TextEditingController();
  final TextEditingController _numBestDrawRoundsController =
      TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _turnOrderController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _roleNameController = TextEditingController();
  TeamsEnum? _selectedTeam;
  List<int> _scoreByrounds = [];

  @override
  void dispose() {
    _scoreController.dispose();
    _numWinRoundsController.dispose();
    _numBestDrawRoundsController.dispose();
    _placeController.dispose();
    _turnOrderController.dispose();
    _groupNameController.dispose();
    _roleNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text('Детали для ${widget.gamer.username}'),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    TeamSelector(
                      selectedTeam: _selectedTeam,
                      availableTeamIds: widget.selectedTeams.keys.toList(),
                      onChanged: (team) => setState(() => _selectedTeam = team),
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
                      onChanged: (values) => _scoreByrounds = values,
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
            ),
          ),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Отмена'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      widget.onSave(
                        GamingSessionGamerData(
                          gamer: widget.gamer,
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
                          data: {
                            'scoreByrounds': _scoreByrounds,
                            'numWinRounds':
                                _numWinRoundsController.text.isNotEmpty
                                ? int.tryParse(_numWinRoundsController.text)
                                : 0,
                            'numBestDrawRounds':
                                _numBestDrawRoundsController.text.isNotEmpty
                                ? int.tryParse(
                                    _numBestDrawRoundsController.text,
                                  )
                                : 0,
                            'role': {
                              'teamName': _selectedTeam == null
                                  ? null
                                  : widget
                                        .selectedTeams[_selectedTeam!.id]!
                                        .name,
                              'groupName': _groupNameController.text.isEmpty
                                  ? null
                                  : _groupNameController.text,
                              'roleName': _roleNameController.text.isEmpty
                                  ? null
                                  : _roleNameController.text,
                            },
                          },
                        ),
                      );
                    }
                  },
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Добавить'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
