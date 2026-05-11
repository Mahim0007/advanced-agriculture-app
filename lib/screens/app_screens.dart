import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_controller.dart';
import '../core/app_theme.dart';
import '../models/farm_models.dart';
import '../widgets/app_navigation.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.snapshot,
    required this.onNavigate,
    required this.onStartIrrigation,
    super.key,
  });

  final FarmSnapshot snapshot;
  final ValueChanged<PlantPage> onNavigate;
  final Future<void> Function(Duration duration) onStartIrrigation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrics = snapshot.metrics.take(4).toList();
    return AppScrollView(
      children: [
        Row(
          children: [
            Text(
              'Last Updated',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0,
              ),
            ),
            const Spacer(),
            Text(
              _todayLabel(snapshot.lastUpdated),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        WeatherCard(weather: snapshot.weather),
        SectionTitle(
          title: 'Quick Overview',
          trailing: TextButton(
            onPressed: () => onNavigate(PlantPage.sensors),
            child: const Text('View all'),
          ),
        ),
        ResponsiveMetricGrid(
          minTileWidth: 148,
          children: [
            for (final metric in metrics)
              SensorMetricCard(
                metric: metric,
                onTap: () => onNavigate(PlantPage.sensors),
              ),
          ],
        ),
        AppCard(
          onTap: () => onNavigate(PlantPage.irrigation),
          child: Row(
            children: [
              MetricIcon(
                icon: Icons.water_drop_outlined,
                color: scheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Irrigation Status',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      snapshot.irrigation.autoMode
                          ? 'Auto Mode'
                          : 'Manual Mode',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      snapshot.irrigation.systemActive
                          ? 'System is active'
                          : 'System is paused',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Start 10 minute irrigation',
                onPressed: () => onStartIrrigation(const Duration(minutes: 10)),
                icon: const Icon(Icons.play_arrow_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        ResponsiveMetricGrid(
          minTileWidth: 220,
          children: [
            ActionShortcut(
              icon: Icons.smart_toy_outlined,
              title: 'AI Recommendations',
              subtitle: '3 active suggestions',
              onTap: () => onNavigate(PlantPage.recommendations),
            ),
            ActionShortcut(
              icon: Icons.router_outlined,
              title: 'Device Status',
              subtitle: '${snapshot.devices.length} devices online',
              onTap: () => onNavigate(PlantPage.deviceStatus),
            ),
          ],
        ),
      ],
    );
  }
}

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      children: [
        SegmentedSelector(
          items: const ['Live', 'History'],
          selectedIndex: _tab,
          onSelected: (value) => setState(() => _tab = value),
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            children: [
              for (
                var index = 0;
                index < widget.snapshot.metrics.length;
                index++
              ) ...[
                MetricListTile(metric: widget.snapshot.metrics[index]),
                if (index != widget.snapshot.metrics.length - 1)
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              ],
            ],
          ),
        ),
        AppCard(
          color: context.isDark ? const Color(0xFF172019) : AppColors.mint,
          child: Row(
            children: [
              MetricIcon(
                icon: Icons.bolt_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _tab == 0
                      ? 'Live telemetry is refreshing from the active sensor stream.'
                      : 'History mode compares the previous 24 hours with today.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _period = 0;
  late String _metricId = widget.snapshot.metrics.first.id;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = widget.snapshot.metrics.firstWhere(
      (metric) => metric.id == _metricId,
      orElse: () => widget.snapshot.metrics.first,
    );
    final values = _normalizedValues(selected);
    final average = values.reduce((a, b) => a + b) / values.length;
    final max = values.reduce(math.max);
    final min = values.reduce(math.min);

    return AppScrollView(
      children: [
        SegmentedSelector(
          items: const ['Day', 'Week', 'Month', 'Year'],
          selectedIndex: _period,
          onSelected: (value) => setState(() => _period = value),
          compact: true,
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _metricId,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: [
                    for (final metric in widget.snapshot.metrics)
                      DropdownMenuItem(
                        value: metric.id,
                        child: Text(metric.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _metricId = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 260,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: selected.unit == '' ? 14 : 100,
                    gridData: FlGridData(
                      show: true,
                      horizontalInterval: selected.unit == '' ? 3.5 : 25,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Theme.of(context).dividerColor,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 38,
                          interval: selected.unit == '' ? 3.5 : 25,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              selected.unit == ''
                                  ? value.toStringAsFixed(value == 0 ? 0 : 1)
                                  : '${value.toInt()}%',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    letterSpacing: 0,
                                  ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: 3,
                          getTitlesWidget: (value, meta) {
                            const labels = [
                              '00:00',
                              '06:00',
                              '12:00',
                              '18:00',
                              '24:00',
                            ];
                            final index = (value / 3).round().clamp(
                              0,
                              labels.length - 1,
                            );
                            return Text(
                              labels[index],
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    letterSpacing: 0,
                                  ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < values.length; i++)
                            FlSpot(i.toDouble(), values[i]),
                        ],
                        isCurved: true,
                        curveSmoothness: .36,
                        barWidth: 3,
                        color: scheme.primary,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              scheme.primary.withValues(alpha: .24),
                              scheme.primary.withValues(alpha: .02),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ResponsiveMetricGrid(
          minTileWidth: 118,
          children: [
            StatCard(
              label: 'Average',
              value: '${average.round()}${selected.unit}',
            ),
            StatCard(label: 'Max', value: '${max.round()}${selected.unit}'),
            StatCard(label: 'Min', value: '${min.round()}${selected.unit}'),
          ],
        ),
      ],
    );
  }

  List<double> _normalizedValues(SensorMetric metric) {
    if (metric.unit == '') {
      return metric.history;
    }
    if (metric.unit == '°C') {
      return metric.history
          .map((value) => value.clamp(0, 100).toDouble())
          .toList();
    }
    return metric.history;
  }
}

class IrrigationScreen extends StatefulWidget {
  const IrrigationScreen({
    required this.snapshot,
    required this.onStartIrrigation,
    required this.onAutoModeChanged,
    super.key,
  });

  final FarmSnapshot snapshot;
  final Future<void> Function(Duration duration) onStartIrrigation;
  final Future<void> Function(bool enabled) onAutoModeChanged;

  @override
  State<IrrigationScreen> createState() => _IrrigationScreenState();
}

class _IrrigationScreenState extends State<IrrigationScreen> {
  int _durationIndex = 1;
  bool _busy = false;
  final _durations = const [5, 10, 20, 30];

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      children: [
        AppCard(
          child: Row(
            children: [
              MetricIcon(
                icon: Icons.eco_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Mode',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      widget.snapshot.irrigation.autoMode
                          ? 'Auto Mode'
                          : 'Manual Mode',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      widget.snapshot.irrigation.autoMode
                          ? 'System will irrigate automatically'
                          : 'Manual control is active',
                    ),
                  ],
                ),
              ),
              Switch(
                value: widget.snapshot.irrigation.autoMode,
                onChanged: (value) => widget.onAutoModeChanged(value),
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manual Control',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Select Duration',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 10),
              SegmentedSelector(
                items: [for (final value in _durations) '$value Min'],
                selectedIndex: _durationIndex,
                onSelected: (value) => setState(() => _durationIndex = value),
                compact: true,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : _start,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow_rounded),
                label: const Text('Start Irrigation'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
        SectionTitle(title: 'Schedule'),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              AppListTile(
                icon: Icons.schedule_rounded,
                title: 'Next Irrigation',
                subtitle: _dateTimeLabel(
                  widget.snapshot.irrigation.nextIrrigation,
                ),
                trailing: const SizedBox.shrink(),
              ),
              Divider(height: 1, color: Theme.of(context).dividerColor),
              AppListTile(
                icon: Icons.receipt_long_outlined,
                title: 'Irrigation Logs',
                subtitle: 'View all logs',
              ),
            ],
          ),
        ),
        for (final log in widget.snapshot.irrigation.logs.take(2))
          AppCard(
            padding: const EdgeInsets.all(14),
            child: AppListTile(
              icon: Icons.water_drop,
              title: log.title,
              subtitle: '${log.subtitle} • ${_compactTime(log.time)}',
              trailing: const SizedBox.shrink(),
              iconColor: AppColors.info,
            ),
          ),
      ],
    );
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      await widget.onStartIrrigation(
        Duration(minutes: _durations[_durationIndex]),
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Irrigation started')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _filter = 0;
  final _filters = const ['All', 'Critical', 'Warning', 'Info'];

  @override
  Widget build(BuildContext context) {
    final alerts = widget.snapshot.alerts.where((alert) {
      return switch (_filter) {
        1 => alert.level == AlertLevel.critical,
        2 => alert.level == AlertLevel.warning,
        3 =>
          alert.level == AlertLevel.info || alert.level == AlertLevel.success,
        _ => true,
      };
    }).toList();

    return AppScrollView(
      children: [
        SegmentedSelector(
          items: _filters,
          selectedIndex: _filter,
          onSelected: (value) => setState(() => _filter = value),
          compact: true,
        ),
        for (final alert in alerts)
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetricIcon(
                  icon: alertIcon(alert.level),
                  color: alertColor(alert.level),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              alert.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                          Text(
                            _compactTime(alert.time),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  letterSpacing: 0,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(alert.message),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      children: [
        AppCard(
          color: context.isDark ? const Color(0xFF162116) : AppColors.mint,
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricIcon(
                    icon: Icons.smart_toy_rounded,
                    color: AppColors.info,
                    size: 54,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(
                          label: 'AI Suggestion',
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Irrigate Zone 2 today.',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        Text('Soil moisture is low and temperature is high.'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: () {}, child: const Text('View Details')),
            ],
          ),
        ),
        SectionTitle(title: 'Suggestions'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            children: [
              for (
                var index = 0;
                index < snapshot.recommendations.length;
                index++
              ) ...[
                AppListTile(
                  icon: snapshot.recommendations[index].icon,
                  title: snapshot.recommendations[index].title,
                  subtitle: snapshot.recommendations[index].message,
                ),
                if (index != snapshot.recommendations.length - 1)
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class DeviceStatusScreen extends StatelessWidget {
  const DeviceStatusScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final controller = snapshot.devices.first;
    return AppScrollView(
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: Icon(
                  Icons.wifi_rounded,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 42,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      controller.status,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      'Last Seen: ${_todayLabel(controller.lastSeen)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionTitle(title: 'Connected Devices'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            children: [
              for (var index = 1; index < snapshot.devices.length; index++) ...[
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Text(
                          snapshot.devices[index].name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    StatusBadge(
                      label: snapshot.devices[index].status,
                      color: AppColors.leaf,
                      compact: true,
                    ),
                  ],
                ),
                if (index != snapshot.devices.length - 1)
                  Divider(height: 1, color: Theme.of(context).dividerColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AppScrollView(
      children: [
        SectionTitle(title: 'System Settings'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            children: [
              _SettingRow(
                title: 'Irrigation Mode',
                value: snapshot.irrigation.autoMode ? 'Auto' : 'Manual',
              ),
              _SettingRow(title: 'Soil Moisture Threshold', value: '30%'),
              _SettingRow(title: 'pH Range', value: '6.0 - 7.0'),
              _SettingRow(title: 'Irrigation Schedule', value: 'Configure'),
              _SettingRow(
                title: 'Units',
                value: 'Metric (°C)',
                showDivider: false,
              ),
            ],
          ),
        ),
        SectionTitle(title: 'App Settings'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return Column(
                children: [
                  AppListTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    trailing: Switch(
                      value: controller.notifications,
                      onChanged: controller.toggleNotifications,
                    ),
                  ),
                  Divider(height: 1, color: Theme.of(context).dividerColor),
                  AppListTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Theme',
                    subtitle: _themeModeLabel(controller.themeMode),
                    trailing: PopupMenuButton<ThemeMode>(
                      tooltip: 'Change theme',
                      initialValue: controller.themeMode,
                      onSelected: controller.setThemeMode,
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: ThemeMode.system,
                          child: Text('System'),
                        ),
                        PopupMenuItem(
                          value: ThemeMode.light,
                          child: Text('Light'),
                        ),
                        PopupMenuItem(
                          value: ThemeMode.dark,
                          child: Text('Dark'),
                        ),
                      ],
                      child: const Icon(Icons.chevron_right_rounded),
                    ),
                  ),
                  Divider(height: 1, color: Theme.of(context).dividerColor),
                  const AppListTile(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    subtitle: 'English',
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.snapshot, super.key});

  final FarmSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      children: [
        AppCard(
          child: Row(
            children: [
              const SizedBox(width: 76, height: 76, child: UserAvatarArt()),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      snapshot.profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(snapshot.profile.phone),
                    Text(
                      snapshot.profile.plan,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionTitle(title: 'Account'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            children: [
              const AppListTile(
                icon: Icons.person_outline,
                title: 'Edit Profile',
              ),
              Divider(height: 1, color: Theme.of(context).dividerColor),
              const AppListTile(
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
              ),
              Divider(height: 1, color: Theme.of(context).dividerColor),
              const AppListTile(icon: Icons.logout_rounded, title: 'Logout'),
            ],
          ),
        ),
        SectionTitle(title: 'About'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(
            children: [
              const AppListTile(
                icon: Icons.info_outline_rounded,
                title: 'About App',
              ),
              Divider(height: 1, color: Theme.of(context).dividerColor),
              const AppListTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({required this.onConnectDevice, super.key});

  final Future<void> Function(String deviceName) onConnectDevice;

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();
  bool _connected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      children: [
        AppCard(
          child: Column(
            children: [
              const Center(
                child: SizedBox(
                  width: 260,
                  height: 190,
                  child: ClipRect(child: DeviceSearchArt()),
                ),
              ),
              Text(
                _connected ? 'Device connected' : 'Searching for devices...',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                _connected
                    ? 'ESP32 Controller is ready for monitoring'
                    : 'Make sure your device is powered on and connected to Wi-Fi',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Transform.rotate(
                    angle: _controller.value * math.pi * 2,
                    child: SizedBox(
                      width: 66,
                      height: 66,
                      child: CircularProgressIndicator(
                        strokeWidth: 5,
                        valueColor: AlwaysStoppedAnimation(
                          Theme.of(context).colorScheme.primary,
                        ),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: .12),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                _connected ? 'Connected' : 'Scanning...',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        SectionTitle(title: 'Devices Found'),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ESP32 Controller',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '00:1A:2B:3C:4D:5E',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: _connected ? null : _connect,
                child: Text(_connected ? 'Added' : 'Connect'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _connect() async {
    await widget.onConnectDevice('ESP32 Controller');
    if (mounted) {
      setState(() => _connected = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Device connected')));
    }
  }
}

class WeatherCard extends StatelessWidget {
  const WeatherCard({required this.weather, super.key});

  final WeatherSummary weather;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: context.isDark
              ? [const Color(0xFF2F4638), const Color(0xFF1B2E24)]
              : [const Color(0xFFE7F4E3), const Color(0xFFD8ECE3)],
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: context.isDark ? .08 : .72),
            ),
            child: const Icon(
              Icons.wb_cloudy_rounded,
              color: Color(0xFFFFC928),
              size: 40,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.toInt()}°C',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  weather.condition,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${weather.humidity}%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Humidity',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ActionShortcut extends StatelessWidget {
  const ActionShortcut({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          MetricIcon(icon: icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class ResponsiveMetricGrid extends StatelessWidget {
  const ResponsiveMetricGrid({
    required this.children,
    required this.minTileWidth,
    this.childAspectRatio,
    super.key,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double? childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = math.max(1, constraints.maxWidth ~/ minTileWidth);
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: count,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio:
              childAspectRatio ?? (minTileWidth < 160 ? .82 : 2.95),
          children: children,
        );
      },
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class AppScrollView extends StatelessWidget {
  const AppScrollView({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 780;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 28 : 16,
            16,
            isWide ? 28 : 16,
            24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 1080 : 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < children.length; index++) ...[
                    if (index != 0) const SizedBox(height: 14),
                    children[index],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.value,
    this.showDivider = true,
  });

  final String title;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: Theme.of(context).dividerColor),
      ],
    );
  }
}

String _themeModeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };
}

String _todayLabel(DateTime value) {
  return 'Today, ${DateFormat('hh:mm a').format(value)}';
}

String _dateTimeLabel(DateTime value) {
  return 'Today, ${DateFormat('hh:mm a').format(value)}';
}

String _compactTime(DateTime value) {
  final now = DateTime(2026, 5, 11);
  if (value.year == now.year &&
      value.month == now.month &&
      value.day == now.day) {
    return DateFormat('hh:mm a').format(value);
  }
  return DateFormat('MMM d, hh:mm a').format(value);
}
