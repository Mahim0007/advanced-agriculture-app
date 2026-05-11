import 'package:flutter_test/flutter_test.dart';
import 'package:smart_agri_app/data/farm_repository.dart';

void main() {
  test(
    'demo repository supports local irrigation and device actions',
    () async {
      final repository = DemoFarmRepository();
      final initial = await repository.watchFarm('test-farm').first;
      final initialMoisture = initial.metricById('soil_moisture_1').value;

      await repository.setAutoMode('test-farm', false);
      final manual = await repository.watchFarm('test-farm').first;
      expect(manual.irrigation.autoMode, isFalse);

      await repository.startIrrigation(
        'test-farm',
        const Duration(minutes: 20),
      );
      final irrigated = await repository.watchFarm('test-farm').first;
      expect(irrigated.irrigation.lastDurationMinutes, 20);
      expect(
        irrigated.metricById('soil_moisture_1').value,
        greaterThan(initialMoisture),
      );
      expect(irrigated.alerts.first.title, 'Irrigation Started');

      await repository.connectDevice('test-farm', 'Greenhouse Relay');
      final connected = await repository.watchFarm('test-farm').first;
      expect(connected.devices.first.name, 'Greenhouse Relay');
    },
  );
}
