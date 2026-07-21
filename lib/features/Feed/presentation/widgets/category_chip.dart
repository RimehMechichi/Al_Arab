import 'package:flutter/material.dart';
import '../../../../../core/core.dart';

class CategoryChip extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : colors.surface,
          border: Border.all(
            color: isSelected ? AppColors.accent : colors.outlineVariant,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected ? AppColors.softShadow : [],
        ),
        child: Text(
          category,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
