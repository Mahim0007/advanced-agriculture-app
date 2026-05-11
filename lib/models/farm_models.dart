import 'package:flutter/material.dart';

enum MetricStatus { optimal, normal, warning, critical }

enum AlertLevel { info, warning, critical, success }

enum TrendDirection { up, down, stable }

class SensorMetric {
  const SensorMetric({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.statusText,
    required this.status,
    required this.icon,
    required this.accent,
    required this.history,
    this.trend = TrendDirection.stable,
  });

  final String id;
  final String name;
  final double value;
  final String unit;
  final String statusText;
  final MetricStatus status;
  final IconData icon;
  final Color accent;
  final List<double> history;
  final TrendDirection trend;

  String get formattedValue {
    if (value == value.roundToDouble()) {
      return '${value.toInt()}$unit';
    }
    return '${value.toStringAsFixed(1)}$unit';
  }

  SensorMetric copyWith({
    double? value,
    String? statusText,
    MetricStatus? status,
    List<double>? history,
    TrendDirection? trend,
  }) {
    return SensorMetric(
      id: id,
      name: name,
      value: value ?? this.value,
      unit: unit,
      statusText: statusText ?? this.statusText,
      status: status ?? this.status,
      icon: icon,
      accent: accent,
      history: history ?? this.history,
      trend: trend ?? this.trend,
    );
  }
}

class WeatherSummary {
  const WeatherSummary({
    required this.temperature,
    required this.humidity,
    required this.condition,
  });

  final double temperature;
  final int humidity;
  final String condition;
}

class IrrigationState {
  const IrrigationState({
    required this.autoMode,
    required this.systemActive,
    required this.nextIrrigation,
    required this.lastDurationMinutes,
    required this.logs,
  });

  final bool autoMode;
  final bool systemActive;
  final DateTime nextIrrigation;
  final int lastDurationMinutes;
  final List<IrrigationLog> logs;

  IrrigationState copyWith({
    bool? autoMode,
    bool? systemActive,
    DateTime? nextIrrigation,
    int? lastDurationMinutes,
    List<IrrigationLog>? logs,
  }) {
    return IrrigationState(
      autoMode: autoMode ?? this.autoMode,
      systemActive: systemActive ?? this.systemActive,
      nextIrrigation: nextIrrigation ?? this.nextIrrigation,
      lastDurationMinutes: lastDurationMinutes ?? this.lastDurationMinutes,
      logs: logs ?? this.logs,
    );
  }
}

