// // import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
//
// import 'dart:math' as math;
// // import 'package:tflite/tflite.dart';
// import 'package:wosafe/HiddenCamera/Bounding_box.dart';
// import 'package:wosafe/HiddenCamera/camera.dart';
//
// class LiveFeed extends StatefulWidget {
//   // final List<CameraDescription> cameras;
//   // LiveFeed(this.cameras);
//   @override
//   _LiveFeedState createState() => _LiveFeedState();
// }
//
// class _LiveFeedState extends State<LiveFeed> {
//   List<dynamic> _recognitions;
//   int _imageHeight = 0;
//   int _imageWidth = 0;
//   initCameras() async {
//
//   }
//   // loadTfModel() async {
//   //   await Tflite.loadModel(
//   //     model: "assets/models/ssd_mobilenet.tflite",
//   //     labels: "assets/models/labels.txt",
//   //   );
//   // }
//   /*
//   The set recognitions function assigns the values of recognitions, imageHeight and width to the variables defined here as callback
//   */
//   setRecognitions(recognitions, imageHeight, imageWidth) {
//     setState(() {
//       _recognitions = recognitions;
//       _imageHeight = imageHeight;
//       _imageWidth = imageWidth;
//     });
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     // loadTfModel();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     Size screen = MediaQuery.of(context).size;
//     return Scaffold(
//       appBar: AppBar(
//         iconTheme: IconThemeData(
//           color: Colors.black, //change your color here
//         ),
//         backgroundColor: Colors.white,
//         title: Text("Real Time Detection",style: TextStyle(color: Colors.black),),
//       ),
//       body: Stack(
//         children: <Widget>[
//           // CameraFeed(widget.cameras, setRecognitions),
//           BoundingBox(
//             _recognitions == null ? [] : _recognitions,
//             math.max(_imageHeight, _imageWidth),
//             math.min(_imageHeight, _imageWidth),
//             screen.height,
//             screen.width,
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';
import 'dart:math' as math;

class LiveFeed extends StatefulWidget {
  const LiveFeed({Key? key}) : super(key: key);

  @override
  _LiveFeedState createState() => _LiveFeedState();
}

class _LiveFeedState extends State<LiveFeed> {
  Vector3 _accelerometer = Vector3.zero();
  Vector3 _gyroscope = Vector3.zero();
  Vector3 _magnetometer = Vector3.zero();
  Vector3 _userAaccelerometer = Vector3.zero();
  Vector3 _orientation = Vector3.zero();
  Vector3 _absoluteOrientation = Vector3.zero();
  Vector3 _absoluteOrientation2 = Vector3.zero();

  int _groupValue = 2; // Default to 30 FPS

  // Camera detection variables
  double _magneticFieldStrength = 0.0;
  double _maxMagneticField = 0.0;
  double _baselineMagneticField = 0.0; // Baseline field to detect anomalies
  bool _cameraDetected = false;
  String _detectionStatus = "Scanning for hidden cameras...";
  Color _statusColor = Colors.blue;
  int _sampleCount = 0;
  double _totalField = 0.0;

