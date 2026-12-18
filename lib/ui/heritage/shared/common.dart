import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'animations.dart';

/// Kartu bergaya Modern Heritage (putih gading, garis emas tipis, bayangan emerald lembut).
class HeritageCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;

  /// Bila diisi, kartu muncul dengan animasi fade + geser berjenjang.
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

/// Pemanggil gambar aset lokal dengan fallback aman bila file diganti atau tidak ditemukan.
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
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (_, __, ___) {
        return Container(
          width: width,
          height: height,
          color: AppColors.softEmerald,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.image_outlined,
                  color: AppColors.emerald, size: 28),
              const SizedBox(height: 4),
              Text('PinangMate',
                  style: AppTheme.sans(size: 11, color: AppColors.emerald)),
            ],
          ),
        );
      },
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
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

class CategoryBadge extends StatelessWidget {
  final Kategori kategori;
  final bool onDark;

  const CategoryBadge({
    super.key,
    required this.kategori,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: onDark
            ? alphaColor(AppColors.deepNight, 0.72)
            : AppColors.softEmerald,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: onDark
              ? alphaColor(AppColors.lightGold, 0.7)
              : alphaColor(AppColors.emerald, 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            kategori.icon,
            size: 12,
            color: onDark ? AppColors.lightGold : AppColors.emerald,
          ),
          const SizedBox(width: 4),
          Text(
            kategori.label,
            style: AppTheme.sans(
              size: 11,
              weight: FontWeight.w700,
              color: onDark ? AppColors.warmIvory : AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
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
          const Icon(Icons.star_rounded,
              size: 14, color: AppColors.antiqueGold),
          const SizedBox(width: 3),
          Text(
            formatRating(rating),
            style: AppTheme.sans(
                size: 11.5,
                weight: FontWeight.w700,
                color: AppColors.darkGreen),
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

class OpenBadge extends StatelessWidget {
  final bool isOpen;

  const OpenBadge({super.key, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final Color c = isOpen ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: alphaColor(c, 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: alphaColor(c, 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            isOpen ? 'Buka' : 'Tutup',
            style: AppTheme.sans(size: 11, weight: FontWeight.w700, color: c),
          ),
        ],
      ),
    );
  }
}

class EventStatusBadge extends StatelessWidget {
  final EventStatus status;

  const EventStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: alphaColor(status.color, 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: alphaColor(status.color, 0.45)),
      ),
      child: Text(
        status.label,
        style: AppTheme.sans(
            size: 11, weight: FontWeight.w700, color: status.color),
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
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, v, child) => Container(
            width: 5,
            height: 22 * v,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.lightGold, AppColors.antiqueGold],
              ),
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                  color: alphaColor(AppColors.antiqueGold, 0.5),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: AppTheme.serif(
                size: 19, weight: FontWeight.w700, color: AppColors.darkGreen),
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
                  color: AppColors.emerald),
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
                      color: alphaColor(AppColors.antiqueGold, 0.5)),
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
                    size: 13, color: AppColors.muted, height: 1.45),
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

/// Navigasi bawah utama (ShellRoute 5 tab).
class PinangMateShell extends StatelessWidget {
  final Widget child;
  final String location;

  const PinangMateShell({
    super.key,
    required this.child,
    required this.location,
  });

  int _indexForLocation(String loc) {
    if (loc.startsWith('/explore')) return 1;
    if (loc.startsWith('/itinerary')) return 2;
    if (loc.startsWith('/map')) return 3;
    if (loc.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final int current = _indexForLocation(location);
    final List<_NavItem> items = const [
      _NavItem('/home', 'Beranda', Icons.home_outlined, Icons.home_rounded),
      _NavItem(
          '/explore', 'Jelajah', Icons.explore_outlined, Icons.explore_rounded),
      _NavItem('/itinerary', 'Rencana', Icons.event_note_outlined,
          Icons.event_note_rounded),
      _NavItem('/map', 'Peta', Icons.map_outlined, Icons.map_rounded),
      _NavItem('/profile', 'Akun', Icons.person_outline_rounded,
          Icons.person_rounded),
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.darkGreen,
          border: const Border(
              top: BorderSide(color: AppColors.antiqueGold, width: 1.4)),
          boxShadow: [
            BoxShadow(
              color: alphaColor(AppColors.deepNight, 0.2),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    // Penanda emas yang meluncur antar tab.
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                      left: current * w + w * 0.28,
                      width: w * 0.44,
                      top: 0,
                      height: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.antiqueGold, AppColors.lightGold],
                          ),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(3)),
                          boxShadow: [
                            BoxShadow(
                              color: alphaColor(AppColors.lightGold, 0.6),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        children: List.generate(items.length, (i) {
                          final _NavItem nav = items[i];
                          final bool active = i == current;
                          return Expanded(
                            child: PressScale(
                              scale: 0.9,
                              child: InkWell(
                                onTap: () {
                                  if (!active) context.go(nav.route);
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? alphaColor(
                                                AppColors.antiqueGold, 0.22)
                                            : Colors.transparent,
                                        borderRadius:
                                            BorderRadius.circular(18),
                                      ),
                                      child: AnimatedScale(
                                        scale: active ? 1.16 : 1.0,
                                        duration:
                                            const Duration(milliseconds: 380),
                                        curve: Curves.easeOutBack,
                                        child: Icon(
                                          active ? nav.activeIcon : nav.icon,
                                          size: 22,
                                          color: active
                                              ? AppColors.lightGold
                                              : alphaColor(
                                                  AppColors.warmIvory, 0.7),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      style: AppTheme.sans(
                                        size: 11,
                                        weight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: active
                                            ? AppColors.lightGold
                                            : alphaColor(
                                                AppColors.warmIvory, 0.72),
                                      ),
                                      child: Text(nav.label),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem(this.route, this.label, this.icon, this.activeIcon);
}
