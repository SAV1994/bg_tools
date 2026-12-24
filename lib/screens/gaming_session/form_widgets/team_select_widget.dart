import 'package:bg_tools/core/widgets/dropdown_field.dart';
import 'package:flutter/material.dart';

import 'package:bg_tools/core/consts/export.dart';

class TeamSelector extends StatelessWidget {
  final TeamsEnum? selectedTeam;
  final List<int>? availableTeamIds;
  final bool required;
  final ValueChanged<TeamsEnum?> onChanged;

  const TeamSelector({
    super.key,
    required this.selectedTeam,
    this.availableTeamIds,
    this.required = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<TeamsEnum> availableTeams = TeamsEnum.values
        .where(
          (team) =>
              availableTeamIds == null || availableTeamIds!.contains(team.id),
        )
        .toList();

    return DropdownField<TeamsEnum>(
      selectedItem: selectedTeam,
      label: 'Команда',
      hint: 'Выберите команду',
      items: availableTeams.map((team) {
        return DropdownMenuItem(
          value: team,
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: team.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(team.label),
            ],
          ),
        );
      }).toList(),
      required: required,
      onChanged: onChanged,
    );
  }
}
