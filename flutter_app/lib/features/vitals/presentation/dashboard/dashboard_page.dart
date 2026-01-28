import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../domain/entities/vital_entity.dart';
import '../bloc/device_vitals_cubit.dart';
import '../bloc/vitals_submit_cubit.dart';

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

  void showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
            showSnackBar(context, state.message);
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
          final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
          final ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0.6,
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
                          progressColor: colors.tertiary,
                          barRadius: const Radius.circular(10),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.local_fire_department_outlined,
                                color: colors.tertiary,
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$thermalLevel',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 8),
                              Chip(
                                label: Text(thermalLabel),
                                backgroundColor: colors.surfaceContainerHighest,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0.6,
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.battery_full, color: colors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  'Battery Level',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            Text(
                              '${(batteryPercent * 100).round()}%',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(color: colors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearPercentIndicator(
                          lineHeight: 12,
                          percent: batteryPercent.clamp(0, 1).toDouble(),
                          backgroundColor: colors.surfaceContainerHighest,
                          progressColor: colors.primary,
                          barRadius: const Radius.circular(10),
                        ),
                        const SizedBox(height: 8),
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
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0.6,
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
                                progressColor: colors.primary,
                                backgroundColor: colors.surfaceContainerHighest,
                                center: Text(
                                  '${(memoryPercent * 100).round()}%',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(hasVitals ? 'Memory usage updated' : '--'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                BlocConsumer<VitalsSubmitCubit, VitalsSubmitState>(
                  listener: (context, submitState) {
                    if (submitState is VitalsSubmitSuccess) {
                      showSnackBar(context, 'Submitted successfully');
                    }
                    if (submitState is VitalsSubmitQueued) {
                      setState(() {
                        hasPendingQueue = true;
                      });
                      showSnackBar(context, submitState.message);
                    }
                    if (submitState is VitalsSyncSuccess) {
                      if (submitState.syncedCount == 0) {
                        if (hasPendingQueue) {
                          showSnackBar(
                            context,
                            'Sync failed or offline - pending logs remain',
                          );
                        } else {
                          showSnackBar(context, 'No pending logs');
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
                        );
                      }
                    }
                    if (submitState is VitalsSyncFailure) {
                      setState(() {
                        hasPendingQueue = true;
                      });
                      showSnackBar(context, submitState.message);
                    }
                    if (submitState is VitalsSubmitFailure) {
                      showSnackBar(context, submitState.message);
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