class IrrigationLog {
  const IrrigationLog({
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final String title;
  final String subtitle;
  final DateTime time;
}

class AlertItem {
  const AlertItem({
    required this.title,
    required this.message,
    required this.level,
    required this.time,
  });

  final String title;
  final String message;
  final AlertLevel level;
  final DateTime time;
}

class Recommendation {
  const Recommendation({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;
}

class ConnectedDevice {
  const ConnectedDevice({
    required this.name,
    required this.status,
    required this.lastSeen,
  });

  final String name;
  final String status;
  final DateTime lastSeen;
}

class ProfileInfo {
  const ProfileInfo({
    required this.name,
    required this.phone,
    required this.plan,
  });

  final String name;
  final String phone;
  final String plan;
}

class FarmSnapshot {
  const FarmSnapshot({
    required this.lastUpdated,
    required this.weather,
    required this.metrics,
    required this.irrigation,
    required this.alerts,
    required this.recommendations,
    required this.devices,
    required this.profile,
  });

  final DateTime lastUpdated;
  final WeatherSummary weather;
  final List<SensorMetric> metrics;
  final IrrigationState irrigation;
  final List<AlertItem> alerts;
  final List<Recommendation> recommendations;
  final List<ConnectedDevice> devices;
  final ProfileInfo profile;

  SensorMetric metricById(String id) {
    return metrics.firstWhere((metric) => metric.id == id);
  }

  FarmSnapshot copyWith({
    DateTime? lastUpdated,
    WeatherSummary? weather,
    List<SensorMetric>? metrics,
    IrrigationState? irrigation,
    List<AlertItem>? alerts,
    List<Recommendation>? recommendations,
    List<ConnectedDevice>? devices,
    ProfileInfo? profile,
  }) {
    return FarmSnapshot(
      lastUpdated: lastUpdated ?? this.lastUpdated,
      weather: weather ?? this.weather,
      metrics: metrics ?? this.metrics,
      irrigation: irrigation ?? this.irrigation,
      alerts: alerts ?? this.alerts,
      recommendations: recommendations ?? this.recommendations,
      devices: devices ?? this.devices,
      profile: profile ?? this.profile,
    );
  }

  static FarmSnapshot demo() {
    final now = DateTime(2026, 5, 11, 8, 30);
    return FarmSnapshot(
      lastUpdated: now,
      weather: const WeatherSummary(
        temperature: 28,
        humidity: 65,
        condition: 'Partly Cloudy',
      ),
      metrics: const [
        SensorMetric(
          id: 'soil_moisture_1',
          name: 'Soil Moisture 1',
          value: 42,
          unit: '%',
          statusText: 'Optimal',
          status: MetricStatus.optimal,
          icon: Icons.water_drop,
          accent: Color(0xFF13A8D8),
          history: [31, 55, 64, 72, 58, 39, 52, 77, 48, 36, 44, 61, 57],
          trend: TrendDirection.up,
        ),
        SensorMetric(
          id: 'soil_moisture_2',
          name: 'Soil Moisture 2',
          value: 38,
          unit: '%',
          statusText: 'Slightly Dry',
          status: MetricStatus.warning,
          icon: Icons.water_drop,
          accent: Color(0xFFFF8A1D),
          history: [35, 41, 37, 53, 47, 39, 58, 45, 52, 42, 55, 49, 62],
          trend: TrendDirection.down,
        ),
        SensorMetric(
          id: 'soil_ph',
          name: 'Soil pH',
          value: 6.4,
          unit: '',
          statusText: 'Optimal',
          status: MetricStatus.optimal,
          icon: Icons.eco,
          accent: Color(0xFF21B05B),
          history: [6.1, 6.2, 6.5, 6.4, 6.3, 6.6, 6.2, 6.5, 6.4, 6.7, 6.3, 6.4],
        ),
        SensorMetric(
          id: 'soil_temperature',
          name: 'Soil Temperature',
          value: 26.7,
          unit: '°C',
          statusText: 'Normal',
          status: MetricStatus.normal,
          icon: Icons.device_thermostat,
          accent: Color(0xFF24B8A8),
          history: [24, 25, 26, 26.5, 27, 26.7, 26.1, 26.6, 27.2, 26.4, 26.8],
        ),
        SensorMetric(
          id: 'air_temperature',
          name: 'Air Temperature',
          value: 28.2,
          unit: '°C',
          statusText: 'Normal',
          status: MetricStatus.normal,
          icon: Icons.thermostat,
          accent: Color(0xFF20B4C7),
          history: [25, 26, 27, 29, 28, 27, 29.5, 28.2, 27.7, 28.8, 28.2],
        ),
        SensorMetric(
          id: 'air_humidity',
          name: 'Air Humidity',
          value: 65,
          unit: '%',
          statusText: 'Normal',
          status: MetricStatus.normal,
          icon: Icons.water,
          accent: Color(0xFF1E9ED0),
          history: [61, 62, 63, 64, 65, 66, 64, 67, 65, 63, 65],
        ),
      ],
      irrigation: IrrigationState(
        autoMode: true,
        systemActive: true,
        nextIrrigation: DateTime(2026, 5, 11, 18),
        lastDurationMinutes: 10,
        logs: [
          IrrigationLog(
            title: 'Irrigation Started',
            subtitle: 'Zone 1 watered automatically',
            time: DateTime(2026, 5, 10, 18),
          ),
          IrrigationLog(
            title: 'Manual Irrigation',
            subtitle: 'Garden bed watered for 10 min',
            time: DateTime(2026, 5, 10, 8, 15),
          ),
        ],
      ),
      alerts: [
        AlertItem(
          title: 'Low Soil Moisture',
          message: 'Zone 2 moisture is below threshold (30%)',
          level: AlertLevel.warning,
          time: DateTime(2026, 5, 11, 8, 20),
        ),
        AlertItem(
          title: 'Soil pH Alert',
          message: 'Soil pH is outside optimal range (6.0 - 7.0)',
          level: AlertLevel.critical,
          time: DateTime(2026, 5, 1, 8, 10),
        ),
        AlertItem(
          title: 'Irrigation Started',
          message: 'Irrigation started automatically Zone 1',
          level: AlertLevel.info,
          time: DateTime(2026, 5, 1, 6),
        ),
        AlertItem(
          title: 'System Online',
          message: 'All systems are working normally',
          level: AlertLevel.success,
          time: DateTime(2026, 5, 1, 5, 45),
        ),
      ],
      recommendations: const [
        Recommendation(
          title: 'Increase irrigation frequency',
          message: 'Low moisture trend detected in hot weather',
          icon: Icons.water_drop_outlined,
        ),
        Recommendation(
          title: 'Maintain soil pH between 6.0 - 7.0',
          message: 'Best range for nutrient absorption',
          icon: Icons.science_outlined,
        ),
        Recommendation(
          title: 'Add organic compost',
          message: 'Improves soil health and retention',
          icon: Icons.compost_outlined,
        ),
      ],
      devices: [
        ConnectedDevice(
          name: 'ESP32 Controller',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(
          name: 'Soil Moisture Sensor 1',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(
          name: 'Soil Moisture Sensor 2',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(
          name: 'Soil pH Sensor',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(
          name: 'DS18B20 (Soil Temp)',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(
          name: 'DHT22 (Air Temp & Humidity)',
          status: 'Online',
          lastSeen: now,
        ),
        ConnectedDevice(name: 'Relay Module', status: 'Online', lastSeen: now),
      ],
      profile: const ProfileInfo(
        name: 'Sheikh Mahim',
        phone: '0112410382',
        plan: 'Premium User',
      ),
    );
  }
}
