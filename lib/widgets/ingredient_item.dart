import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

class IngredientItemWidget extends StatefulWidget {
  final Ingredient ingredient;

  const IngredientItemWidget({
    super.key,
    required this.ingredient,
  });

  @override
  State<IngredientItemWidget> createState() => _IngredientItemWidgetState();
}

class _IngredientItemWidgetState extends State<IngredientItemWidget> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        setState(() {
          _isChecked = !_isChecked;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: _isChecked ? AppTheme.primaryLight.withValues(alpha: 0.5) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isChecked ? AppTheme.primary.withValues(alpha: 0.4) : AppTheme.border,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            // Checkbox icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isChecked ? AppTheme.primary : Colors.transparent,
                border: Border.all(
                  color: _isChecked ? AppTheme.primary : AppTheme.textMuted,
                  width: 1.5,
                ),
              ),
              child: _isChecked
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            // Ingredient thumbnail from TheMealDB
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: widget.ingredient.imageUrl,
                width: 38,
                height: 38,
                fit: BoxFit.contain,
                placeholder: (_, _) => Container(
                  width: 38,
                  height: 38,
                  color: Colors.grey.shade100,
                ),
                errorWidget: (_, _, _) => Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Ingredient Name
            Expanded(
              child: Text(
                widget.ingredient.name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _isChecked ? AppTheme.textMuted : AppTheme.textPrimary,
                  decoration: _isChecked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            // Measure Badge
            if (widget.ingredient.measure.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _isChecked
                      ? Colors.grey.shade200
                      : AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.ingredient.measure,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _isChecked ? AppTheme.textMuted : AppTheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
