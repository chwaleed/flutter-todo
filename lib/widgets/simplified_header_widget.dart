import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Simplified header widget displaying only app title and settings button.
/// 
/// Implements Requirements 5.1, 5.2, 5.3, 5.5:
/// - Does not display greeting text or user name
/// - Does not display avatar
/// - Reduced height (~60px)
/// - Shows only app title/logo
/// - Provides settings icon button
class SimplifiedHeaderWidget extends StatelessWidget {
  /// Callback when settings button is tapped
  final VoidCallback onSettingsTap;
  
  /// Optional app title to display (defaults to "Tasks")
  final String appTitle;

  const SimplifiedHeaderWidget({
    super.key,
    required this.onSettingsTap,
    this.appTitle = 'Tasks',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: EdgeInsets.symmetric(
        horizontal: AppTheme.horizontalPadding,
        vertical: 12,
      ),
      color: AppTheme.backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side: App title/logo
          _buildAppTitle(),
          // Right side: Settings button
          _buildSettingsButton(),
        ],
      ),
    );
  }

  /// Builds the app title section
  Widget _buildAppTitle() {
    return Text(
      appTitle,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
        letterSpacing: -0.5,
      ),
    );
  }

  /// Builds the settings button
  Widget _buildSettingsButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSettingsTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: const Icon(
            Icons.settings_outlined,
            size: 20,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
