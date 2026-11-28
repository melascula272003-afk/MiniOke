import 'package:flutter/material.dart';

class GenreChip extends StatelessWidget {
  const GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: const Color(0xFF141722),
      selectedColor: const Color(0xFF9B7BFF).withValues(alpha: 0.24),
      side: BorderSide(
        color: selected
            ? const Color(0xFF9B7BFF).withValues(alpha: 0.55)
            : Colors.transparent,
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF969BAA),
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      visualDensity: VisualDensity.compact,
    );
  }
}
