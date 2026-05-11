import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/farm_models.dart';

abstract class FarmRepository {
  bool get isRemote;

  Stream<FarmSnapshot> watchFarm(String farmId);

  Future<void> setAutoMode(String farmId, bool enabled);

  Future<void> startIrrigation(String farmId, Duration duration);

  Future<void> connectDevice(String farmId, String deviceName);
}

class DemoFarmRepository implements FarmRepository {
  DemoFarmRepository() : _snapshot = FarmSnapshot.demo();

  final StreamController<FarmSnapshot> _controller =
      StreamController<FarmSnapshot>.broadcast();

  FarmSnapshot _snapshot;

  @override
  bool get isRemote => false;

  @override
  Stream<FarmSnapshot> watchFarm(String farmId) async* {
    yield _snapshot;
    yield* _controller.stream;
  }

  @override
  Future<void> setAutoMode(String farmId, bool enabled) async {
    _snapshot = _snapshot.copyWith(
      irrigation: _snapshot.irrigation.copyWith(autoMode: enabled),
      lastUpdated: DateTime.now(),
    );
    _controller.add(_snapshot);
  }

  @override
  Future<void> startIrrigation(String farmId, Duration duration) async {
    final now = DateTime.now();
    final updatedMetrics = _snapshot.metrics.map((metric) {
      if (!metric.id.startsWith('soil_moisture')) {
        return metric;
      }
      final updatedValue = (metric.value + 4).clamp(0, 100).toDouble();
      return metric.copyWith(
        value: updatedValue,
        statusText: updatedValue >= 40 ? 'Optimal' : 'Slightly Dry',
        status: updatedValue >= 40
            ? MetricStatus.optimal
            : MetricStatus.warning,
        history: [...metric.history.skip(1), updatedValue],
        trend: TrendDirection.up,
      );
    }).toList();

    _snapshot = _snapshot.copyWith(
      lastUpdated: now,
      metrics: updatedMetrics,
      irrigation: _snapshot.irrigation.copyWith(
        systemActive: true,
        lastDurationMinutes: duration.inMinutes,
        logs: [
          IrrigationLog(
            title: 'Manual Irrigation',
            subtitle: 'Garden bed watered for ${duration.inMinutes} min',
            time: now,
          ),
          ..._snapshot.irrigation.logs,
        ],
      ),
      alerts: [
        AlertItem(
          title: 'Irrigation Started',
          message:
              'Manual irrigation started for ${duration.inMinutes} minutes',
          level: AlertLevel.info,
          time: now,
        ),
        ..._snapshot.alerts,
      ],
    );
    _controller.add(_snapshot);
  }

  @override
  Future<void> connectDevice(String farmId, String deviceName) async {
    final now = DateTime.now();
    _snapshot = _snapshot.copyWith(
      lastUpdated: now,
      devices: [
        ConnectedDevice(name: deviceName, status: 'Online', lastSeen: now),
        ..._snapshot.devices,
      ],
    );
    _controller.add(_snapshot);
  }
}

class FirestoreFarmRepository implements FarmRepository {
  const FirestoreFarmRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  bool get isRemote => true;

  DocumentReference<Map<String, dynamic>> _farmRef(String farmId) {
    return _firestore.collection('farms').doc(farmId);
  }

