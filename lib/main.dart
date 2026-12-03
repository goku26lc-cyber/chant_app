// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:volume_controller/volume_controller.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Japa Counter',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorScheme: const ColorScheme.dark(
//           primary: Color(0xFFC8860A),
//           secondary: Color(0xFFF5C842),
//           surface: Color(0xFF120700),
//           onSurface: Color(0xFFF5C842),
//         ),
//         scaffoldBackgroundColor: const Color(0xFF1A0A00),
//         fontFamily: 'serif',
//       ),
//       home: const CounterPage(),
//     );
//   }
// }
//
// class CounterPage extends StatefulWidget {
//   const CounterPage({super.key});
//
//   @override
//   State<CounterPage> createState() => _CounterPageState();
// }
//
// class _CounterPageState extends State<CounterPage>
//     with TickerProviderStateMixin {
//   int counter = 0;
//   bool isListening = false;
//   String errorMessage = '';
//
//   double _currentVolume = 0.5;
//   DateTime _lastPressTime = DateTime.now();
//   bool _isProcessing = false;
//
//   late AnimationController _pulseController;
//   late AnimationController _glowController;
//   late Animation<double> _pulseAnimation;
//   late Animation<double> _glowAnimation;
//
//   static const Color saffron = Color(0xFFC8860A);
//   static const Color gold = Color(0xFFF5C842);
//   static const Color deepBrown = Color(0xFF120700);
//   static const Color richBrown = Color(0xFF1A0A00);
//   static const Color borderColor = Color(0xFF7A4A10);
//
//   @override
//   void initState() {
//     super.initState();
//
//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     )..repeat(reverse: true);
//
//     _glowController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//
//     _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
//       CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
//     );
//
//     _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _glowController, curve: Curves.easeOut),
//     );
//
//     _initVolumeListener();
//   }
//
//   Future<void> _initVolumeListener() async {
//     try {
//       final volumeController = VolumeController();
//
//       try {
//         final volume = await volumeController.getVolume();
//         if (volume != null) {
//           _currentVolume = volume;
//         }
//       } catch (e) {
//         _currentVolume = 0.5;
//       }
//
//       volumeController.listener((volume) {
//         final now = DateTime.now();
//         if (_isProcessing) return;
//         if (now.difference(_lastPressTime).inMilliseconds < 300) return;
//
//         _isProcessing = true;
//         _lastPressTime = now;
//
//         if (mounted) {
//           _triggerCountAnimation();
//           setState(() {
//             counter++;
//           });
//
//           try {
//             volumeController.setVolume(_currentVolume);
//           } catch (_) {}
//         }
//
//         Future.delayed(const Duration(milliseconds: 200), () {
//           _isProcessing = false;
//         });
//       });
//
//       if (mounted) {
//         setState(() {
//           isListening = true;
//           errorMessage = '';
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           errorMessage = 'Could not initialize. Please check app permissions.';
//         });
//       }
//     }
//   }
//
//   void _triggerCountAnimation() {
//     _glowController.forward().then((_) => _glowController.reverse());
//     HapticFeedback.lightImpact();
//   }
//
//   void _resetCounter() {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: deepBrown,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//           side: const BorderSide(color: borderColor, width: 1),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text('ॐ', style: TextStyle(fontSize: 32, color: gold)),
//               const SizedBox(height: 12),
//               const Text(
//                 'Reset Japa Count?',
//                 style: TextStyle(
//                   color: gold,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 1,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Your current count will be cleared.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: saffron, fontSize: 13),
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextButton(
//                       onPressed: () => Navigator.pop(ctx),
//                       style: TextButton.styleFrom(
//                         foregroundColor: saffron,
//                         side: const BorderSide(color: borderColor),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       child: const Text('Cancel'),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pop(ctx);
//                         setState(() => counter = 0);
//                         HapticFeedback.mediumImpact();
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: saffron,
//                         foregroundColor: richBrown,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       child: const Text('Reset'),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _glowController.dispose();
//     try {
//       VolumeController().removeListener();
//     } catch (_) {}
//     super.dispose();
//   }
//
//   Widget _buildDivider() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       child: Row(
//         children: [
//           const Expanded(
//             child: Divider(color: borderColor, thickness: 0.5),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             child: Container(
//               width: 6,
//               height: 6,
//               decoration: const BoxDecoration(
//                 color: saffron,
//                 shape: BoxShape.circle,
//               ),
//             ),
//           ),
//           const Expanded(
//             child: Divider(color: borderColor, thickness: 0.5),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBeadProgress() {
//     const totalBeads = 10;
//     final filledBeads = (counter % 108 * totalBeads ~/ 108).clamp(0, totalBeads);
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(totalBeads, (i) {
//         final filled = i < filledBeads;
//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           margin: const EdgeInsets.symmetric(horizontal: 5),
//           width: 14,
//           height: 14,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: filled ? saffron : deepBrown,
//             border: Border.all(
//               color: filled ? saffron : borderColor,
//               width: 1,
//             ),
//             boxShadow: filled
//                 ? [const BoxShadow(color: Color(0x40C8860A), blurRadius: 6)]
//                 : null,
//           ),
//         );
//       }),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: SystemUiOverlayStyle.light,
//       child: Scaffold(
//         backgroundColor: richBrown,
//         appBar: AppBar(
//           backgroundColor: deepBrown,
//           elevation: 0,
//           centerTitle: true,
//           title: Column(
//             children: [
//               const Text(
//                 'ॐ जप माला',
//                 style: TextStyle(
//                   color: gold,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 1.5,
//                 ),
//               ),
//               const Text(
//                 'Mantra Counter',
//                 style: TextStyle(
//                   color: saffron,
//                   fontSize: 11,
//                   letterSpacing: 3,
//                   fontStyle: FontStyle.italic,
//                 ),
//               ),
//             ],
//           ),
//           bottom: PreferredSize(
//             preferredSize: const Size.fromHeight(1),
//             child: Container(height: 0.5, color: borderColor),
//           ),
//           actions: [
//             TextButton(
//               onPressed: _resetCounter,
//               child: const Text(
//                 '↺ Reset',
//                 style: TextStyle(color: saffron, fontSize: 12),
//               ),
//             ),
//           ],
//         ),
//         body: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24),
//             child: Column(
//               children: [
//                 const SizedBox(height: 20),
//
//                 // Decorative rangoli line
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(width: 60, height: 0.5, color: borderColor),
//                     const Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 12),
//                       child: Text(
//                         '❋  ❋  ❋',
//                         style: TextStyle(color: borderColor, fontSize: 14),
//                       ),
//                     ),
//                     Container(width: 60, height: 0.5, color: borderColor),
//                   ],
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Mantra display box
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 16,
//                     horizontal: 20,
//                   ),
//                   decoration: BoxDecoration(
//                     color: deepBrown,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: borderColor.withOpacity(0.5),
//                       width: 0.5,
//                     ),
//                   ),
//                   child: Column(
//                     children: const [
//                       Text(
//                         'ॐ नमः शिवाय',
//                         style: TextStyle(
//                           color: gold,
//                           fontSize: 26,
//                           letterSpacing: 2,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         'Om Namah Shivaya',
//                         style: TextStyle(
//                           color: saffron,
//                           fontSize: 12,
//                           letterSpacing: 3,
//                           fontStyle: FontStyle.italic,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 _buildDivider(),
//
//                 // Error message
//                 if (errorMessage.isNotEmpty)
//                   Container(
//                     margin: const EdgeInsets.only(bottom: 16),
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF3A0A00),
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(
//                         color: const Color(0xFF7A1A00),
//                         width: 0.5,
//                       ),
//                     ),
//                     child: Text(
//                       errorMessage,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                         color: Color(0xFFFF6B35),
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//
//                 if (!isListening && errorMessage.isEmpty)
//                   const Padding(
//                     padding: EdgeInsets.all(16.0),
//                     child: CircularProgressIndicator(color: saffron),
//                   ),
//
//                 // Counter number
//                 AnimatedBuilder(
//                   animation: _glowAnimation,
//                   builder: (context, child) {
//                     return Container(
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: gold.withOpacity(
//                               0.15 * _glowAnimation.value,
//                             ),
//                             blurRadius: 60,
//                             spreadRadius: 20,
//                           ),
//                         ],
//                       ),
//                       child: child,
//                     );
//                   },
//                   child: Text(
//                     '$counter',
//                     style: const TextStyle(
//                       fontSize: 110,
//                       fontWeight: FontWeight.bold,
//                       color: gold,
//                       fontFamily: 'serif',
//                       height: 1.1,
//                     ),
//                   ),
//                 ),
//
//                 const Text(
//                   'JAPA COUNT',
//                   style: TextStyle(
//                     color: saffron,
//                     fontSize: 11,
//                     letterSpacing: 4,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//
//                 _buildDivider(),
//
//                 // Listening status
//                 AnimatedBuilder(
//                   animation: _pulseAnimation,
//                   builder: (context, child) {
//                     return Transform.scale(
//                       scale: isListening ? _pulseAnimation.value : 1.0,
//                       child: child,
//                     );
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 20,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       color: deepBrown,
//                       borderRadius: BorderRadius.circular(24),
//                       border: Border.all(
//                         color: borderColor.withOpacity(0.4),
//                         width: 0.5,
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Container(
//                           width: 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: isListening ? saffron : borderColor,
//                             boxShadow: isListening
//                                 ? [
//                               BoxShadow(
//                                 color: saffron.withOpacity(0.5),
//                                 blurRadius: 6,
//                               )
//                             ]
//                                 : null,
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           isListening
//                               ? '✓  Listening for button presses'
//                               : 'Starting...',
//                           style: TextStyle(
//                             color: isListening ? saffron : borderColor,
//                             fontSize: 13,
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Mala bead progress
//                 _buildBeadProgress(),
//
//                 const SizedBox(height: 16),
//
//                 // Hint text
//                 Text(
//                   'Press your Bluetooth shutter button\nto count each mantra recitation',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: borderColor.withOpacity(0.8),
//                     fontSize: 13,
//                     letterSpacing: 0.5,
//                     height: 1.8,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//
//                 const SizedBox(height: 28),
//
//                 // Decorative bottom
//                 const Text(
//                   '❋   ❋   ❋',
//                   style: TextStyle(color: borderColor, fontSize: 20),
//                 ),
//
//                 const SizedBox(height: 24),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Japa Counter',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFC8860A),
          secondary: Color(0xFFF5C842),
          surface: Color(0xFF120700),
          onSurface: Color(0xFFF5C842),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A0A00),
        fontFamily: 'serif',
      ),
      home: const CounterPage(),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage>
    with TickerProviderStateMixin {
  int counter = 0;
  bool isListening = false;
  String errorMessage = '';

  DateTime _lastPressTime = DateTime.now();
  bool _isProcessing = false;

  static const MethodChannel _channel = MethodChannel('volume_key_channel');

  late AnimationController _pulseController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  static const Color saffron = Color(0xFFC8860A);
  static const Color gold = Color(0xFFF5C842);
  static const Color deepBrown = Color(0xFF120700);
  static const Color richBrown = Color(0xFF1A0A00);
  static const Color borderColor = Color(0xFF7A4A10);

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeOut),
    );

    _initVolumeKeyListener();
  }

  Future<void> fetch_daily_count() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? userid = sh.getString('user_id');
    String? mantraid = sh.getString('mantra_id');

    if (url == null || userid == null || mantraid == null) {
      Fluttertoast.showToast(msg: 'Not found.');
      return;
    }

    final uri = Uri.parse('$url/flutt_adduser_post/');
    var request = http.MultipartRequest('POST', uri);
    request.fields['userid']    = userid.toString();
    request.fields['count'] = mantraid.toString();
    request.fields['dob']      = counter.toString();

    try {
      var response = await request.send();
      var respStr  = await response.stream.bytesToString();
      var data     = jsonDecode(respStr);
      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: 'Count added.');
      } else {
        Fluttertoast.showToast(msg: 'Registration failed.');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }


  Future<void> _sendData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? userid = sh.getString('user_id');
    String? mantraid = sh.getString('mantra_id');

    if (url == null || userid == null || mantraid == null) {
      Fluttertoast.showToast(msg: 'Not found.');
      return;
    }

    final uri = Uri.parse('$url/flutt_adduser_post/');
    var request = http.MultipartRequest('POST', uri);
    request.fields['userid']    = userid.toString();
    request.fields['count'] = mantraid.toString();
    request.fields['dob']      = counter.toString();

    try {
      var response = await request.send();
      var respStr  = await response.stream.bytesToString();
      var data     = jsonDecode(respStr);
      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: 'Count added.');
      } else {
        Fluttertoast.showToast(msg: 'Registration failed.');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }


  Future<void> _initVolumeKeyListener() async {
    try {
      // Set up method channel to receive volume key events
      _channel.setMethodCallHandler(_handleVolumeKey);

      // Start listening on native side
      await _channel.invokeMethod('startListening');

      if (mounted) {
        setState(() {
          isListening = true;
          errorMessage = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Could not listen to volume keys. Make sure MainActivity is configured correctly.';
        });
      }
    }
  }

  Future<void> _handleVolumeKey(MethodCall call) async {
    if (call.method == 'onVolumeKeyPressed') {
      final now = DateTime.now();
      if (_isProcessing) return;
      if (now.difference(_lastPressTime).inMilliseconds < 300) return;

      _isProcessing = true;
      _lastPressTime = now;

      if (mounted) {
        _triggerCountAnimation();
        setState(() {
          counter++;
        });
        HapticFeedback.lightImpact();
      }

      Future.delayed(const Duration(milliseconds: 200), () {
        _isProcessing = false;
      });
    }
  }

  void _triggerCountAnimation() {
    _glowController.forward().then((_) => _glowController.reverse());
  }

  void _resetCounter() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: deepBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderColor, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('ॐ', style: TextStyle(fontSize: 32, color: gold)),
              const SizedBox(height: 12),
              const Text(
                'Reset Japa Count?',
                style: TextStyle(
                  color: gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your current count will be cleared.',
                textAlign: TextAlign.center,
                style: TextStyle(color: saffron, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: saffron,
                        side: const BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() => counter = 0);
                        HapticFeedback.mediumImpact();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: saffron,
                        foregroundColor: richBrown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _channel.invokeMethod('stopListening');
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(
            child: Divider(color: borderColor, thickness: 0.5),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: saffron,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Expanded(
            child: Divider(color: borderColor, thickness: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBeadProgress() {
    const totalBeads = 10;
    final filledBeads = (counter % 108 * totalBeads ~/ 108).clamp(0, totalBeads);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalBeads, (i) {
        final filled = i < filledBeads;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? saffron : deepBrown,
            border: Border.all(
              color: filled ? saffron : borderColor,
              width: 1,
            ),
            boxShadow: filled
                ? [const BoxShadow(color: Color(0x40C8860A), blurRadius: 6)]
                : null,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: richBrown,
        appBar: AppBar(
          backgroundColor: deepBrown,
          elevation: 0,
          centerTitle: true,
          title: Column(
            children: [
              const Text(
                'ॐ जप माला',
                style: TextStyle(
                  color: gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const Text(
                'Mantra Counter',
                style: TextStyle(
                  color: saffron,
                  fontSize: 11,
                  letterSpacing: 3,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 0.5, color: borderColor),
          ),
          actions: [
            TextButton(
              onPressed: _resetCounter,
              child: const Text(
                '↺ Reset',
                style: TextStyle(color: saffron, fontSize: 12),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 60, height: 0.5, color: borderColor),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '❋  ❋  ❋',
                        style: TextStyle(color: borderColor, fontSize: 14),
                      ),
                    ),
                    Container(width: 60, height: 0.5, color: borderColor),
                  ],
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: deepBrown,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderColor.withOpacity(0.5),
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    children: const [
                      Text(
                        'ॐ नमः शिवाय',
                        style: TextStyle(
                          color: gold,
                          fontSize: 26,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Om Namah Shivaya',
                        style: TextStyle(
                          color: saffron,
                          fontSize: 12,
                          letterSpacing: 3,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                _buildDivider(),

                if (errorMessage.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A0A00),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF7A1A00),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 13,
                      ),
                    ),
                  ),

                if (!isListening && errorMessage.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(color: saffron),
                  ),

                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: gold.withOpacity(
                              0.15 * _glowAnimation.value,
                            ),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                      child: child,
                    );
                  },
                  child: Text(
                    '$counter',
                    style: const TextStyle(
                      fontSize: 110,
                      fontWeight: FontWeight.bold,
                      color: gold,
                      fontFamily: 'serif',
                      height: 1.1,
                    ),
                  ),
                ),

                const Text(
                  'JAPA COUNT',
                  style: TextStyle(
                    color: saffron,
                    fontSize: 11,
                    letterSpacing: 4,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                _buildDivider(),

                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: isListening ? _pulseAnimation.value : 1.0,
                      child: child,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: deepBrown,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: borderColor.withOpacity(0.4),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isListening ? saffron : borderColor,
                            boxShadow: isListening
                                ? [
                              BoxShadow(
                                color: saffron.withOpacity(0.5),
                                blurRadius: 6,
                              )
                            ]
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isListening
                              ? '✓  Listening for button presses'
                              : 'Starting...',
                          style: TextStyle(
                            color: isListening ? saffron : borderColor,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                _buildBeadProgress(),

                const SizedBox(height: 16),

                Text(
                  'Press your Bluetooth shutter button\nto count each mantra recitation',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: borderColor.withOpacity(0.8),
                    fontSize: 13,
                    letterSpacing: 0.5,
                    height: 1.8,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  '❋   ❋   ❋',
                  style: TextStyle(color: borderColor, fontSize: 20),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}