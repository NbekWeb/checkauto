import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../colors.dart';

class HelpSection extends StatelessWidget {
  final VoidCallback? onFaqTap;
  final VoidCallback? onSupportTap;

  const HelpSection({
    super.key,
    this.onFaqTap,
    this.onSupportTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 20, bottom: 0),
          child: Text(
            'Помощь',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? const Color(0xFF848484)
                  : AppColors.lightText,
            ),
          ),
        ),
        _buildHelpItem(
          context: context,
          iconPath: 'assets/icons/faq.svg',
          title: 'FAQ',
          isDark: isDark,
          onTap: onFaqTap,
          showDivider: true,
        ),
        _buildHelpItem(
          context: context,
          iconPath: 'assets/icons/support.svg',
          title: 'Поддержка',
          isDark: isDark,
          onTap: onSupportTap,
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildHelpItem({
    required BuildContext context,
    required String iconPath,
    required String title,
    required bool isDark,
    VoidCallback? onTap,
    bool showDivider = false,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  SvgPicture.asset(
                    iconPath,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      isDark
                          ? AppColors.darkGrey500
                          : AppColors.lightTextSecondary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark
                            ? AppColors.darkText
                            : AppColors.lightText,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: isDark
                        ? AppColors.darkGrey500
                        : AppColors.lightTextSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: isDark
                ? const Color(0xFF2A3441)
                : const Color(0xFFE0E0E0),
            indent: 56,
            endIndent: 25, // Chevron icon width + padding
          ),
      ],
    );
  }
}

