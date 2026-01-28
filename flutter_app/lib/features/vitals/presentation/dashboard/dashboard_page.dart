import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../domain/entities/vital_entity.dart';
import '../bloc/device_vitals_cubit.dart';
import '../bloc/vitals_submit_cubit.dart';

enum SnackType { success, error, info, warning }

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  String? lastSyncedTimestamp;
  bool hasPendingQueue = false;

  @override
  void initState() {
    super.initState();
    context.read<DeviceVitalsCubit>().loadVitals();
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
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  String thermalLabelFor(int thermalValue) {
    switch (thermalValue) {
      case 0:
        return 'None';
      case 1:
        return 'Light';
      case 2:
        return 'Moderate';
      case 3:
        return 'Severe';
      default:
        return 'Unknown';
    }
  }

  String formatTimeLabel(String rawTimestamp) {
    final DateTime? parsed = DateTime.tryParse(rawTimestamp);
    if (parsed == null) {
      return '--';
    }
    final DateTime local = parsed.toLocal();
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Device Vital Monitor'),
        leading: const Icon(Icons.monitor_heart_outlined),
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
      ),
      body: BlocConsumer<DeviceVitalsCubit, DeviceVitalsState>(
        listener: (context, state) {
          if (state is DeviceVitalsError) {
            showSnackBar(context, state.message, SnackType.error);
          }
        },
        builder: (context, state) {
          final bool isLoading = state is DeviceVitalsLoading;
          final bool hasVitals = state is DeviceVitalsLoaded;
          final vitals = hasVitals
              ? (state as DeviceVitalsLoaded).vitals
              : null;

          final int thermalLevel = vitals?.thermalValue ?? 0;
          final String thermalLabel = thermalLabelFor(thermalLevel);
          final double batteryPercent = (vitals?.batteryLevel ?? 0) / 100.0;
          final double memoryPercent = (vitals?.memoryUsage ?? 0) / 100.0;
          final String deviceIdLabel = vitals?.deviceId ?? '--';
          final String timeLabel = vitals == null
              ? '--'
              : formatTimeLabel(vitals.timestamp);
          final String lastSyncedLabel = lastSyncedTimestamp == null
              ? '--'
              : formatTimeLabel(lastSyncedTimestamp!);
          final double thermalPercent = thermalLevel / 3.0;
          final Color thermalColor = thermalLevel >= 3
              ? Colors.red
              : thermalLevel == 2
              ? Colors.orange
              : thermalLevel == 1
              ? Colors.amber
              : Colors.green;
          final Color batteryColor = batteryPercent < 0.2
              ? Colors.red
              : batteryPercent < 0.5
              ? Colors.orange
              : Colors.green;
          final Color memoryColor = memoryPercent > 0.8
              ? Colors.red
              : memoryPercent > 0.6
              ? Colors.orange
              : Colors.green;
          final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
          final Color syncColor = hasPendingQueue ? Colors.red : Colors.green;
          final ButtonStyle syncButtonStyle = ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: syncColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
          Widget shadowCard({required Widget child, double radius = 20}) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
              ),
              child: child,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await context.read<DeviceVitalsCubit>().refreshVitals();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (isLoading) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(deviceIdLabel),
                      backgroundColor: Colors.white,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Last updated: $timeLabel',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          'Last synced: $lastSyncedLabel',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                shadowCard(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Colors.black, width: 1),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thermal State',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          LinearPercentIndicator(
                            lineHeight: 10,
                            percent: thermalPercent.clamp(0, 1).toDouble(),
                            backgroundColor: colors.surfaceContainerHighest,
                            progressColor: thermalColor,
                            barRadius: const Radius.circular(10),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: _MetricTile(
                              icon: Icons.local_fire_department_outlined,
                              iconColor: thermalColor,
                              label: thermalLabel,
                              value: '$thermalLevel',
                              colors: colors,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                shadowCard(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Colors.black, width: 1),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Battery Status',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          LinearPercentIndicator(
                            lineHeight: 12,
                            percent: batteryPercent.clamp(0, 1).toDouble(),
                            backgroundColor: colors.surfaceContainerHighest,
                            progressColor: batteryColor,
                            barRadius: const Radius.circular(10),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: _MetricTile(
                              icon: Icons.battery_full,
                              iconColor: batteryColor,
                              label: 'Battery',
                              value: '${(batteryPercent * 100).round()}%',
                              colors: colors,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('0%'),
                              Text('50%'),
                              Text('100%'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                shadowCard(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Colors.black, width: 1),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Memory Usage',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Column(
                              children: [
                                CircularPercentIndicator(
                                  radius: 60,
                                  lineWidth: 10,
                                  percent: memoryPercent.clamp(0, 1).toDouble(),
                                  circularStrokeCap: CircularStrokeCap.round,
                                  progressColor: memoryColor,
                                  backgroundColor:
                                      colors.surfaceContainerHighest,
                                  center: Text(
                                    '${(memoryPercent * 100).round()}%',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _MetricTile(
                                  icon: Icons.memory,
                                  iconColor: memoryColor,
                                  label: 'Memory',
                                  value: '${(memoryPercent * 100).round()}%',
                                  colors: colors,
                                ),
                                const SizedBox(height: 8),
                                Text(hasVitals ? 'Memory usage updated' : '--'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                BlocConsumer<VitalsSubmitCubit, VitalsSubmitState>(
                  listener: (context, submitState) {
                    if (submitState is VitalsSubmitSuccess) {
                      showSnackBar(
                        context,
                        'Submitted successfully',
                        SnackType.success,
                      );
                    }
                    if (submitState is VitalsSubmitQueued) {
                      setState(() {
                        hasPendingQueue = true;
                      });
                      showSnackBar(
                        context,
                        submitState.message,
                        SnackType.warning,
                      );
                    }
                    if (submitState is VitalsSyncSuccess) {
                      if (submitState.syncedCount == 0) {
                        if (hasPendingQueue) {
                          showSnackBar(
                            context,
                            'Sync failed or offline - pending logs remain',
                            SnackType.warning,
                          );
                        } else {
                          showSnackBar(
                            context,
                            'No pending logs',
                            SnackType.info,
                          );
                        }
                      } else {
                        setState(() {
                          lastSyncedTimestamp = DateTime.now()
                              .toUtc()
                              .toIso8601String();
                          hasPendingQueue = false;
                        });
                        showSnackBar(
                          context,
                          'Synced ${submitState.syncedCount} pending logs',
                          SnackType.success,
                        );
                      }
                    }
                    if (submitState is VitalsSyncFailure) {
                      setState(() {
                        hasPendingQueue = true;
                      });
                      showSnackBar(
                        context,
                        submitState.message,
                        SnackType.error,
                      );
                    }
                    if (submitState is VitalsSubmitFailure) {
                      showSnackBar(
                        context,
                        submitState.message,
                        SnackType.error,
                      );
                    }
                  },
                  builder: (context, submitState) {
                    final isSubmitting = submitState is VitalsSubmitLoading;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: primaryButtonStyle,
                        onPressed: isSubmitting
                            ? null
                            : () {
                                if (vitals == null) {
                                  showSnackBar(
                                    context,
                                    'Refresh first to load vitals',
                                    SnackType.info,
                                  );
                                  return;
                                }

                                final vital = VitalEntity(
                                  deviceId: vitals.deviceId,
                                  timestamp: vitals.timestamp,
                                  thermalValue: vitals.thermalValue,
                                  batteryLevel: vitals.batteryLevel,
                                  memoryUsage: vitals.memoryUsage,
                                );

                                context.read<VitalsSubmitCubit>().submit(vital);
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.assignment_turned_in_outlined),
                                  SizedBox(width: 8),
                                  Text('Log Status'),
                                ],
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: syncButtonStyle,
                    onPressed: isLoading
                        ? null
                        : () {
                            context.read<VitalsSubmitCubit>().syncPending();
                          },
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Sync now'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final ColorScheme colors;

  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