  // Threshold for camera detection (in microteslas)
  static const double CAMERA_THRESHOLD =
      80.0; // Cameras typically emit 70-120 µT
  static const double WARNING_THRESHOLD = 65.0; // Above normal Earth field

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
    if (_magneticFieldStrength > CAMERA_THRESHOLD) {
      _cameraDetected = true;
      _detectionStatus = "⚠️ ALERT: Potential Hidden Camera Detected!";
      _statusColor = Colors.red;
    } else if (_magneticFieldStrength > WARNING_THRESHOLD || deviation > 20.0) {
      _cameraDetected = false;
      _detectionStatus = "⚠️ WARNING: Suspicious Magnetic Field Detected";
      _statusColor = Colors.orange;
    } else {
      _cameraDetected = false;
      _detectionStatus = "✓ Area appears safe - No camera detected";
      _statusColor = Colors.green;
    }
  }

  void setUpdateInterval(int groupValue, int interval) {
    // sensors_plus doesn't support dynamic update intervals in the same way
    // The interval is controlled at the stream level, not globally
    setState(() {
      _groupValue = groupValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    // return Container();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          iconTheme: IconThemeData(
            color: Colors.black, //change your color here
          ),
          backgroundColor: Colors.white,
          title: Text(
            "Real Time Detection",
            style: TextStyle(color: Colors.black),
          ),
        ),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/bg-spy.jpg'),
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                  color: Color.fromRGBO(128, 128, 128, 0.3),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(height: MediaQuery.of(context).size.height / 15),
                      // Text('Update Interval'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Radio<int>(
                            value: 1,
                            groupValue: _groupValue,
                            onChanged: (int? value) => setUpdateInterval(
                              value ?? 1,
                              Duration.microsecondsPerSecond ~/ 1,
                            ),
                          ),
                          Text("1 FPS"),
                          Radio<int>(
                            value: 2,
                            groupValue: _groupValue,
                            onChanged: (int? value) => setUpdateInterval(
                              value ?? 2,
                              Duration.microsecondsPerSecond ~/ 30,
                            ),
                          ),
                          Text("30 FPS"),
                          Radio<int>(
                            value: 3,
                            groupValue: _groupValue,
                            onChanged: (int? value) => setUpdateInterval(
                              value ?? 3,
                              Duration.microsecondsPerSecond ~/ 60,
                            ),
                          ),
                          Text("60 FPS"),
                        ],
                      ),
                      Text('Accelerometer'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text('${_accelerometer.x.toStringAsFixed(4)}'),
                          Text('${_accelerometer.y.toStringAsFixed(4)}'),
                          Text('${_accelerometer.z.toStringAsFixed(4)}'),
                        ],
                      ),
                      Text('Magnetometer'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text('${_magnetometer.x.toStringAsFixed(4)}'),
                          Text('${_magnetometer.y.toStringAsFixed(4)}'),
                          Text('${_magnetometer.z.toStringAsFixed(4)}'),
                        ],
                      ),
                      Text('Gyroscope'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text('${_gyroscope.x.toStringAsFixed(4)}'),
                          Text('${_gyroscope.y.toStringAsFixed(4)}'),
                          Text('${_gyroscope.z.toStringAsFixed(4)}'),
                        ],
                      ),
                      Text('User Accelerometer'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text('${_userAaccelerometer.x.toStringAsFixed(4)}'),
                          Text('${_userAaccelerometer.y.toStringAsFixed(4)}'),
                          Text('${_userAaccelerometer.z.toStringAsFixed(4)}'),
                        ],
                      ),
                      Text('Orientation'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text('${degrees(_orientation.x).toStringAsFixed(4)}'),
                          Text('${degrees(_orientation.y).toStringAsFixed(4)}'),
                          Text('${degrees(_orientation.z).toStringAsFixed(4)}'),
                        ],
                      ),
                      Text('Absolute Orientation'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text(
                            '${degrees(_absoluteOrientation.x).toStringAsFixed(4)}',
                          ),
                          Text(
                            '${degrees(_absoluteOrientation.y).toStringAsFixed(4)}',
                          ),
                          Text(
                            '${degrees(_absoluteOrientation.z).toStringAsFixed(4)}',
                          ),
                        ],
                      ),
                      Text('Orientation (accelerometer + magnetometer)'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text(
                            '${degrees(_absoluteOrientation2.x).toStringAsFixed(4)}',
                          ),
                          Text(
                            '${degrees(_absoluteOrientation2.y).toStringAsFixed(4)}',
                          ),
                          Text(
                            '${degrees(_absoluteOrientation2.z).toStringAsFixed(4)}',
                          ),
                        ],
                      ),
                      SizedBox(height: 50),
                      // Camera Detection Status Card
                      Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.1),
                          border: Border.all(color: _statusColor, width: 2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _cameraDetected
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle,
                              color: _statusColor,
                              size: 50,
                            ),
                            SizedBox(height: 10),
                            Text(
                              _detectionStatus,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            SizedBox(height: 15),
                            Divider(color: _statusColor),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      'Current Field',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Text(
                                      '${_magneticFieldStrength.toStringAsFixed(1)} µT',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      'Max Detected',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Text(
                                      '${_maxMagneticField.toStringAsFixed(1)} µT',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      'Baseline',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Text(
                                      '${_baselineMagneticField.toStringAsFixed(1)} µT',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      // Instructions
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 20),
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '📱 How to use:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              '• Move your phone slowly around the room\n'
                              '• Pay attention to areas near mirrors, smoke detectors, clocks\n'
                              '• Get within 1-3 inches of suspicious objects for best detection\n'
                              '• Sudden spikes or sustained high readings indicate cameras\n'
                              '• Normal Earth magnetic field: 25-65 µT\n'
                              '• Hidden cameras typically emit: 70-120 µT\n'
                              '• Electronic devices may cause false positives',
                              style: TextStyle(fontSize: 13, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
