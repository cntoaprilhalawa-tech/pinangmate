import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import 'animations.dart';

/// Kartu bergaya Modern Heritage.
class HeritageCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;
  final int? enterIndex;

  const HeritageCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = AppColors.white,
    this.borderColor = AppColors.ivoryBorder,
    this.radius = 16,
    this.enterIndex,
  });

  @override
  Widget build(BuildContext context) {
    final Widget body = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: alphaColor(AppColors.darkGreen, 0.07),
            blurRadius: 22,
            spreadRadius: -2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: alphaColor(AppColors.antiqueGold, 0.10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    Widget result = PressScale(enabled: onTap != null, child: body);
    if (enterIndex != null) {
      result = FadeSlideIn(
        delay: staggerDelay(enterIndex!),
        child: result,
      );
    }
    return result;
  }
}

class AssetImageBox extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AssetImageBox({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final Widget image = Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: AppColors.softEmerald,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          color: AppColors.emerald,
          size: 28,
        ),
      ),
    );
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const GoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget btn = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.antiqueGold,
        foregroundColor: AppColors.deepNight,
        disabledBackgroundColor: AppColors.ivoryBorder,
        disabledForegroundColor: AppColors.muted,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.deepNight),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: AppTheme.sans(
              size: 14,
              weight: FontWeight.w700,
              color: AppColors.deepNight,
            ),
          ),
        ],
      ),
    );
    final Widget pressable = PressScale(scale: 0.96, child: btn);
    return fullWidth
        ? SizedBox(width: double.infinity, child: pressable)
        : pressable;
  }
}

class EmeraldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const EmeraldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget btn = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.emerald,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.ivoryBorder,
        disabledForegroundColor: AppColors.muted,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.white),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: AppTheme.sans(
              size: 14,
              weight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
    final Widget pressable = PressScale(scale: 0.96, child: btn);
    return fullWidth
        ? SizedBox(width: double.infinity, child: pressable)
        : pressable;
  }
}

class RatingBadge extends StatelessWidget {
  final double rating;
  final int? count;

  const RatingBadge({super.key, required this.rating, this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: alphaColor(AppColors.antiqueGold, 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: AppColors.antiqueGold,
          ),
          const SizedBox(width: 3),
          Text(
            formatRating(rating),
            style: AppTheme.sans(
              size: 11.5,
              weight: FontWeight.w700,
              color: AppColors.darkGreen,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 3),
            Text(
              '($count)',
              style: AppTheme.sans(size: 10.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      offset: const Offset(-16, 0),
      duration: const Duration(milliseconds: 480),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.lightGold, AppColors.antiqueGold],
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTheme.serif(
                size: 19,
                weight: FontWeight.w700,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: AppTheme.sans(
                  size: 12.5,
                  weight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeSlideIn(
              offset: Offset.zero,
              scaleFrom: 0.5,
              curve: Curves.easeOutBack,
              duration: const Duration(milliseconds: 650),
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.softEmerald,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: alphaColor(AppColors.antiqueGold, 0.5),
                  ),
                ),
                child: Icon(icon, size: 30, color: AppColors.emerald),
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              offset: const Offset(0, 14),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTheme.serif(size: 18, color: AppColors.darkGreen),
              ),
            ),
            const SizedBox(height: 6),
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              offset: const Offset(0, 14),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTheme.sans(
                  size: 13,
                  color: AppColors.muted,
                  height: 1.45,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FadeSlideIn(
                delay: const Duration(milliseconds: 300),
                offset: const Offset(0, 14),
                child: EmeraldButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  fullWidth: false,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}