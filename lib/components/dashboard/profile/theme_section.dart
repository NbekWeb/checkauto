import 'package:flutter/material.dart';
import '../../../colors.dart';

class ThemeSection extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool>? onThemeChanged;

  const ThemeSection({super.key, this.isDarkMode = true, this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: 8,
          ),
          child: Text(
            'Тема',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF848484) : AppColors.lightText,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF343F47)
                    : const Color(0xFFE0E0E0),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildThemeButton(
                    text: 'Светлая',
                    isSelected: !isDarkMode,
                    isLeft: true,
                    isDark: isDark,
                    onTap: () => onThemeChanged?.call(false),
                  ),
                ),
                Expanded(
                  child: _buildThemeButton(
                    text: 'Темная',
                    isSelected: isDarkMode,
                    isLeft: false,
                    isDark: isDark,
                    onTap: () => onThemeChanged?.call(true),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget _buildThemeButton({
    required String text,
    required bool isSelected,
    required bool isLeft,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  // 80.32deg gradient
                  begin: const Alignment(-0.9, -0.5),
                  end: const Alignment(0.9, 0.5),
                  colors: const [Color(0xFFF67824), Color(0xFFF6A523)],
                  stops: const [-0.1034, 1.0747],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.horizontal(
            left: isLeft ? const Radius.circular(8) : Radius.zero,
            right: !isLeft ? const Radius.circular(8) : Radius.zero,
          ),
        ),
        child: isSelected
            ? Stack(
                children: [
                  // Inner shadow effect
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.horizontal(
                        left: isLeft ? const Radius.circular(8) : Radius.zero,
                        right: !isLeft ? const Radius.circular(8) : Radius.zero,
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.center,
                        colors: [
                          Color(0x401A0900), // #331A09 with 25% opacity
                          Color(0x201A0900),
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.3, 0.6],
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
      ),
    );
  }
}
