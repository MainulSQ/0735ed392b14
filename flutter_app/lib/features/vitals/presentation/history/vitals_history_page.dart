// lib/features/vitals/presentation/history/vitals_history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/device_vitals_cubit.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/vitals_history_cubit.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/vitals_history_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/repositories/vitals_repository.dart';

enum SnackType { success, error, info, warning }

class VitalsHistoryPage extends StatefulWidget {
  const VitalsHistoryPage({super.key});

  @override
  State<VitalsHistoryPage> createState() => VitalsHistoryPageState();
}

class VitalsHistoryPageState extends State<VitalsHistoryPage> {
  int selectedLimit = VitalsRepository.defaultLimit;
  final int analyticsWindow = VitalsRepository.defaultAnalyticsWindow;

  String? deviceId;
  late final VitalsHistoryCubit historyCubit;

  @override
  void initState() {
    super.initState();
    historyCubit = VitalsHistoryCubit(context.read<VitalsRepository>());
    final deviceState = context.read<DeviceVitalsCubit>().state;
    if (deviceState is DeviceVitalsLoaded) {
      loadWithDeviceId(deviceState.vitals.deviceId);
    } else {
      context.read<DeviceVitalsCubit>().loadVitals();
    }
  }

  @override
  void dispose() {
    historyCubit.close();
    super.dispose();
  }

