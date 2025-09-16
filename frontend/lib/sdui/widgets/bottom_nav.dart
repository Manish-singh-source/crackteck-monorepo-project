import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Two-state bottom navigation widget
/// Primary state: Home / More / Profile
/// Secondary state: Leads / Follow-Up / Less / Meeting / Quotation
class BottomNav extends StatefulWidget {
  final List<BottomNavItem> items;
  final List<BottomNavItem> moreItems;
  final String currentRoute;

  const BottomNav({
    super.key,
    required this.items,
    required this.moreItems,
    required this.currentRoute,
  });

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  bool _showMoreItems = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _showMoreItems
              ? _buildMoreNavigation()
              : _buildPrimaryNavigation(),
        ),
      ),
    );
  }

  Widget _buildPrimaryNavigation() {
    return Container(
      key: const ValueKey('primary'),
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: widget.items.map((item) {
          final isActive = widget.currentRoute == item.route;
          return _buildNavItem(item, isActive, () => _handleNavTap(item));
        }).toList(),
      ),
    );
  }

  Widget _buildMoreNavigation() {
    return Container(
      key: const ValueKey('more'),
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: widget.moreItems.map((item) {
          final isActive = widget.currentRoute == item.route;
          return _buildNavItem(item, isActive, () => _handleNavTap(item));
        }).toList(),
      ),
    );
  }

  Widget _buildNavItem(BottomNavItem item, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFF7F7F7) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIconData(item.icon),
              size: 24,
              color: isActive
                  ? const Color(0xFF007C2F)
                  : const Color(0xFF9E9E9E),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isActive
                    ? const Color(0xFF007C2F)
                    : const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavTap(BottomNavItem item) {
    if (item.action == 'toggle_more') {
      setState(() {
        _showMoreItems = true;
      });
    } else if (item.action == 'toggle_less') {
      setState(() {
        _showMoreItems = false;
      });
    } else if (item.route != null) {
      context.go(item.route!);
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'home':
        return Icons.home;
      case 'expand_less':
        return Icons.expand_less;
      case 'expand_more':
        return Icons.expand_more;
      case 'person':
        return Icons.person;
      case 'leads':
        return Icons.people;
      case 'follow_up':
        return Icons.schedule;
      case 'handshake':
        return Icons.handshake;
      case 'table':
        return Icons.table_chart;
      default:
        return Icons.help;
    }
  }
}

/// Bottom navigation item model
class BottomNavItem {
  final String icon;
  final String label;
  final String? route;
  final String? action;

  const BottomNavItem({
    required this.icon,
    required this.label,
    this.route,
    this.action,
  });

  factory BottomNavItem.fromJson(Map<String, dynamic> json) {
    return BottomNavItem(
      icon: json['icon'] ?? '',
      label: json['label'] ?? '',
      route: json['route'],
      action: json['action'],
    );
  }
}
