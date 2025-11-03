import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../colors.dart';

class ProfileHeader extends StatelessWidget {
  final String? userName;
  final String? userCity;
  final String? userId;
  final String? avatarUrl;
  final VoidCallback? onFillDataPressed;
  final VoidCallback? onEditPressed;
  final bool showEditButton;

  const ProfileHeader({
    super.key,
    this.userName,
    this.userCity,
    this.userId,
    this.avatarUrl,
    this.onFillDataPressed,
    this.onEditPressed,
    this.showEditButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Row(
            children: [
              // Avatar
              ClipOval(
                child: avatarUrl != null && avatarUrl!.isNotEmpty
                    ? Image.network(
                        avatarUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultAvatar(isDark);
                        },
                      )
                    : Image.asset(
                        'assets/images/avatar.png',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultAvatar(isDark);
                        },
                      ),
              ),
              const SizedBox(width: 16),
              // User info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName ?? 'Ваше имя',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkText
                            : AppColors.lightText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userCity ?? 'Ваш город',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${userId ?? '511245'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Edit button - o'ng yuqori burchakda
        if (showEditButton)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: SvgPicture.asset(
                'assets/icons/edit.svg',
                width: 32,
                height: 32,
                colorFilter: ColorFilter.mode(
                  isDark ? AppColors.darkText : AppColors.lightText,
                  BlendMode.srcIn,
                ),
              ),
              onPressed: onEditPressed,
            ),
          ),
      ],
    );
  }

  static Widget buildFillDataButton(BuildContext context, {VoidCallback? onPressed}) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          // 80.32deg gradient
          begin: const Alignment(-0.9, -0.5),
          end: const Alignment(0.9, 0.5),
          colors: const [Color(0xFFF67824), Color(0xFFF6A523)],
          stops: const [-0.1034, 1.0747],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF68324).withOpacity(0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: const Center(
            child: Text(
              'Заполнить данные',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar(bool isDark) {
    return Container(
      width: 80,
      height: 80,
      color: isDark
          ? const Color(0xFF343F47)
          : const Color(0xFFF5F5F5),
      child: Icon(
        Icons.person,
        size: 40,
        color: isDark
            ? AppColors.darkGrey500
            : AppColors.lightTextSecondary,
      ),
    );
  }
}

