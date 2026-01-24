import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vital_entity.dart';
import '../bloc/vitals_submit_cubit.dart';

class VitalsSubmitPage extends StatefulWidget {
  const VitalsSubmitPage({super.key});

  @override
  State<VitalsSubmitPage> createState() => _VitalsSubmitPageState();
}

class _VitalsSubmitPageState extends State<VitalsSubmitPage> {
  final _deviceId = TextEditingController(text: 'dev-1');
  final _thermal = TextEditingController(text: '1');
  final _battery = TextEditingController(text: '80');
  final _memory = TextEditingController(text: '55.5');

  @override
  void dispose() {
    _deviceId.dispose();
    _thermal.dispose();
    _battery.dispose();
    _memory.dispose();
    super.dispose();
  }

  void _submit() {
    final vital = VitalEntity(
      deviceId: _deviceId.text.trim(),
      timestamp: DateTime.now().toUtc().toIso8601String(),
      thermalValue: int.tryParse(_thermal.text.trim()) ?? 0,
      batteryLevel: int.tryParse(_battery.text.trim()) ?? 0,
      memoryUsage: double.tryParse(_memory.text.trim()) ?? 0,
    );

    context.read<VitalsSubmitCubit>().submit(vital);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Vitals')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<VitalsSubmitCubit, VitalsSubmitState>(
          listener: (context, state) {
            if (state is VitalsSubmitSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Submitted successfully')),
              );
            }
            if (state is VitalsSubmitFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final isLoading = state is VitalsSubmitLoading;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _deviceId,
                  decoration: const InputDecoration(labelText: 'device_id'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _thermal,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'thermal_value (0-3)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _battery,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'battery_level (0-100)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _memory,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'memory_usage (0-100)',
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
