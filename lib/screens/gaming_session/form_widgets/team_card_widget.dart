import 'package:flutter/material.dart';

import 'package:bg_tools/core/dataclasses/gaming_session_dataclasses.dart';
import 'package:bg_tools/core/widgets/export.dart';

class GamingSessionTeamCard extends StatefulWidget {
  final GamingSessionTeamData teamData;
  final Function(GamingSessionTeamData) onChanged;
  final VoidCallback onRemove;

  const GamingSessionTeamCard({
    super.key,
    required this.teamData,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<GamingSessionTeamCard> createState() => _GamingSessionTeamCardState();
}

class _GamingSessionTeamCardState extends State<GamingSessionTeamCard> {
  late TextEditingController _nameController;
  late TextEditingController _scoreController;
  late TextEditingController _numWinRoundsController;
  late TextEditingController _numBestDrawRoundsController;
  late TextEditingController _placeController;
  late List<int> _scoreByrounds;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.teamData.name);
    _scoreController = TextEditingController(
      text: widget.teamData.score?.toString(),
    );
    _numWinRoundsController = TextEditingController(
      text: widget.teamData.numWinRounds.toString(),
    );
    _numBestDrawRoundsController = TextEditingController(
      text: widget.teamData.numBestDrawRounds.toString(),
    );
    _placeController = TextEditingController(
      text: widget.teamData.place?.toString(),
    );
    _scoreByrounds = widget.teamData.scoreByrounds;

    _nameController.addListener(_notifyParent);
    _scoreController.addListener(_notifyParent);
    _numWinRoundsController.addListener(_notifyParent);
    _numBestDrawRoundsController.addListener(_notifyParent);
    _placeController.addListener(_notifyParent);
  }

  void _notifyParent() {
    widget.onChanged(
      GamingSessionTeamData(
        team: widget.teamData.team,
        name: _nameController.text.isNotEmpty ? _nameController.text : null,
        score: _scoreController.text.isNotEmpty
            ? int.tryParse(_placeController.text)
            : null,
        scoreByrounds: _scoreByrounds,
        numWinRounds: int.tryParse(_numWinRoundsController.text) ?? 0,
        numBestDrawRounds: int.tryParse(_numBestDrawRoundsController.text) ?? 0,
        place: _placeController.text.isNotEmpty
            ? int.tryParse(_placeController.text)
            : null,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.removeListener(_notifyParent);
    _nameController.dispose();

    _scoreController.removeListener(_notifyParent);
    _scoreController.dispose();

    _numWinRoundsController.removeListener(_notifyParent);
    _numWinRoundsController.dispose();

    _numBestDrawRoundsController.removeListener(_notifyParent);
    _numBestDrawRoundsController.dispose();

    _placeController.removeListener(_notifyParent);
    _placeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Row(
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        backgroundColor: widget.teamData.team.color,
                        child: Text(
                          widget.teamData.team.label[0],
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.teamData.team.label,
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
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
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
          ],
        ),
      ),
    );
  }
}
