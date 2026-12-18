import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:wosafe/theme.dart';

class LiveFeed extends StatefulWidget {
  const LiveFeed({super.key});

  @override
  State<LiveFeed> createState() => _LiveFeedState();
}

class _LiveFeedState extends State<LiveFeed> {
  final Vector3 _accelerometer = Vector3.zero();
  final Vector3 _gyroscope = Vector3.zero();
  final Vector3 _magnetometer = Vector3.zero();
  final Vector3 _userAaccelerometer = Vector3.zero();
  final Vector3 _absoluteOrientation2 = Vector3.zero();

  // Camera detection variables
  double _magneticFieldStrength = 0.0;
  double _maxMagneticField = 0.0;
  double _baselineMagneticField = 0.0; // Baseline field to detect anomalies
  bool _cameraDetected = false;
  String _detectionStatus = "Scanning…";
  Color _statusColor = W.lavender;
  Color _statusInk = W.lavenderDeep;
  int _sampleCount = 0;
  double _totalField = 0.0;

  // Threshold for camera detection (in microteslas)
  static const double cameraThreshold =
      80.0; // Cameras typically emit 70-120 µT
  static const double warningThreshold = 65.0; // Above normal Earth field

  // Stream subscriptions for proper cleanup
  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;
  late StreamSubscription<GyroscopeEvent> _gyroscopeSubscription;
  late StreamSubscription<MagnetometerEvent> _magnetometerSubscription;
  late StreamSubscription<UserAccelerometerEvent>
  _userAccelerometerSubscription;

  @override
  void initState() {
    super.initState();
    _startSensorListening();
  }

  void _startSensorListening() {
    // Using sensors_plus package
    _gyroscopeSubscription = gyroscopeEventStream().listen((
      GyroscopeEvent event,
    ) {
      if (mounted) {
        setState(() {
          _gyroscope.setValues(event.x, event.y, event.z);
        });
      }
    });

    _accelerometerSubscription = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      if (mounted) {
        setState(() {
          _accelerometer.setValues(event.x, event.y, event.z);
        });
      }
    });

    _userAccelerometerSubscription = userAccelerometerEventStream().listen((
      UserAccelerometerEvent event,
    ) {
      if (mounted) {
        setState(() {
          _userAaccelerometer.setValues(event.x, event.y, event.z);
        });
      }
    });

    _magnetometerSubscription = magnetometerEventStream().listen((
      MagnetometerEvent event,
    ) {
      if (mounted) {
        setState(() {
          _magnetometer.setValues(event.x, event.y, event.z);
          _absoluteOrientation2.setFrom(_magnetometer);

          // Calculate magnetic field strength
          _magneticFieldStrength = math.sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );

          // Track maximum field strength
          if (_magneticFieldStrength > _maxMagneticField) {
            _maxMagneticField = _magneticFieldStrength;
          }

          // Detect camera based on magnetic field anomalies
          _detectCamera();
        });
      }
    });
  }

  @override
  void dispose() {
    _accelerometerSubscription.cancel();
    _gyroscopeSubscription.cancel();
    _magnetometerSubscription.cancel();
    _userAccelerometerSubscription.cancel();
    super.dispose();
  }

  void _detectCamera() {
    // Update baseline (average of samples)
    _sampleCount++;
    _totalField += _magneticFieldStrength;

    if (_sampleCount == 10) {
      // Calculate baseline after 10 samples
      _baselineMagneticField = _totalField / _sampleCount;
      _sampleCount = 0;
      _totalField = 0.0;
    }

    // Calculate deviation from baseline
    double deviation = (_magneticFieldStrength - _baselineMagneticField).abs();

    // Detect camera based on magnetic field strength and deviation
    if (_magneticFieldStrength > cameraThreshold) {
      _cameraDetected = true;
      _detectionStatus = "Possible camera nearby";
      _statusColor = W.blush;
      _statusInk = W.coral;
    } else if (_magneticFieldStrength > warningThreshold || deviation > 20.0) {
      _cameraDetected = false;
      _detectionStatus = "Unusual magnetic field";
      _statusColor = W.butter;
      _statusInk = W.butterDeep;
    } else {
      _cameraDetected = false;
      _detectionStatus = "Looks normal";
      _statusColor = W.mint;
      _statusInk = W.mintDeep;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: <Widget>[
            Text('Spy camera check', style: W.display(28)),
            const SizedBox(height: 6),
            const Text(
              'Move your phone slowly near smoke alarms, clocks, mirrors and chargers.',
              style: TextStyle(color: W.inkSoft, fontSize: 15),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                _magneticFieldStrength.toStringAsFixed(1),
                style: W.display(56),
              ),
            ),
            const Center(
              child: Text(
                'µT magnetic field',
                style: TextStyle(color: W.inkSoft, fontSize: 15),
              ),
            ),
            const SizedBox(height: 28),
            Tile(
              color: _statusColor,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _cameraDetected || _statusColor == W.butter
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_rounded,
                        color: _statusInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _detectionStatus,
                          style: W.display(20, color: _statusInk),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _stat('Highest', _maxMagneticField),
                      _stat('Baseline', _baselineMagneticField),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Tile(
              color: Colors.white,
              child: Text(
                'This is a rough hint, not proof. Normal readings are about 25–65 µT. '
                'Phones, speakers, chargers and metal furniture also push the number up, '
                'so check anything suspicious with your eyes too.',
                style: TextStyle(color: W.inkSoft, fontSize: 14, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, double value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: W.inkSoft, fontSize: 13)),
          Text(
            '${value.toStringAsFixed(1)} µT',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
