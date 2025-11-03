import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../colors.dart';

class AccountActions extends StatelessWidget {
  final VoidCallback? onLogoutTap;
  final VoidCallback? onDeleteAccountTap;

  const AccountActions({
    super.key,
    this.onLogoutTap,
    this.onDeleteAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        _buildActionItem(
          context: context,
          iconPath: 'assets/icons/logout.svg',
          title: 'Выйти из аккаунта',
          isDark: isDark,
          isDestructive: false,
          onTap: onLogoutTap,
          showDivider: true,
        ),
        _buildActionItem(
          context: context,
          iconPath: 'assets/icons/delete.svg',
          title: 'Удалить аккаунт',
          isDark: isDark,
          isDestructive: true,
          onTap: onDeleteAccountTap,
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildActionItem({
    required BuildContext context,
    required String iconPath,
    required String title,
    required bool isDark,
    required bool isDestructive,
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
                      isDestructive
                          ? Colors.red
                          : (isDark
                              ? AppColors.darkGrey500
                              : AppColors.lightTextSecondary),
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        color: isDestructive
                            ? Colors.red
                            : (isDark
                                ? AppColors.darkText
                                : AppColors.lightText),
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

