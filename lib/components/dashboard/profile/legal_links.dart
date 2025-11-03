import 'package:flutter/material.dart';
import '../../../colors.dart';

class LegalLinks extends StatelessWidget {
  final VoidCallback? onPrivacyPolicyTap;
  final VoidCallback? onTermsOfUseTap;

  const LegalLinks({super.key, this.onPrivacyPolicyTap, this.onTermsOfUseTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          _buildLink(
            context: context,
            text: 'Политика конфиденциальности Условия использования',
            isDark: isDark,
            onTap: onPrivacyPolicyTap,
          ),
        ],
      ),
    );
  }

  Widget _buildLink({
    required BuildContext context,
    required String text,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
