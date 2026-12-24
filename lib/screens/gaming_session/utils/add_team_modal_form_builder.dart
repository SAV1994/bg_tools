import 'package:flutter/material.dart';

import 'package:bg_tools/core/consts/export.dart';

void buildAddTeamModal(
  BuildContext context,
  List<TeamsEnum> notSelecteTeams,
  Function onSelect,
) {
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Выберите команду'),
            content: SizedBox(
              width: 350,
              height: 250,
              child: Column(
                children: [
                  Expanded(
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: ListView.builder(
                        itemCount: notSelecteTeams.length,
                        itemBuilder: (context, index) {
                          final team = notSelecteTeams[index];

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: team.color,
                              child: Text(team.label[0].toUpperCase()),
                            ),
                            title: Text(team.label),
                            onTap: () {
                              Navigator.pop(context);
                              onSelect(team);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
            ],
          );
        },
      );
    },
  );
}