  void showSnackBar(BuildContext context, String message, SnackType type) {
    final Color accentColor = switch (type) {
      SnackType.success => Colors.green,
      SnackType.error => Colors.red,
      SnackType.warning => Colors.orange,
      SnackType.info => Colors.blue,
    };
    final IconData icon = switch (type) {
      SnackType.success => Icons.check_circle_outline,
      SnackType.error => Icons.error_outline,
      SnackType.warning => Icons.warning_amber_outlined,
      SnackType.info => Icons.info_outline,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.all(16),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accentColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  /// Loads the vitals history for the current device ID.
  void load() {
    final String? id = deviceId;
    if (id == null || id.isEmpty) {
      showSnackBar(
        context,
        'Device ID unavailable. Refresh device vitals.',
        SnackType.warning,
      );
      return;
    }
    historyCubit.loadVitals(
      deviceId: id,
      limit: selectedLimit,
      window: analyticsWindow,
    );
  }

  void loadWithDeviceId(String id) {
    if (id.isEmpty) {
      showSnackBar(
        context,
        'Device ID unavailable. Refresh device vitals.',
        SnackType.warning,
      );
      return;
    }
    deviceId = id;
    historyCubit.loadVitals(
      deviceId: id,
      limit: selectedLimit,
      window: analyticsWindow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return BlocProvider<VitalsHistoryCubit>.value(
      value: historyCubit,
      child: BlocListener<DeviceVitalsCubit, DeviceVitalsState>(
        listener: (context, state) {
          if (state is DeviceVitalsLoaded) {
            loadWithDeviceId(state.vitals.deviceId);
          }
          if (state is DeviceVitalsError) {
            showSnackBar(context, state.message, SnackType.error);
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Vital History'),
            leading: const Icon(Icons.history_rounded),
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
          ),
          body: BlocBuilder<VitalsHistoryCubit, VitalsHistoryState>(
            builder: (context, state) {
              final analytics = state is VitalsHistoryLoaded
                  ? state.analytics
                  : state is VitalsHistoryEmpty
                  ? state.analytics
                  : null;
              final int rollingWindow = analytics?.window ?? analyticsWindow;
              final bool hasAnalytics = analytics != null;

              String formatThermalValue(double value) {
                final bool isWhole = value % 1 == 0;
                return value.toStringAsFixed(isWhole ? 0 : 1);
              }

              String formatPercentValue(double value) {
                return value.toStringAsFixed(0);
              }

              final String thermalText = hasAnalytics
                  ? formatThermalValue(analytics.rollingThermalValue)
                  : '--';
              final String batteryText = hasAnalytics
                  ? '${formatPercentValue(analytics.rollingBatteryLevel)}%'
                  : '--';
              final String memoryText = hasAnalytics
                  ? '${formatPercentValue(analytics.rollingMemoryUsage)}%'
                  : '--';

              return RefreshIndicator(
                onRefresh: () async {
                  load();
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedLimit,
                          items: const [
                            DropdownMenuItem(
                              value: 25,
                              child: Text('Last 25 entries'),
                            ),
                            DropdownMenuItem(
                              value: 50,
                              child: Text('Last 50 entries'),
                            ),
                            DropdownMenuItem(
                              value: 100,
                              child: Text('Last 100 entries'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => selectedLimit = value);
                            load();
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Rolling Average card: bound to analytics endpoint.
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Colors.black, width: 1),
                      ),
                      elevation: 1,
                      color: Colors.white,
                      shadowColor: Colors.black12,
                      surfaceTintColor: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rolling Average (Last $rollingWindow readings)',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 1,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 1.5,
                                          spreadRadius: 0.5,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons
                                                  .local_fire_department_outlined,
                                              size: 16,
                                              color: colors.tertiary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Thermal',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          thermalText,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 1,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 1.5,
                                          spreadRadius: 0.5,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.battery_full,
                                              size: 16,
                                              color: colors.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Battery',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          batteryText,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 1,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 1.5,
                                          spreadRadius: 0.5,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.memory,
                                              size: 16,
                                              color: colors.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Memory',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          memoryText,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (state is VitalsHistoryLoading) ...[
                      const SizedBox(height: 32),
                      const Center(child: CircularProgressIndicator()),
                    ] else if (state is VitalsHistoryEmpty) ...[
                      const SizedBox(height: 32),
                      const Center(
                        child: Text('No data available for this device.'),
                      ),
                    ] else if (state is VitalsHistoryLoaded) ...[
                      ...state.items.map(
                        (vital) =>
                            VitalHistoryCard(vital: vital, colors: colors),
                      ),
                    ] else if (state is VitalsHistoryError) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: load,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton(
                          onPressed: load,
                          child: const Text('Load vitals'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class VitalHistoryCard extends StatelessWidget {
  final VitalEntity vital;
  final ColorScheme colors;

  const VitalHistoryCard({
    super.key,
    required this.vital,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final int thermalInt = vital.thermalValue.round();
    final int batteryInt = vital.batteryLevel.round();
    final int memoryInt = vital.memoryUsage.round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.black, width: 1),
        ),
        elevation: 1,
        color: Colors.white,
        shadowColor: Colors.black12,
        surfaceTintColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vital.deviceId,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTimestamp(vital.timestamp),
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MetricChip(
                    icon: Icons.local_fire_department_outlined,
                    iconColor: colors.tertiary,
                    label: '$thermalInt',
                    colors: colors,
                  ),
                  const SizedBox(width: 10),
                  MetricChip(
                    icon: Icons.battery_full,
                    iconColor: colors.primary,
                    label: '$batteryInt%',
                    colors: colors,
                  ),
                  const SizedBox(width: 10),
                  MetricChip(
                    icon: Icons.memory,
                    iconColor: colors.primary,
                    label: '$memoryInt%',
                    colors: colors,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatTimestamp(String rawTimestamp) {
    final DateTime? parsed = DateTime.tryParse(rawTimestamp);
    if (parsed == null) {
      return rawTimestamp;
    }
    final DateTime local = parsed.toLocal();
    final DateTime now = DateTime.now();
    final Duration diff = now.difference(local);

    if (!diff.isNegative) {
      if (diff.inSeconds < 60) {
        return 'moments ago';
      }
      if (diff.inMinutes < 60) {
        final int minutes = diff.inMinutes;
        return minutes == 1 ? '1 min ago' : '$minutes mins ago';
      }
      if (diff.inHours < 24) {
        final int hours = diff.inHours;
        return hours == 1 ? '1 hour ago' : '$hours hours ago';
      }
      if (diff.inDays < 7) {
        final int days = diff.inDays;
        return days == 1 ? '1 day ago' : '$days days ago';
      }
    }

    // Example: 2024-06-10 14:23
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

class MetricChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final ColorScheme colors;

  const MetricChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 1.5,
            spreadRadius: 0.5,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          Text(label),
        ],
      ),
    );
  }
}
