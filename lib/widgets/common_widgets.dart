import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/farm_models.dart';

Color statusColor(MetricStatus status) {
  return switch (status) {
    MetricStatus.optimal => AppColors.leaf,
    MetricStatus.normal => const Color(0xFF24B8A8),
    MetricStatus.warning => AppColors.warning,
    MetricStatus.critical => AppColors.critical,
  };
}

Color alertColor(AlertLevel level) {
  return switch (level) {
    AlertLevel.info => AppColors.info,
    AlertLevel.warning => AppColors.warning,
    AlertLevel.critical => AppColors.critical,
    AlertLevel.success => AppColors.leaf,
  };
}

IconData alertIcon(AlertLevel level) {
  return switch (level) {
    AlertLevel.info => Icons.water_drop,
    AlertLevel.warning => Icons.warning_amber_rounded,
    AlertLevel.critical => Icons.report_problem_rounded,
    AlertLevel.success => Icons.check_circle,
  };
}

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(22);
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.cardSurface,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? theme.dividerColor.withValues(alpha: .7),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.color,
    this.compact = false,
    super.key,
  });

  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? .18 : .12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class MetricIcon extends StatelessWidget {
  const MetricIcon({
    required this.icon,
    required this.color,
    this.size = 42,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? .2 : .12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * .55),
    );
  }
}

class SensorMetricCard extends StatelessWidget {
  const SensorMetricCard({required this.metric, this.onTap, super.key});

  final SensorMetric metric;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MetricIcon(icon: metric.icon, color: metric.accent, size: 38),
              const Spacer(),
              Icon(
                switch (metric.trend) {
                  TrendDirection.up => Icons.trending_up_rounded,
                  TrendDirection.down => Icons.trending_down_rounded,
                  TrendDirection.stable => Icons.trending_flat_rounded,
                },
                color: statusColor(metric.status),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            metric.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.formattedValue,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          Text(
            metric.statusText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: statusColor(metric.status),
              letterSpacing: 0,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class MetricListTile extends StatelessWidget {
  const MetricListTile({required this.metric, this.onTap, super.key});

  final SensorMetric metric;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
          child: Row(
            children: [
              MetricIcon(icon: metric.icon, color: metric.accent, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      metric.statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor(metric.status),
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 92,
                height: 36,
                child: Sparkline(
                  values: metric.history,
                  color: statusColor(metric.status),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 56,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    metric.formattedValue,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Sparkline extends StatelessWidget {
  const Sparkline({
    required this.values,
    required this.color,
    this.fill = false,
    super.key,
  });

  final List<double> values;
  final Color color;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(
        values: values,
        color: color,
        fill: fill,
        gridColor: Theme.of(context).dividerColor,
      ),
    );
  }
}

class SegmentedSelector extends StatelessWidget {
  const SegmentedSelector({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.compact = false,
    super.key,
  });

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: .5)
            : scheme.primary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
                child: _SegmentButton(
                  label: items[index],
                  selected: selectedIndex == index,
                  compact: compact,
                  onTap: () => onSelected(index),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor =
        iconColor ?? Theme.of(context).colorScheme.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
          child: Row(
            children: [
              MetricIcon(icon: icon, color: effectiveIconColor, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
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
              trailing ?? const Icon(Icons.chevron_right_rounded, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class PlantMark extends StatelessWidget {
  const PlantMark({this.size = 64, this.background = true, super.key});

  final double size;
  final bool background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lime, width: 3),
        color: background ? AppColors.leaf.withValues(alpha: .12) : null,
      ),
      child: Icon(Icons.eco_rounded, color: AppColors.lime, size: size * .55),
    );
  }
}

class PlantHeroArt extends StatelessWidget {
  const PlantHeroArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PlantHeroPainter(isDark: context.isDark),
      child: const SizedBox.expand(),
    );
  }
}

class DeviceSearchArt extends StatelessWidget {
  const DeviceSearchArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DeviceSearchPainter(isDark: context.isDark),
      child: const SizedBox.expand(),
    );
  }
}

class UserAvatarArt extends StatelessWidget {
  const UserAvatarArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _UserAvatarPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.compact,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedBackground = context.isDark ? scheme.primary : scheme.surface;
    final selectedForeground = context.isDark
        ? scheme.onPrimary
        : scheme.primary;
    final foreground = selected ? selectedForeground : scheme.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: compact ? 36 : 42,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? selectedBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: context.isDark
                          ? scheme.primary.withValues(alpha: .16)
                          : Colors.black.withValues(alpha: .08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.color,
    required this.fill,
    required this.gridColor,
  });

  final List<double> values;
  final Color color;
  final bool fill;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.isEmpty) {
      return;
    }
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = (maxValue - minValue).abs() < .001 ? 1 : maxValue - minValue;
    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = index / (values.length - 1) * size.width;
      final normalized = (values[index] - minValue) / range;
      final y = size.height - normalized * size.height;
      points.add(Offset(x, y.clamp(2, size.height - 2)));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final current = points[index];
      final controlX = (previous.dx + current.dx) / 2;
      path.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    if (fill) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .22), color.withValues(alpha: .02)],
        ).createShader(Offset.zero & size);
      canvas.drawPath(fillPath, fillPaint);
    }

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: .35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height * .72),
      Offset(size.width, size.height * .72),
      gridPaint,
    );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = fill ? 3 : 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.fill != fill;
  }
}

