import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  late final Stream<AccelerometerEvent> _accel;

  final CalibrationStore _calibrationStore = CalibrationStore();

  List<double> _offsets = [0.0, 0.0, 0.0];

  bool _calibrating = false;

  @override
  void initState() {
    super.initState();

    // Create the accelerometer stream only once.
    _accel = accelerometerEventStream();

    _loadOffsets();
  }

  // Load previously saved offsets.
  Future<void> _loadOffsets() async {
    try {
      final offsets = await _calibrationStore.loadOffsets();

      if (!mounted) return;

      setState(() {
        _offsets = offsets;
      });
    } catch (e) {
      debugPrint('Could not load calibration offsets: $e');
    }
  }

  // Take 50 readings and calculate the average offsets.
  Future<void> _calibrate() async {
    if (_calibrating) return;

    setState(() {
      _calibrating = true;
    });

    try {
      final readings = await _accel
          .take(50)
          .timeout(const Duration(seconds: 5))
          .toList();

      final avgX =
          readings.map((event) => event.x).reduce((a, b) => a + b) /
              readings.length;

      final avgY =
          readings.map((event) => event.y).reduce((a, b) => a + b) /
              readings.length;

      final avgZ =
          readings.map((event) => event.z).reduce((a, b) => a + b) /
              readings.length;

      final newOffsets = [
        avgX,
        avgY,
        avgZ - 9.81,
      ];

      await _calibrationStore.saveOffsets(newOffsets);

      if (!mounted) return;

      setState(() {
        _offsets = newOffsets;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calibration completed successfully!'),
        ),
      );
    } on TimeoutException {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Calibration timed out. Please try again.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Calibration failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _calibrating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Lab'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Accelerometer (m/s²)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              StreamBuilder<AccelerometerEvent>(
                stream: _accel,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text(
                      'Waiting for accelerometer data...',
                    );
                  }

                  final event = snapshot.data!;

                  // Apply calibration offsets.
                  final x = event.x - _offsets[0];
                  final y = event.y - _offsets[1];
                  final z = event.z - _offsets[2];

                  return Text(
                    'X: ${x.toStringAsFixed(2)}   '
                    'Y: ${y.toStringAsFixed(2)}   '
                    'Z: ${z.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16),
                  );
                },
              ),

              const SizedBox(height: 30),

              const Text(
                'Gyroscope (rad/s)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              StreamBuilder<GyroscopeEvent>(
                stream: gyroscopeEventStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text(
                      'Waiting for gyroscope data...',
                    );
                  }

                  final event = snapshot.data!;

                  return Text(
                    'X: ${event.x.toStringAsFixed(2)}   '
                    'Y: ${event.y.toStringAsFixed(2)}   '
                    'Z: ${event.z.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16),
                  );
                },
              ),

              const SizedBox(height: 35),

              const Text(
                'Calibration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Place your phone flat on a stable surface and '
                'keep it still while calibration is running.',
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _calibrating ? null : _calibrate,
                  icon: _calibrating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.tune),
                  label: Text(
                    _calibrating
                        ? 'Calibrating...'
                        : 'Calibrate Sensor',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Saved Offsets',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'X: ${_offsets[0].toStringAsFixed(2)}   '
                'Y: ${_offsets[1].toStringAsFixed(2)}   '
                'Z: ${_offsets[2].toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}