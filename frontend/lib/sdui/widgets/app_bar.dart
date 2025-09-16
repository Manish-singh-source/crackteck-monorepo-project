import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Custom app bar widget for sales dashboard
/// Shows logo on left and notification bell with badge on right
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? logo;
  final bool showBadge;
  final int badgeCount;
  final VoidCallback? onNotificationTap;

  const CustomAppBar({
    super.key,
    this.logo,
    this.showBadge = false,
    this.badgeCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF007C2F),
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          SizedBox(
            height: 20,
            child: logo != null && logo!.isNotEmpty
                ? Image.asset(
                    logo!.replaceFirst('asset://', 'assets/images/'),
                    height: 20,
                    color: Colors.white,
                  )
                : const Text(
                    'CRACKTECH',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
          ),
          // Notification bell with badge
          GestureDetector(
            onTap: onNotificationTap ?? () => context.go('/notifications'),
            child: Stack(
              children: [
                const Icon(
                  Icons.notifications_outlined,
                  size: 24,
                  color: Colors.white,
                ),
                if (showBadge && badgeCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

/// Section header widget with title and optional CTA
class SectionHeader extends StatelessWidget {
  final String title;
  final String? ctaLabel;
  final String? ctaRoute;
  final VoidCallback? onCtaTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.ctaLabel,
    this.ctaRoute,
    this.onCtaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C1C1E),
            ),
          ),
          if (ctaLabel != null)
            GestureDetector(
              onTap: onCtaTap ?? () {
                if (ctaRoute != null) {
                  context.go(ctaRoute!);
                }
              },
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2EC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ctaLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF007C2F),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 14,
                      color: Color(0xFF007C2F),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Primary button widget
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? route;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: onTap ?? () {
          if (route != null) {
            context.go(route!);
          }
        },
        child: Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF007C2F),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal list container
class HList extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const HList({
    super.key,
    required this.children,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140, // Fixed height for task cards
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: children.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(right: index < children.length - 1 ? spacing : 0),
            child: children[index],
          );
        },
      ),
    );
  }
}
