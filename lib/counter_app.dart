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
  int dailyLimit = 0;
  int remainingCount = 0;
  bool isListening = false;
  bool isLoading = true;
  String errorMessage = '';
  String mantraName = '';

  DateTime _lastPressTime = DateTime.now();
  bool _isProcessing = false;
  bool _isSaving = false;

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
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
    });

    await _fetchDailyLimitAndCount();
    await _initVolumeKeyListener();

    setState(() {
      isLoading = false;
    });
  }

  // Fetch daily limit and current count from backend
  Future<void> _fetchDailyLimitAndCount() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? userId = sh.getString('lid'); // Changed from 'user_id' to 'lid' as per your login code
      String? mantraId = sh.getString('mantra_id');

      if (url == null || userId == null || mantraId == null) {
        setState(() {
          errorMessage = 'User data not found. Please login again.';
          isLoading = false;
        });
        return;
      }

      final uri = Uri.parse('$url/api/get_japa_status/');
      final response = await http.post(uri, body: {
        'user_id': userId,
        'mantra_id': mantraId,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            dailyLimit = int.parse(data['daily_limit'].toString());
            counter = int.parse(data['current_count'].toString());
            remainingCount = dailyLimit - counter;
            mantraName = data['mantra_name'] ?? 'Om Namah Shivaya';
          });
        } else {
          setState(() {
            errorMessage = data['message'] ?? 'Failed to load data';
          });
        }
      } else {
        setState(() {
          errorMessage = 'Network error. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
      });
    }
  }

  // Save count increment to backend
  Future<bool> _saveCountToBackend() async {
    if (_isSaving) return false;

    setState(() {
      _isSaving = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? userId = sh.getString('lid');
      String? mantraId = sh.getString('mantra_id');

      if (url == null || userId == null || mantraId == null) {
        Fluttertoast.showToast(msg: 'User data not found');
        return false;
      }

      final uri = Uri.parse('$url/api/update_japa_count/');
      final response = await http.post(uri, body: {
        'user_id': userId,
        'mantra_id': mantraId,
        'count': counter.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          return true;
        } else {
          Fluttertoast.showToast(msg: data['message'] ?? 'Failed to save');
          return false;
        }
      } else {
        Fluttertoast.showToast(msg: 'Network error');
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      return false;
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _initVolumeKeyListener() async {
    try {
      _channel.setMethodCallHandler(_handleVolumeKey);
      await _channel.invokeMethod('startListening');

      if (mounted) {
        setState(() {
          isListening = true;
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

      // Check if daily limit reached
      if (counter >= dailyLimit) {
        Fluttertoast.showToast(msg: 'Daily limit reached! You have completed $dailyLimit japa for today.');
        return;
      }

      _isProcessing = true;
      _lastPressTime = now;

      if (mounted) {
        _triggerCountAnimation();
        setState(() {
          counter++;
          remainingCount = dailyLimit - counter;
        });
        HapticFeedback.lightImpact();

        // Save to backend
        bool saved = await _saveCountToBackend();

        if (saved && counter >= dailyLimit) {
          Fluttertoast.showToast(msg: '🎉 Congratulations! You have completed your daily japa of $dailyLimit! 🎉');
        }
      }

      Future.delayed(const Duration(milliseconds: 200), () {
        _isProcessing = false;
      });
    }
  }

  void _triggerCountAnimation() {
    _glowController.forward().then((_) => _glowController.reverse());
  }

  Future<void> _resetCounter() async {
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
              Text(
                'Your current count ($counter/$dailyLimit) will be reset to 0.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: saffron, fontSize: 13),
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
                      onPressed: () async {
                        Navigator.pop(ctx);
                        setState(() {
                          counter = 0;
                          remainingCount = dailyLimit;
                        });
                        await _saveCountToBackend();
                        HapticFeedback.mediumImpact();
                        Fluttertoast.showToast(msg: 'Counter reset successfully');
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
    if (dailyLimit == 0) return const SizedBox();

    const totalBeads = 10;
    final progress = counter / dailyLimit;
    final filledBeads = (progress * totalBeads).clamp(0, totalBeads).toInt();

    return Column(
      children: [
        Row(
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
        ),
        const SizedBox(height: 8),
        Text(
          '$counter / $dailyLimit',
          style: const TextStyle(
            color: saffron,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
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
              Text(
                mantraName,
                style: const TextStyle(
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
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: saffron,
                  ),
                ),
              ),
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
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(color: saffron),
          )
              : SingleChildScrollView(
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
                    children: [
                      Text(
                        mantraName,
                        style: const TextStyle(
                          color: gold,
                          fontSize: 26,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Mantra',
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
                  counter >= dailyLimit
                      ? '🎉 Congratulations! You have completed your daily japa! 🎉'
                      : 'Press your Bluetooth shutter button\nto count each mantra recitation\n\nRemaining: $remainingCount out of $dailyLimit',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: counter >= dailyLimit ? gold : borderColor.withOpacity(0.8),
                    fontSize: 13,
                    letterSpacing: 0.5,
                    height: 1.8,
                    fontStyle: FontStyle.italic,
                    fontWeight: counter >= dailyLimit ? FontWeight.bold : FontWeight.normal,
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