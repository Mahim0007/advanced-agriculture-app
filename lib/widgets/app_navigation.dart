import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

enum PlantPage {
  dashboard,
  sensors,
  analytics,
  irrigation,
  alerts,
  recommendations,
  deviceStatus,
  settings,
  profile,
  addDevice,
}

extension PlantPageLabel on PlantPage {
  String get title {
    return switch (this) {
      PlantPage.dashboard => 'Dashboard',
      PlantPage.sensors => 'Sensors',
      PlantPage.analytics => 'Analytics',
      PlantPage.irrigation => 'Irrigation Control',
      PlantPage.alerts => 'Alerts',
      PlantPage.recommendations => 'Recommendations',
      PlantPage.deviceStatus => 'Device Status',
      PlantPage.settings => 'Settings',
      PlantPage.profile => 'Profile',
      PlantPage.addDevice => 'Add Device',
    };
  }
}

class AppTopBar extends StatelessWidget {
  const AppTopBar({
    required this.title,
    required this.page,
    required this.onNavigate,
    this.canPop = false,
    this.onBack,
    super.key,
  });

  final String title;
  final PlantPage page;
  final ValueChanged<PlantPage> onNavigate;
  final bool canPop;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.forest,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 58,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: canPop ? 'Back' : 'Menu',
                  onPressed: canPop
                      ? onBack
                      : () => onNavigate(PlantPage.settings),
                  icon: Icon(canPop ? Icons.arrow_back : Icons.menu_rounded),
                  color: Colors.white,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 72),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (page == PlantPage.dashboard)
                      IconButton(
                        tooltip: 'Profile',
                        onPressed: () => onNavigate(PlantPage.profile),
                        icon: const Icon(Icons.account_circle_outlined),
                        color: Colors.white,
                      ),
                    IconButton(
                      tooltip: page == PlantPage.alerts ? 'Filter' : 'Alerts',
                      onPressed: () => onNavigate(PlantPage.alerts),
                      icon: Icon(
                        page == PlantPage.alerts
                            ? Icons.filter_list_rounded
                            : Icons.notifications_none_rounded,
                      ),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    required this.currentPage,
    required this.onNavigate,
    super.key,
  });

  final PlantPage currentPage;
  final ValueChanged<PlantPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.lime;
    const inactiveColor = Colors.white70;
    final navItems = [
      _NavItem(PlantPage.dashboard, Icons.home_rounded, 'Home'),
      _NavItem(PlantPage.analytics, Icons.analytics_outlined, 'Analytics'),
      _NavItem(PlantPage.irrigation, Icons.tune_rounded, 'Control'),
      _NavItem(PlantPage.alerts, Icons.notifications_none_rounded, 'Alerts'),
    ];

    return Container(
      color: AppColors.forest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.forestDeep.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .08),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _BottomNavButton(
                            item: navItems[0],
                            selected: currentPage == navItems[0].page,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            onTap: onNavigate,
                          ),
                        ),
                        Expanded(
                          child: _BottomNavButton(
                            item: navItems[1],
                            selected: currentPage == navItems[1].page,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            onTap: onNavigate,
                          ),
                        ),
                        const SizedBox(width: 74),
                        Expanded(
                          child: _BottomNavButton(
                            item: navItems[2],
                            selected: currentPage == navItems[2].page,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            onTap: onNavigate,
                          ),
                        ),
                        Expanded(
                          child: _BottomNavButton(
                            item: navItems[3],
                            selected: currentPage == navItems[3].page,
                            activeColor: activeColor,
                            inactiveColor: inactiveColor,
                            onTap: onNavigate,
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 5,
                      child: Material(
                        color: AppColors.leaf,
                        shape: const CircleBorder(),
                        elevation: 10,
                        shadowColor: AppColors.leaf.withValues(alpha: .45),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => onNavigate(PlantPage.addDevice),
                          child: SizedBox(
                            width: 58,
                            height: 58,
                            child: Icon(
                              Icons.eco_rounded,
                              color: Colors.white,
                              size: 32,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: .22),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DesktopNavigationRail extends StatelessWidget {
  const DesktopNavigationRail({
    required this.currentPage,
    required this.onNavigate,
    super.key,
  });

  final PlantPage currentPage;
  final ValueChanged<PlantPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final pages = [
      PlantPage.dashboard,
      PlantPage.sensors,
      PlantPage.analytics,
      PlantPage.irrigation,
      PlantPage.alerts,
      PlantPage.recommendations,
      PlantPage.deviceStatus,
      PlantPage.settings,
      PlantPage.profile,
      PlantPage.addDevice,
    ];
    return Container(
      width: 248,
      color: AppColors.forest,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 18, 22, 24),
              child: Row(
                children: [
                  Icon(Icons.eco_rounded, color: AppColors.lime, size: 34),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Smart Plant',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return _RailButton(
                    page: page,
                    selected: currentPage == page,
                    onTap: () => onNavigate(page),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<PlantPage> onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    return InkWell(
      onTap: () => onTap(item.page),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: color, size: 22),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.page,
    required this.selected,
    required this.onTap,
  });

  final PlantPage page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: .13)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  _iconForPage(page),
                  color: selected ? AppColors.lime : Colors.white70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    page.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white70,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForPage(PlantPage page) {
    return switch (page) {
      PlantPage.dashboard => Icons.home_rounded,
      PlantPage.sensors => Icons.water_drop_outlined,
      PlantPage.analytics => Icons.analytics_outlined,
      PlantPage.irrigation => Icons.tune_rounded,
      PlantPage.alerts => Icons.notifications_none_rounded,
      PlantPage.recommendations => Icons.smart_toy_outlined,
      PlantPage.deviceStatus => Icons.router_outlined,
      PlantPage.settings => Icons.settings_outlined,
      PlantPage.profile => Icons.person_outline,
      PlantPage.addDevice => Icons.add_circle_outline_rounded,
    };
  }
}

class _NavItem {
  const _NavItem(this.page, this.icon, this.label);

  final PlantPage page;
  final IconData icon;
  final String label;
}