class _PlantHeroPainter extends CustomPainter {
  const _PlantHeroPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final soilPaint = Paint()
      ..shader =
          LinearGradient(
            colors: isDark
                ? [const Color(0xFF24180E), const Color(0xFF0D0F0A)]
                : [const Color(0xFF6D4B2A), const Color(0xFF302013)],
          ).createShader(
            Rect.fromLTWH(0, size.height * .72, size.width, size.height * .28),
          );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .52, size.height * .82),
        width: size.width * .9,
        height: size.height * .2,
      ),
      soilPaint,
    );

    final pipePaint = Paint()
      ..color = const Color(0xFF2F3F3C)
      ..strokeWidth = size.height * .055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * .52, size.height * .62),
      Offset(size.width * .98, size.height * .56),
      pipePaint,
    );

    final stemPaint = Paint()
      ..color = AppColors.lime
      ..strokeWidth = size.width * .018
      ..strokeCap = StrokeCap.round;
    final stem = Path()
      ..moveTo(size.width * .43, size.height * .78)
      ..quadraticBezierTo(
        size.width * .47,
        size.height * .57,
        size.width * .43,
        size.height * .38,
      );
    canvas.drawPath(stem, stemPaint);
    _drawLeaf(
      canvas,
      size,
      Offset(size.width * .36, size.height * .52),
      -36,
      .32,
    );
    _drawLeaf(
      canvas,
      size,
      Offset(size.width * .52, size.height * .46),
      28,
      .28,
    );
    _drawLeaf(
      canvas,
      size,
      Offset(size.width * .39, size.height * .34),
      -18,
      .22,
    );

    final dropPaint = Paint()..color = const Color(0xFF70E4FF);
    final drop = Path()
      ..moveTo(size.width * .77, size.height * .63)
      ..cubicTo(
        size.width * .71,
        size.height * .71,
        size.width * .72,
        size.height * .79,
        size.width * .77,
        size.height * .81,
      )
      ..cubicTo(
        size.width * .83,
        size.height * .79,
        size.width * .84,
        size.height * .71,
        size.width * .77,
        size.height * .63,
      )
      ..close();
    canvas.drawPath(drop, dropPaint);
    canvas.drawPath(
      drop,
      Paint()
        ..color = Colors.white.withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawLeaf(
    Canvas canvas,
    Size size,
    Offset center,
    double angle,
    double scale,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle * math.pi / 180);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * scale,
      height: size.height * scale * .42,
    );
    final path = Path()
      ..moveTo(rect.left, 0)
      ..quadraticBezierTo(0, rect.top, rect.right, 0)
      ..quadraticBezierTo(0, rect.bottom, rect.left, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9BE25F), Color(0xFF188D3B)],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlantHeroPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _DeviceSearchPainter extends CustomPainter {
  const _DeviceSearchPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height * .5);
    final chipSize = side * .38;
    final chipRect = Rect.fromCenter(
      center: center,
      width: chipSize,
      height: chipSize,
    );
    final plantPaint = Paint()..color = AppColors.leaf;
    for (final direction in [-1, 1]) {
      final base = Offset(
        center.dx + direction * size.width * .32,
        center.dy + chipSize * .72,
      );
      canvas.drawLine(
        base,
        Offset(base.dx, base.dy - chipSize * .74),
        Paint()
          ..color = AppColors.leaf
          ..strokeWidth = side * .016
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            base.dx + direction * chipSize * .18,
            base.dy - chipSize * .48,
          ),
          width: chipSize * .45,
          height: chipSize * .22,
        ),
        plantPaint,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(chipRect, const Radius.circular(14)),
      Paint()
        ..color = isDark ? const Color(0xFF2A3028) : const Color(0xFF2E3F3A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(chipRect.deflate(10), const Radius.circular(8)),
      Paint()..color = AppColors.forest,
    );
    for (var i = 0; i < 8; i++) {
      final t = i / 7;
      canvas.drawCircle(
        Offset(chipRect.left - side * .04, chipRect.top + t * chipRect.height),
        side * .01,
        Paint()..color = AppColors.lime,
      );
      canvas.drawCircle(
        Offset(chipRect.right + side * .04, chipRect.top + t * chipRect.height),
        side * .01,
        Paint()..color = AppColors.lime,
      );
    }

    final wifiPaint = Paint()
      ..color = AppColors.leaf
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .02
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final radius = side * (.12 + i * .08);
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(center.dx, center.dy - chipSize * .62),
          radius: radius,
        ),
        math.pi * 1.18,
        math.pi * .64,
        false,
        wifiPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DeviceSearchPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _UserAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.width / 2,
      Paint()..color = const Color(0xFF84D9E6),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, size.height * .72),
        width: size.width * .62,
        height: size.height * .42,
      ),
      Paint()..color = AppColors.leaf,
    );
    canvas.drawCircle(
      Offset(center.dx, size.height * .38),
      size.width * .18,
      Paint()..color = const Color(0xFFFFC18A),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, size.height * .31),
        width: size.width * .42,
        height: size.height * .28,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF17201C)
        ..strokeWidth = size.width * .12
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
