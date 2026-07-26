import 'package:flutter/material.dart';

/// 可复用的标签选择器组件 (Wrap 布局)
class ChipSelector<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final Set<T> selected;
  final String Function(T) labelBuilder;
  final IconData? Function(T)? iconBuilder;
  final Color? Function(T)? colorBuilder;
  final bool multiSelect;
  final ValueChanged<Set<T>> onChanged;

  const ChipSelector({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    this.iconBuilder,
    this.colorBuilder,
    this.multiSelect = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return FilterChip(
              label: Text(labelBuilder(option)),
              selected: isSelected,
              avatar: iconBuilder != null && iconBuilder!(option) != null
                  ? Icon(
                      iconBuilder!(option),
                      size: 16,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : colorBuilder?.call(option),
                    )
                  : null,
              onSelected: (value) {
                final newSelection = Set<T>.from(selected);
                if (multiSelect) {
                  if (value) {
                    newSelection.add(option);
                  } else {
                    newSelection.remove(option);
                  }
                } else {
                  newSelection.clear();
                  if (value) newSelection.add(option);
                }
                onChanged(newSelection);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
