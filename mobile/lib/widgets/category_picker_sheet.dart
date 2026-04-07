import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Category {
  final String id;
  final String name;
  final String emoji;
  final Color color;

  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });

  static const List<Category> defaults = [
    Category(id: 'general', name: 'Umumiy',   emoji: '📋', color: Color(0xFF8E8E93)),
    Category(id: 'health',  name: "Sog'liq",  emoji: '💊', color: Color(0xFF34C759)),
    Category(id: 'work',    name: 'Ish',       emoji: '💼', color: Color(0xFF007AFF)),
    Category(id: 'home',    name: 'Uy',        emoji: '🏠', color: Color(0xFFFF9500)),
    Category(id: 'study',   name: "O'qish",   emoji: '📚', color: Color(0xFFAF52DE)),
  ];

  static Category fromId(String id) {
    return defaults.firstWhere(
      (c) => c.id == id,
      orElse: () => defaults.first,
    );
  }
}

class CategoryPickerSheet extends StatelessWidget {
  final String selectedCategoryId;
  final void Function(Category) onSelected;

  const CategoryPickerSheet({
    super.key,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  static Future<Category?> show(
    BuildContext context, {
    required String selectedCategoryId,
  }) {
    return showModalBottomSheet<Category>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => CategoryPickerSheet(
        selectedCategoryId: selectedCategoryId,
        onSelected: (cat) => Navigator.pop(context, cat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20, 16, 20, MediaQuery.of(context).padding.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xE60A0A0F)
                : const Color(0xE6FFFFFF),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Kategoriya tanlang',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: Category.defaults.length,
                itemBuilder: (context, i) {
                  final cat = Category.defaults[i];
                  final isSelected = cat.id == selectedCategoryId;

                  return GestureDetector(
                    onTap: () => onSelected(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? cat.color.withOpacity(0.2)
                            : (isDark
                                ? Colors.white.withOpacity(0.07)
                                : Colors.white.withOpacity(0.6)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? cat.color : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(cat.emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(height: 6),
                          Text(
                            cat.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected ? cat.color : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
