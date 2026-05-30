import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cattle_data.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/sensor_card.dart';
import '../widgets/status_banner.dart';
import '../widgets/activity_indicator.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isConnected = false;
  DateTime _lastUpdate = DateTime.now();

  // History for mini chart
  final List<int> _heartRateHistory = [];
  final List<int> _tempHistory = [];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _updateHistory(CattleData data) {
    _heartRateHistory.add(data.heartRate);
    _tempHistory.add(data.bodyTemperature);
    if (_heartRateHistory.length > 20) _heartRateHistory.removeAt(0);
    if (_tempHistory.length > 20) _tempHistory.removeAt(0);
    _lastUpdate = DateTime.now();
    _isConnected = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: StreamBuilder<CattleData>(
            stream: FirebaseService.getCattleDataStream(),
            builder: (context, snapshot) {
              final data = snapshot.data ?? CattleData();

              if (snapshot.hasData && snapshot.data != null) {
                _updateHistory(data);
              }

              if (snapshot.hasError) {
                _isConnected = false;
              }

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // App Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.pets_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'U-SENSE CHMS',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                                Text(
                                  'Cattle Health Monitoring System',
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              // Refresh
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Status Banner
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: StatusBanner(
                        isHealthy: data.isHealthy,
                        isConnected: _isConnected,
                      ),
                    ),
                  ),

                  // Node Info
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.router_rounded,
                            color: AppTheme.accentTeal,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Node 1',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppTheme.accentTeal),
                          ),
                          const Spacer(),
                          Text(
                            'Last update: ${DateFormat('HH:mm:ss').format(_lastUpdate)}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Section Title - Vital Signs
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Text(
                        'VITAL SIGNS',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
                                  letterSpacing: 2,
                                  color: AppTheme.textMuted,
                                ),
                      ),
                    ),
                  ),

                  // Vital Signs Grid
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                      ),
                      delegate: SliverChildListDelegate([
                        SensorCard(
                          title: 'HEART RATE',
                          value: '${data.heartRate}',
                          unit: 'BPM',
                          icon: Icons.favorite_rounded,
                          iconColor: AppTheme.accentRed,
                          isAlert: data.heartRate <= 55 && data.heartRate > 0,
                          subtitle: data.isBodyContactActive
                              ? 'Sensor active'
                              : 'No contact',
                        ),
                        SensorCard(
                          title: 'BODY TEMP',
                          value: '${data.bodyTemperature}',
                          unit: '°C',
                          icon: Icons.thermostat_rounded,
                          iconColor: AppTheme.accentOrange,
                          isAlert: data.bodyTemperature > 39,
                        ),
                        SensorCard(
                          title: 'ENV. TEMP',
                          value: '${data.environmentTemperature}',
                          unit: '°C',
                          icon: Icons.wb_sunny_rounded,
                          iconColor: AppTheme.accentBlue,
                          isAlert: data.environmentTemperature > 37,
                        ),
                        SensorCard(
                          title: 'HUMIDITY',
                          value: '${data.humidity}',
                          unit: '%',
                          icon: Icons.water_drop_rounded,
                          iconColor: AppTheme.accentTeal,
                        ),
                      ]),
                    ),
                  ),

                  // Section Title - Safety
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Text(
                        'SAFETY & ENVIRONMENT',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
                                  letterSpacing: 2,
                                  color: AppTheme.textMuted,
                                ),
                      ),
                    ),
                  ),

                  // Gas Detection Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GlassCard(
                        gradient: data.isGasDetected
                            ? AppTheme.dangerGradient
                            : null,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: data.isGasDetected
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : AppTheme.accentGreen
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                data.isGasDetected
                                    ? Icons.warning_amber_rounded
                                    : Icons.cloud_done_rounded,
                                color: data.isGasDetected
                                    ? Colors.white
                                    : AppTheme.accentGreen,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Gas Detection (MQ135)',
                                    style: TextStyle(
                                      color: data.isGasDetected
                                          ? Colors.white
                                          : AppTheme.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data.isGasDetected
                                        ? '⚠ Dangerous gas detected!'
                                        : '✓ Air quality normal',
                                    style: TextStyle(
                                      color: data.isGasDetected
                                          ? Colors.white
                                              .withValues(alpha: 0.85)
                                          : AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: data.isGasDetected
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : AppTheme.accentGreen
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                data.isGasDetected ? 'DANGER' : 'SAFE',
                                style: TextStyle(
                                  color: data.isGasDetected
                                      ? Colors.white
                                      : AppTheme.accentGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Body Contact Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: GlassCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: data.isBodyContactActive
                                    ? AppTheme.accentGreen
                                        .withValues(alpha: 0.15)
                                    : AppTheme.accentOrange
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                data.isBodyContactActive
                                    ? Icons.link_rounded
                                    : Icons.link_off_rounded,
                                color: data.isBodyContactActive
                                    ? AppTheme.accentGreen
                                    : AppTheme.accentOrange,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Body Contact Sensor',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data.isBodyContactActive
                                        ? 'Sensor attached to cattle'
                                        : 'Sensor not in contact',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: data.isBodyContactActive
                                    ? AppTheme.accentGreen
                                        .withValues(alpha: 0.15)
                                    : AppTheme.accentOrange
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                data.isBodyContactActive
                                    ? 'ACTIVE'
                                    : 'DETACHED',
                                style: TextStyle(
                                  color: data.isBodyContactActive
                                      ? AppTheme.accentGreen
                                      : AppTheme.accentOrange,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Section Title - Activity
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Text(
                        'ACTIVITY & MOTION',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
                                  letterSpacing: 2,
                                  color: AppTheme.textMuted,
                                ),
                      ),
                    ),
                  ),

                  // Activity Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ActivityIndicator(
                        activity: data.imuActivity,
                        isGrazing: data.isGrazing,
                        isStanding: data.isStanding,
                        hasLooseEar: data.hasLooseEar,
                        isSensorOk: data.isSensorOrientationOk,
                      ),
                    ),
                  ),

                  // Heart Rate Mini Chart
                  if (_heartRateHistory.length > 2)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Text(
                          'HEART RATE TREND',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    letterSpacing: 2,
                                    color: AppTheme.textMuted,
                                  ),
                        ),
                      ),
                    ),
                  if (_heartRateHistory.length > 2)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GlassCard(
                          height: 120,
                          child: CustomPaint(
                            size: const Size(double.infinity, 88),
                            painter: _MiniChartPainter(
                              data: _heartRateHistory
                                  .map((e) => e.toDouble())
                                  .toList(),
                              lineColor: AppTheme.accentRed,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Bottom padding
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 40),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;

  _MiniChartPainter({required this.data, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final maxVal =
        data.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);
    final minVal = data.reduce((a, b) => a < b ? a : b);
    final range = (maxVal - minVal).clamp(1.0, double.infinity);

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.3),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - minVal) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw last point dot
    if (data.isNotEmpty) {
      final lastX = size.width;
      final lastY =
          size.height - ((data.last - minVal) / range) * size.height;
      canvas.drawCircle(
        Offset(lastX, lastY),
        4,
        Paint()..color = lineColor,
      );
      canvas.drawCircle(
        Offset(lastX, lastY),
        6,
        Paint()
          ..color = lineColor.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
