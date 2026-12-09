import 'package:flutter/material.dart';

class ClinicCategoryFilter extends StatelessWidget {
  const ClinicCategoryFilter({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final selected = selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: selected,
              onSelected: (_) => onSelected(category),
              showCheckmark: false,
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF5D716C),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: Colors.white,
              selectedColor: primaryColor,
              side: BorderSide(
                color: selected ? primaryColor : const Color(0xFFE3EBE8),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            ),
          );
        }).toList(),
      ),
    );
  }
}
