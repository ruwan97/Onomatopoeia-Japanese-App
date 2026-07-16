import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? lottieAsset;
  final IconData? icon;
  final Widget? action;
  final double iconSize;
  final Color? iconColor;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.lottieAsset,
    this.icon,
    this.action,
    this.iconSize = 80,
    this.iconColor,
  });

  static EmptyState search(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      title: l10n.noResults,
      message: l10n.tryDifferentSearch,
      icon: Icons.search_off,
    );
  }

  static EmptyState favorites(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      title: l10n.noFavorites,
      message: l10n.tapHeartToAdd,
      icon: Icons.favorite_border,
    );
  }

  static EmptyState history(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      title: l10n.noHistory,
      message: l10n.wordsYouViewWillAppear,
      icon: Icons.history,
    );
  }

  static EmptyState networkError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      title: l10n.connectionError,
      message: l10n.checkInternet,
      icon: Icons.wifi_off,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (lottieAsset != null)
              Lottie.asset(
                lottieAsset!,
                width: iconSize * 1.5,
                height: iconSize * 1.5,
                fit: BoxFit.contain,
              )
            else if (icon != null)
              Icon(
                icon,
                size: iconSize,
                color: iconColor ?? Theme.of(context).colorScheme.onSurface.withAlpha(77), // 30% opacity: 255 * 0.3 = 77
              ),

            const SizedBox(height: 24),

            Text(
              title,
              style: AppTextStyles.headlineSmall.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(179), // 70% opacity: 255 * 0.7 = 179
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(128), // 50% opacity: 255 * 0.5 = 128
              ),
              textAlign: TextAlign.center,
            ),

            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}