  @override
  Stream<FarmSnapshot> watchFarm(String farmId) {
    return _farmRef(farmId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null || data.isEmpty) {
        return FarmSnapshot.demo();
      }
      return _snapshotFromMap(data);
    });
  }

  @override
  Future<void> setAutoMode(String farmId, bool enabled) async {
    await _farmRef(farmId).set({
      'irrigation': {'autoMode': enabled},
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> startIrrigation(String farmId, Duration duration) async {
    final farmRef = _farmRef(farmId);
    final now = Timestamp.now();
    await _firestore.runTransaction((transaction) async {
      transaction.set(farmRef, {
        'irrigation': {
          'systemActive': true,
          'lastDurationMinutes': duration.inMinutes,
          'logs': FieldValue.arrayUnion([
            {
              'title': 'Manual Irrigation',
              'subtitle': 'Garden bed watered for ${duration.inMinutes} min',
              'time': now,
            },
          ]),
        },
        'alerts': FieldValue.arrayUnion([
          {
            'title': 'Irrigation Started',
            'message':
                'Manual irrigation started for ${duration.inMinutes} minutes',
            'level': 'info',
            'time': now,
          },
        ]),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      transaction.set(farmRef.collection('irrigationLogs').doc(), {
        'title': 'Manual Irrigation',
        'subtitle': 'Garden bed watered for ${duration.inMinutes} min',
        'time': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> connectDevice(String farmId, String deviceName) async {
    final farmRef = _farmRef(farmId);
    final device = {
      'name': deviceName,
      'status': 'Online',
      'lastSeen': Timestamp.now(),
    };
    final batch = _firestore.batch();
    batch.set(farmRef, {
      'devices': FieldValue.arrayUnion([device]),
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(farmRef.collection('devices').doc(), device);
    await batch.commit();
  }

  FarmSnapshot _snapshotFromMap(Map<String, dynamic> data) {
    final demo = FarmSnapshot.demo();
    final metricsData = data['metrics'];
    final irrigationData = data['irrigation'];
    final weatherData = data['weather'];
    final profileData = data['profile'];
    final logs = irrigationData is Map<String, dynamic>
        ? _mapsFrom(irrigationData['logs']).map(_irrigationLogFromMap).toList()
        : demo.irrigation.logs;

    return demo.copyWith(
      lastUpdated: _date(data['lastUpdated']) ?? demo.lastUpdated,
      weather: weatherData is Map<String, dynamic>
          ? WeatherSummary(
              temperature:
                  _double(weatherData['temperature']) ??
                  demo.weather.temperature,
              humidity: _int(weatherData['humidity']) ?? demo.weather.humidity,
              condition:
                  weatherData['condition']?.toString() ??
                  demo.weather.condition,
            )
          : demo.weather,
      metrics: metricsData is List
          ? _mapsFrom(metricsData).map(_metricFromMap).toList(growable: false)
          : demo.metrics,
      irrigation: irrigationData is Map<String, dynamic>
          ? demo.irrigation.copyWith(
              autoMode: irrigationData['autoMode'] == true,
              systemActive: irrigationData['systemActive'] != false,
              lastDurationMinutes:
                  _int(irrigationData['lastDurationMinutes']) ??
                  demo.irrigation.lastDurationMinutes,
              nextIrrigation:
                  _date(irrigationData['nextIrrigation']) ??
                  demo.irrigation.nextIrrigation,
              logs: logs.isEmpty ? demo.irrigation.logs : logs,
            )
          : demo.irrigation,
      alerts: _mapsFrom(data['alerts']).map(_alertFromMap).toList().isEmpty
          ? demo.alerts
          : _mapsFrom(data['alerts']).map(_alertFromMap).toList(),
      recommendations:
          _mapsFrom(
            data['recommendations'],
          ).map(_recommendationFromMap).toList().isEmpty
          ? demo.recommendations
          : _mapsFrom(
              data['recommendations'],
            ).map(_recommendationFromMap).toList(),
      devices: _mapsFrom(data['devices']).map(_deviceFromMap).toList().isEmpty
          ? demo.devices
          : _mapsFrom(data['devices']).map(_deviceFromMap).toList(),
      profile: profileData is Map<String, dynamic>
          ? ProfileInfo(
              name: profileData['name']?.toString() ?? demo.profile.name,
              phone: profileData['phone']?.toString() ?? demo.profile.phone,
              plan: profileData['plan']?.toString() ?? demo.profile.plan,
            )
          : demo.profile,
    );
  }

  Iterable<Map<String, dynamic>> _mapsFrom(Object? value) sync* {
    if (value is! List) {
      return;
    }
    for (final item in value) {
      if (item is Map) {
        yield item.map((key, value) => MapEntry(key.toString(), value));
      }
    }
  }

  SensorMetric _metricFromMap(Map<String, dynamic> data) {
    final demoMetric = FarmSnapshot.demo().metrics.firstWhere(
      (metric) => metric.id == data['id'],
      orElse: () => FarmSnapshot.demo().metrics.first,
    );
    final status = _metricStatus(data['status']?.toString());
    final value = _double(data['value']) ?? demoMetric.value;
    return demoMetric.copyWith(
      value: value,
      statusText: data['statusText']?.toString() ?? demoMetric.statusText,
      status: status,
      history: (data['history'] is List)
          ? (data['history'] as List)
                .map(_double)
                .whereType<double>()
                .toList(growable: false)
          : demoMetric.history,
    );
  }

  MetricStatus _metricStatus(String? value) {
    return switch (value) {
      'critical' => MetricStatus.critical,
      'warning' => MetricStatus.warning,
      'normal' => MetricStatus.normal,
      'optimal' => MetricStatus.optimal,
      _ => MetricStatus.normal,
    };
  }

  IrrigationLog _irrigationLogFromMap(Map<String, dynamic> data) {
    return IrrigationLog(
      title: data['title']?.toString() ?? 'Irrigation',
      subtitle: data['subtitle']?.toString() ?? 'Watering completed',
      time: _date(data['time']) ?? DateTime.now(),
    );
  }

  AlertItem _alertFromMap(Map<String, dynamic> data) {
    return AlertItem(
      title: data['title']?.toString() ?? 'System Alert',
      message: data['message']?.toString() ?? 'Review system status',
      level: _alertLevel(data['level']?.toString()),
      time: _date(data['time']) ?? DateTime.now(),
    );
  }

  Recommendation _recommendationFromMap(Map<String, dynamic> data) {
    return Recommendation(
      title: data['title']?.toString() ?? 'Review plant care',
      message: data['message']?.toString() ?? 'A new recommendation is ready',
      icon: switch (data['icon']?.toString()) {
        'ph' => Icons.science_outlined,
        'compost' => Icons.compost_outlined,
        'water' => Icons.water_drop_outlined,
        _ => Icons.tips_and_updates_outlined,
      },
    );
  }

  ConnectedDevice _deviceFromMap(Map<String, dynamic> data) {
    return ConnectedDevice(
      name: data['name']?.toString() ?? 'Device',
      status: data['status']?.toString() ?? 'Online',
      lastSeen: _date(data['lastSeen']) ?? DateTime.now(),
    );
  }

  AlertLevel _alertLevel(String? value) {
    return switch (value) {
      'critical' => AlertLevel.critical,
      'warning' => AlertLevel.warning,
      'success' => AlertLevel.success,
      'info' => AlertLevel.info,
      _ => AlertLevel.info,
    };
  }

  DateTime? _date(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  double? _double(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  int? _int(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}
