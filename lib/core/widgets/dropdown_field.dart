import 'package:bg_tools/core/consts/theme_consts.dart';
import 'package:flutter/material.dart';

class DropdownField<I> extends StatelessWidget {
  final I? selectedItem;
  final String label;
  final String hint;
  final List<DropdownMenuItem<I>> items;
  final bool required;
  final ValueChanged<I?> onChanged;

  const DropdownField({
    super.key,
    this.selectedItem,
    required this.label,
    required this.hint,
    required this.items,
    this.required = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<I>(
      style: TextStyle(color: textColor),
      dropdownColor: firstColor,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      initialValue: selectedItem,
      hint: Text(hint),
      items: [
        if (!required)
          // Пустое значение (null)
          const DropdownMenuItem(
            value: null,
            child: Row(
              children: [
                Icon(Icons.clear, size: 18, color: Colors.grey),
                SizedBox(width: 8),
                Text('Не выбрано'),
              ],
            ),
          ),
        // Остальные значения
        ...items,
      ],
      onChanged: onChanged,
    );
  }
}
