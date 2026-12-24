import 'package:flutter/material.dart';

import 'package:bg_tools/core/consts/export.dart';
import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/widgets/export.dart';

class AddTeamDetailsForm extends StatefulWidget {
  final TeamsEnum team;
  final Function(GamingSessionTeamData) onSave;

  const AddTeamDetailsForm({
    super.key,
    required this.team,
    required this.onSave,
  });

  @override
  State<AddTeamDetailsForm> createState() => _AddTeamDetailsFormState();
}

class _AddTeamDetailsFormState extends State<AddTeamDetailsForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _scoreController = TextEditingController();
  final TextEditingController _numWinRoundsController = TextEditingController();
  final TextEditingController _numBestDrawRoundsController =
      TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  List<int> _scoreByrounds = [];

  @override
  void dispose() {
    _nameController.dispose();
    _scoreController.dispose();
    _numWinRoundsController.dispose();
    _numBestDrawRoundsController.dispose();
    _placeController.dispose();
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
          Text(
            'Детали для команды\n"${widget.team.label}"',
            style: TextStyle(color: widget.team.color, fontSize: 20),
          ),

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
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Название',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.arrow_upward),
                      ),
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
                        GamingSessionTeamData(
                          team: widget.team,
                          name: _nameController.text,
                          score: _scoreController.text.isNotEmpty
                              ? int.tryParse(_scoreController.text)
                              : null,
                          scoreByrounds: _scoreByrounds,
                          numWinRounds:
                              int.tryParse(_numWinRoundsController.text) ?? 0,
                          numBestDrawRounds:
                              int.tryParse(_numBestDrawRoundsController.text) ??
                              0,
                          place: _placeController.text.isNotEmpty
                              ? int.tryParse(_placeController.text)
                              : null,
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
