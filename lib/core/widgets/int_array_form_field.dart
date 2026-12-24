import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IntArrayFormField extends StatefulWidget {
  final List<int> initialValue;
  final ValueChanged<List<int>> onChanged;
  final String? label;
  final String? hint;
  final int? maxItems;

  const IntArrayFormField({
    super.key,
    this.initialValue = const [],
    required this.onChanged,
    this.label,
    this.hint,
    this.maxItems,
  });

  @override
  State<IntArrayFormField> createState() => _IntArrayFormFieldState();
}

class _IntArrayFormFieldState extends State<IntArrayFormField> {
  late List<int> _values;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _values = List<int>.from(widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addFromInput() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final value = int.tryParse(text);
    if (value == null) return;

    if (widget.maxItems != null && _values.length >= widget.maxItems!) return;

    setState(() {
      _values.add(value);
      _controller.clear();
    });
    widget.onChanged(List<int>.from(_values));
    _focusNode.requestFocus();
  }

  void _removeAt(int index) {
    setState(() => _values.removeAt(index));
    widget.onChanged(List<int>.from(_values));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(widget.label!, style: TextStyle(fontSize: 15)),
          ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ..._values.asMap().entries.map((e) {
              return InputChip(
                label: Text(e.value.toString()),
                onDeleted: () => _removeAt(e.key),
                deleteIcon: const Icon(Icons.close, size: 16),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            }),
            SizedBox(
              width: 90, // компактное поле ввода
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: false,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                ],
                decoration: InputDecoration(
                  hintText: widget.hint ?? 'Число',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _addFromInput(),
                onChanged: (v) {
                  // Если пользователь ввёл число и нажал пробел/запятую — можно добавить
                  if (v.endsWith(' ') || v.endsWith(',')) {
                    _controller.text = v.substring(0, v.length - 1);
                    _addFromInput();
                  }
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: _addFromInput,
              tooltip: 'Добавить',
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ],
    );
  }
}
