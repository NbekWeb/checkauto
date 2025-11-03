import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../colors.dart';

class SettingsSection extends StatelessWidget {
  final int? vehicleCount;
  final bool notificationsEnabled;
  final VoidCallback? onGarageTap;
  final VoidCallback? onHistoryTap;
  final ValueChanged<bool>? onNotificationsChanged;

  const SettingsSection({
    super.key,
    this.vehicleCount,
    this.notificationsEnabled = true,
    this.onGarageTap,
    this.onHistoryTap,
    this.onNotificationsChanged,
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
            'Настройки',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? const Color(0xFF848484)
                  : AppColors.lightText,
            ),
          ),
        ),
        _buildSettingItem(
          context: context,
          iconPath: 'assets/icons/garaj.svg',
          title: 'Мой гараж',
          subtitle: vehicleCount != null ? '$vehicleCount TC' : null,
          isDark: isDark,
          onTap: onGarageTap,
          showDivider: true,
        ),
        _buildSettingItem(
          context: context,
          iconPath: 'assets/icons/history.svg',
          title: 'История заявок',
          isDark: isDark,
          onTap: onHistoryTap,
          showDivider: true,
        ),
        _buildSettingItemWithToggle(
          context: context,
          iconPath: 'assets/icons/ring.svg',
          title: 'Уведомления',
          value: notificationsEnabled,
          isDark: isDark,
          onChanged: onNotificationsChanged,
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required String iconPath,
    required String title,
    String? subtitle,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark
                                ? AppColors.darkText
                                : AppColors.lightText,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ],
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
            indent: 56, // Icon width + spacing
            endIndent: 25, // Chevron icon width + padding
          ),
      ],
    );
  }

  Widget _buildSettingItemWithToggle({
    required BuildContext context,
    required String iconPath,
    required String title,
    required bool value,
    required bool isDark,
    ValueChanged<bool>? onChanged,
  }) {
    return Container(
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
          _buildGradientSwitch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildGradientSwitch({
    required bool value,
    ValueChanged<bool>? onChanged,
  }) {
    return GestureDetector(
      onTap: onChanged != null ? () => onChanged(!value) : null,
      child: Container(
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          gradient: value
              ? LinearGradient(
                  // 80.32deg = approximately from top-left to bottom-right
                  begin: const Alignment(-0.9, -0.5),
                  end: const Alignment(0.9, 0.5),
                  colors: const [Color(0xFFF67824), Color(0xFFF6A523)],
                  stops: const [-0.1034, 1.0747],
                )
              : null,
          color: value ? null : const Color(0xFF343F47),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 24 : 4,
              top: 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

