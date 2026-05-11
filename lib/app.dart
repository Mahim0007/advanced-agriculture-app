import 'dart:async';

import 'package:flutter/material.dart';

import 'core/app_controller.dart';
import 'core/app_theme.dart';
import 'data/farm_repository.dart';
import 'models/farm_models.dart';
import 'screens/app_screens.dart';
import 'screens/auth_screens.dart';
import 'widgets/app_navigation.dart';

class SmartPlantApp extends StatefulWidget {
  const SmartPlantApp({
    required this.repository,
    required this.firebaseEnabled,
    super.key,
  });

  final FarmRepository repository;
  final bool firebaseEnabled;

  @override
  State<SmartPlantApp> createState() => _SmartPlantAppState();
}

class _SmartPlantAppState extends State<SmartPlantApp> {
  late final AppController _controller = AppController(
    repository: widget.repository,
    firebaseEnabled: widget.firebaseEnabled,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Smart Plant',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _controller.themeMode,
            home: const _LaunchFlow(),
          );
        },
      ),
    );
  }
}

class _LaunchFlow extends StatefulWidget {
  const _LaunchFlow();

  @override
  State<_LaunchFlow> createState() => _LaunchFlowState();
}

class _LaunchFlowState extends State<_LaunchFlow> {
  bool _showSplash = true;
  bool _loggedIn = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    if (_showSplash) {
      return const SplashScreen();
    }
    if (!_loggedIn) {
      return LoginScreen(
        firebaseEnabled: controller.firebaseEnabled,
        onLogin: () => setState(() => _loggedIn = true),
      );
    }
    return const AppShell();
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  PlantPage _page = PlantPage.dashboard;
  late final Stream<FarmSnapshot> _farmStream;

  @override
  void initState() {
    super.initState();
    final controller = context
        .getInheritedWidgetOfExactType<AppScope>()!
        .notifier!;
    _farmStream = controller.repository.watchFarm(controller.farmId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return StreamBuilder<FarmSnapshot>(
      stream: _farmStream,
      initialData: FarmSnapshot.demo(),
      builder: (context, snapshot) {
        final farm = snapshot.data ?? FarmSnapshot.demo();
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            if (isDesktop) {
              return Scaffold(
                body: Row(
                  children: [
                    DesktopNavigationRail(
                      currentPage: _page,
                      onNavigate: _navigate,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          AppTopBar(
                            title: _page.title,
                            page: _page,
                            onNavigate: _navigate,
                            canPop: _page != PlantPage.dashboard,
                            onBack: _goHome,
                          ),
                          Expanded(
                            child: ColoredBox(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              child: _pageBody(farm, controller),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return Scaffold(
              backgroundColor: AppColors.forest,
              body: Column(
                children: [
                  AppTopBar(
                    title: _page.title,
                    page: _page,
                    onNavigate: _navigate,
                    canPop: _page != PlantPage.dashboard,
                    onBack: _goHome,
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: _pageBody(farm, controller),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: GlassBottomNav(
                currentPage: _page,
                onNavigate: _navigate,
              ),
            );
          },
        );
      },
    );
  }

  Widget _pageBody(FarmSnapshot snapshot, AppController controller) {
    return switch (_page) {
      PlantPage.dashboard => DashboardScreen(
        snapshot: snapshot,
        onNavigate: _navigate,
        onStartIrrigation: _startIrrigation,
      ),
      PlantPage.sensors => SensorsScreen(snapshot: snapshot),
      PlantPage.analytics => AnalyticsScreen(snapshot: snapshot),
      PlantPage.irrigation => IrrigationScreen(
        snapshot: snapshot,
        onStartIrrigation: _startIrrigation,
        onAutoModeChanged: (enabled) =>
            controller.repository.setAutoMode(controller.farmId, enabled),
      ),
      PlantPage.alerts => AlertsScreen(snapshot: snapshot),
      PlantPage.recommendations => RecommendationsScreen(snapshot: snapshot),
      PlantPage.deviceStatus => DeviceStatusScreen(snapshot: snapshot),
      PlantPage.settings => SettingsScreen(snapshot: snapshot),
      PlantPage.profile => ProfileScreen(snapshot: snapshot),
      PlantPage.addDevice => AddDeviceScreen(
        onConnectDevice: (deviceName) =>
            controller.repository.connectDevice(controller.farmId, deviceName),
      ),
    };
  }

  Future<void> _startIrrigation(Duration duration) {
    final controller = AppScope.of(context);
    return controller.repository.startIrrigation(controller.farmId, duration);
  }

  void _navigate(PlantPage page) {
    setState(() => _page = page);
  }

  void _goHome() {
    setState(() => _page = PlantPage.dashboard);
  }
}
