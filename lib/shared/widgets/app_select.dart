import 'package:flutter/material.dart';
import 'package:group_button/group_button.dart';

import 'centered_modal.dart';

class AppSelect<T> extends FormField<T> {
  AppSelect({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.validator,
  }) : super(
          initialValue: value,
          validator: validator,
          builder: (state) => _AppSelectBody<T>(
            label: label,
            items: items,
            value: state.value,
            errorText: state.errorText,
            onChanged: (val) {
              state.didChange(val);
              onChanged(val);
            },
          ),
        );

  final String label;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
}

class _AppSelectBody<T> extends StatelessWidget {
  const _AppSelectBody({
    required this.label,
    required this.items,
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  final String label;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String? errorText;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedItem = items
        .where((item) => item.value == value)
        .cast<DropdownMenuItem<T>>()
        .firstOrNull;
    final selectedLabel =
        selectedItem == null ? null : _labelFromItem(selectedItem);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      child: InkWell(
        onTap: () async {
          final labels = [
            for (final item in items) _labelFromItem(item),
          ];
          final values = [for (final item in items) item.value];
          final selectedIndex = values.indexOf(value);
          final controller = GroupButtonController(
            selectedIndex: selectedIndex >= 0 ? selectedIndex : null,
          );
          final selected = await showCenteredModal<T>(
            context: context,
            title: label,
            child: SingleChildScrollView(
              child: GroupButton(
                buttons: labels,
                controller: controller,
                isRadio: true,
                onSelected: (_, index, __) =>
                    Navigator.of(context).pop(values[index]),
                options: GroupButtonOptions(
                  groupingType: GroupingType.wrap,
                  spacing: 10,
                  runSpacing: 10,
                  borderRadius: BorderRadius.circular(14),
                  selectedColor: scheme.primaryContainer,
                  unselectedColor: scheme.surfaceContainerHighest,
                  selectedTextStyle: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: scheme.onPrimaryContainer),
                  unselectedTextStyle: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                  buttonHeight: 44,
                ),
              ),
            ),
          );
          onChanged(selected);
        },
        child: Row(
          children: [
            Expanded(
              child: selectedLabel != null
                  ? Text(
                      selectedLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  : 
                  Text(
                    'Selecione',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
            ),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }
}

String _labelFromItem<T>(DropdownMenuItem<T> item) {
  final child = item.child;
  if (child is Text) {
    if (child.data != null) return child.data!;
    if (child.textSpan != null) return child.textSpan!.toPlainText();
  }
  final value = item.value;
  return value?.toString() ?? '';
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
