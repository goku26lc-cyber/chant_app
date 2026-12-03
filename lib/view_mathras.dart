import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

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
    with WidgetsBindingObserver, TickerProviderStateMixin {

  // State variables
  int currentDailyCount = 0;
  int dailyLimit = 108;
  int totalGoal = 100000;
  int totalChanted = 0;
  int remainingToday = 108;
  int remainingTotal = 100000;
  bool isListening = false;
  bool isLoading = true;
  bool dailyCompleted = false;
  bool mantraCompleted = false;
  String errorMessage = '';
  String mantraName = '';
  String mantraText = '';
  String currentMantraId = '';

  DateTime _lastPressTime = DateTime.now();
  bool _isProcessing = false;
  bool _isSaving = false;
  Timer? _backgroundTimer;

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
  static const Color mutedGold = Color(0xFFB8860B);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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
    _startBackgroundTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _channel.invokeMethod('stopListening');
    _pulseController.dispose();
    _glowController.dispose();
    _backgroundTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshData();
    }
  }

  void _startBackgroundTimer() {
    _backgroundTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (!mounted) return;
      if (currentMantraId.isNotEmpty) {
        _fetchDailyLimitAndCount();
      }
    });
  }

  Future<void> _refreshData() async {
    if (currentMantraId.isNotEmpty) {
      await _fetchDailyLimitAndCount();
    } else {
      await _loadInitialData();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    await _fetchActiveMantra();

    if (currentMantraId.isNotEmpty) {
      await _fetchDailyLimitAndCount();
    }

    setState(() => isLoading = false);
  }

  Future<void> _fetchActiveMantra() async {
    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';
      final guruId = sh.getString('gid') ?? '';

      if (url.isEmpty || token.isEmpty || guruId.isEmpty) {
        setState(() => errorMessage = 'Please login again. User data not found.');
        return;
      }

      final response = await http.post(
        Uri.parse('$url/api/get-mantras/'),
        headers: {'Authorization': 'Token $token'},
        body: {'gid': guruId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok' && data['active_mantra'] != null) {
          final activeMantra = data['active_mantra'];
          setState(() {
            currentMantraId = activeMantra['id'].toString();
            mantraName = activeMantra['title'] ?? 'Mantra';
            mantraText = activeMantra['mantra_text'] ?? '';
            dailyLimit = activeMantra['daily_limit'] ?? 108;
            totalGoal = activeMantra['total_count_goal'] ?? 100000;
          });
          await sh.setString('mantra_id', currentMantraId);
        } else {
          setState(() => errorMessage = data['message'] ?? 'No active mantra found.');
        }
      } else {
        setState(() => errorMessage = 'Network error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => errorMessage = 'Error: $e');
    }
  }

  // Future<void> _fetchActiveMantra() async {
  //   try {
  //     SharedPreferences sh = await SharedPreferences.getInstance();
  //     String? url = sh.getString('url');
  //     String? userId = sh.getString('lid');
  //     String? guruId = sh.getString('gid');
  //
  //     print('Fetching active mantra - URL: $url, UserId: $userId, GuruId: $guruId');
  //
  //     if (url == null || userId == null || guruId == null) {
  //       setState(() {
  //         errorMessage = 'Please login again. User data not found.';
  //       });
  //       return;
  //     }
  //
  //     final response = await http.post(
  //       Uri.parse('$url/user_view_mantras/'),
  //       body: {'gid': guruId, 'lid': userId},
  //     );
  //
  //     print('Response status: ${response.statusCode}');
  //     print('Response body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       if (data['status'] == 'ok') {
  //         if (data['active_mantra'] != null) {
  //           final activeMantra = data['active_mantra'];
  //           setState(() {
  //             currentMantraId = activeMantra['id'].toString();
  //             mantraName = activeMantra['title'] ?? 'Mantra';
  //             mantraText = activeMantra['mantra_text'] ?? '';
  //             dailyLimit = activeMantra['daily_limit'] ?? 108;
  //             totalGoal = activeMantra['total_count_goal'] ?? 100000;
  //           });
  //
  //           // Save mantra_id to SharedPreferences
  //           await sh.setString('mantra_id', currentMantraId);
  //           print('Mantra ID saved: $currentMantraId');
  //         } else {
  //           setState(() {
  //             errorMessage = 'No active mantra found. Please contact your guru.';
  //           });
  //         }
  //       } else {
  //         setState(() {
  //           errorMessage = data['message'] ?? 'Failed to load mantra';
  //         });
  //       }
  //     } else {
  //       setState(() {
  //         errorMessage = 'Network error: ${response.statusCode}';
  //       });
  //     }
  //   } catch (e) {
  //     print('Error fetching active mantra: $e');
  //     setState(() {
  //       errorMessage = 'Error: $e';
  //     });
  //   }
  // }
  Future<void> _fetchDailyLimitAndCount() async {
    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';
      String mantraId = sh.getString('mantra_id') ?? '';

      if (url.isEmpty || token.isEmpty) {
        setState(() => errorMessage = 'User data not found. Please login again.');
        return;
      }

      if (mantraId.isEmpty) {
        await _fetchActiveMantra();
        mantraId = sh.getString('mantra_id') ?? '';
        if (mantraId.isEmpty) {
          setState(() => errorMessage = 'No mantra available. Please contact your guru.');
          return;
        }
      }

      final response = await http.post(
        Uri.parse('$url/api/get-japa-status/'),
        headers: {'Authorization': 'Token $token'},
        body: {'mantra_id': mantraId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            dailyLimit = data['daily_limit'] ?? 108;
            totalGoal = data['total_goal'] ?? 100000;
            currentDailyCount = data['current_count'] ?? 0;
            totalChanted = data['total_chanted'] ?? 0;
            mantraName = data['mantra_name'] ?? mantraName;
            mantraText = data['mantra_text'] ?? mantraText;
            dailyCompleted = data['daily_limit_reached'] ?? false;
            mantraCompleted = data['mantra_completed'] ?? false;
            remainingToday = dailyLimit - currentDailyCount;
            remainingTotal = totalGoal - totalChanted;
          });
        } else {
          setState(() => errorMessage = data['message'] ?? 'Failed to load data');
        }
      } else {
        setState(() => errorMessage = 'Network error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => errorMessage = 'Error: $e');
    }
  }
  // Future<void> _fetchDailyLimitAndCount() async {
  //   try {
  //     SharedPreferences sh = await SharedPreferences.getInstance();
  //     String? url = sh.getString('url');
  //     String? userId = sh.getString('lid');
  //     String? mantraId = sh.getString('mantra_id');
  //
  //     print('Fetching daily count - URL: $url, UserId: $userId, MantraId: $mantraId');
  //
  //     if (url == null || userId == null) {
  //       setState(() {
  //         errorMessage = 'User data not found. Please login again.';
  //       });
  //       return;
  //     }
  //
  //     if (mantraId == null || mantraId.isEmpty) {
  //       print('No mantra_id found, fetching active mantra first...');
  //       await _fetchActiveMantra();
  //       mantraId = sh.getString('mantra_id');
  //
  //       if (mantraId == null) {
  //         setState(() {
  //           errorMessage = 'No mantra available. Please contact your guru.';
  //         });
  //         return;
  //       }
  //     }
  //
  //     final response = await http.post(
  //       Uri.parse('$url/get_japa_status/'),
  //       body: {'user_id': userId, 'mantra_id': mantraId},
  //     );
  //
  //     print('Japa status response: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       if (data['status'] == 'ok') {
  //         setState(() {
  //           dailyLimit = data['daily_limit'] ?? 108;
  //           totalGoal = data['total_goal'] ?? 100000;
  //           currentDailyCount = data['current_count'] ?? 0;
  //           totalChanted = data['total_chanted'] ?? 0;
  //           mantraName = data['mantra_name'] ?? mantraName;
  //           mantraText = data['mantra_text'] ?? mantraText;
  //           dailyCompleted = data['daily_limit_reached'] ?? false;
  //           mantraCompleted = data['mantra_completed'] ?? false;
  //           remainingToday = dailyLimit - currentDailyCount;
  //           remainingTotal = totalGoal - totalChanted;
  //         });
  //       } else {
  //         setState(() {
  //           errorMessage = data['message'] ?? 'Failed to load data';
  //         });
  //       }
  //     } else {
  //       setState(() {
  //         errorMessage = 'Network error: ${response.statusCode}';
  //       });
  //     }
  //   } catch (e) {
  //     print('Error fetching count: $e');
  //     setState(() {
  //       errorMessage = 'Error: $e';
  //     });
  //   }
  // }

  // Future<bool> _saveCountToBackend({int increment = 1}) async {
  //   if (_isSaving) return false;
  //
  //   setState(() => _isSaving = true);
  //
  //   try {
  //     SharedPreferences sh = await SharedPreferences.getInstance();
  //     String? url = sh.getString('url');
  //     String? userId = sh.getString('lid');
  //     String? mantraId = sh.getString('mantra_id');
  //
  //     if (url == null || userId == null || mantraId == null) {
  //       Fluttertoast.showToast(msg: 'User data not found. Please login again.');
  //       return false;
  //     }
  //
  //     final response = await http.post(
  //       Uri.parse('$url/update_japa_count/'),
  //       body: {
  //         'user_id': userId,
  //         'mantra_id': mantraId,
  //         'increment': increment.toString(),
  //         'timestamp': DateTime.now().toIso8601String(),
  //       },
  //     );
  //
  //     print('Update count response: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //
  //       if (data['status'] == 'ok') {
  //         setState(() {
  //           currentDailyCount = data['current_daily_count'];
  //           totalChanted = data['total_chanted'];
  //           remainingToday = data['remaining_today'];
  //           remainingTotal = data['remaining_total'];
  //           dailyCompleted = data['daily_limit_reached'] ?? false;
  //         });
  //         return true;
  //       } else if (data['status'] == 'daily_completed') {
  //         setState(() {
  //           dailyCompleted = true;
  //           currentDailyCount = dailyLimit;
  //           remainingToday = 0;
  //         });
  //         _showCompletionDialog(data['message'] ?? '🎉 Daily Japa Completed! 🎉');
  //         return true;
  //       } else if (data['status'] == 'mantra_completed') {
  //         setState(() {
  //           mantraCompleted = true;
  //         });
  //         _showMantraCompletionDialog(data['message'], data['next_mantra']);
  //         return true;
  //       } else if (data['status'] == 'warning') {
  //         Fluttertoast.showToast(msg: data['message']);
  //         return false;
  //       } else {
  //         Fluttertoast.showToast(msg: data['message'] ?? 'Failed to save');
  //         return false;
  //       }
  //     } else {
  //       Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
  //       return false;
  //     }
  //   } catch (e) {
  //     print('Error saving count: $e');
  //     Fluttertoast.showToast(msg: 'Error: $e');
  //     return false;
  //   } finally {
  //     setState(() => _isSaving = false);
  //   }
  // }

  Future<bool> _saveCountToBackend({int increment = 1}) async {
    if (_isSaving) return false;
    setState(() => _isSaving = true);

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';
      final mantraId = sh.getString('mantra_id') ?? '';

      if (url.isEmpty || token.isEmpty || mantraId.isEmpty) {
        Fluttertoast.showToast(msg: 'User data not found. Please login again.');
        return false;
      }

      final response = await http.post(
        Uri.parse('$url/api/update-japa-count/'),
        headers: {'Authorization': 'Token $token'},
        body: {
          'mantra_id': mantraId,
          'increment': increment.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          setState(() {
            currentDailyCount = data['current_daily_count'];
            totalChanted = data['total_chanted'];
            remainingToday = data['remaining_today'];
            remainingTotal = data['remaining_total'];
            dailyCompleted = data['daily_limit_reached'] ?? false;
          });
          return true;
        } else if (data['status'] == 'warning') {
          Fluttertoast.showToast(msg: data['message'] ?? 'Daily limit reached');
          return false;
        } else if (data['status'] == 'mantra_completed') {
          setState(() => mantraCompleted = true);
          _showMantraCompletionDialog(data['message'], data['next_mantra']);
          return true;
        } else {
          Fluttertoast.showToast(msg: data['message'] ?? 'Failed to save');
          return false;
        }
      } else {
        Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showCompletionDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: deepBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: gold, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🕉️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _refreshData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: saffron,
                  foregroundColor: deepBrown,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continue', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMantraCompletionDialog(String message, dynamic nextMantra) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: deepBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: gold, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎊', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: gold,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (nextMantra != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: richBrown,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: saffron),
                  ),
                  child: Column(
                    children: [
                      const Text('Next Mantra:', style: TextStyle(color: saffron)),
                      const SizedBox(height: 8),
                      Text(
                        nextMantra['title'],
                        style: const TextStyle(color: gold, fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Goal: ${nextMantra['total_count_goal']} times',
                        style: const TextStyle(color: saffron, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _fetchActiveMantra();
                  await _fetchDailyLimitAndCount();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: saffron,
                  foregroundColor: deepBrown,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continue Journey', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _initVolumeKeyListener() async {
    try {
      _channel.setMethodCallHandler(_handleVolumeKey);
      await _channel.invokeMethod('startListening');
      if (mounted) setState(() => isListening = true);
    } catch (e) {
      print('Volume key listener error: $e');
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

      if (isLoading) {
        Fluttertoast.showToast(msg: 'Loading... Please wait');
        return;
      }

      if (currentMantraId.isEmpty) {
        Fluttertoast.showToast(msg: 'No mantra loaded. Please refresh.');
        return;
      }

      if (dailyCompleted) {
        Fluttertoast.showToast(msg: '✨ Daily limit reached! Come back tomorrow. ✨');
        return;
      }

      if (mantraCompleted) {
        Fluttertoast.showToast(msg: '🎉 Mantra completed! Loading next mantra... 🎉');
        await _fetchActiveMantra();
        await _fetchDailyLimitAndCount();
        return;
      }

      _isProcessing = true;
      _lastPressTime = now;

      if (mounted) {
        _triggerCountAnimation();
        HapticFeedback.lightImpact();
        bool saved = await _saveCountToBackend(increment: 1);

        if (saved) {
          setState(() {
            currentDailyCount++;
            remainingToday--;
          });
          Fluttertoast.showToast(msg: 'Count: $currentDailyCount / $dailyLimit');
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
                mantraName.isNotEmpty ? mantraName : 'Loading...',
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
            IconButton(
              icon: const Icon(Icons.refresh, color: saffron, size: 20),
              onPressed: _refreshData,
            ),
          ],
        ),
        body: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: saffron))
              : errorMessage.isNotEmpty
              ? _buildErrorState()
              : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildProgressIndicator(),
                const SizedBox(height: 20),
                _buildMantraDisplay(),
                const SizedBox(height: 20),
                _buildDivider(),
                _buildCounterDisplay(),
                _buildDivider(),
                _buildListeningStatus(),
                const SizedBox(height: 20),
                _buildBeadProgress(),
                const SizedBox(height: 16),
                _buildMessageDisplay(),
                const SizedBox(height: 28),
                const Text('❋   ❋   ❋', style: TextStyle(color: borderColor, fontSize: 20)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🕉️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: saffron, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadInitialData,
            style: ElevatedButton.styleFrom(
              backgroundColor: saffron,
              foregroundColor: deepBrown,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    double dailyProgress = dailyLimit > 0 ? currentDailyCount / dailyLimit : 0;
    double totalProgress = totalGoal > 0 ? totalChanted / totalGoal : 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Today: $currentDailyCount / $dailyLimit',
                style: const TextStyle(color: saffron, fontSize: 12)),
            Text('Total: $totalChanted / $totalGoal',
                style: const TextStyle(color: mutedGold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: dailyProgress,
          backgroundColor: borderColor.withOpacity(0.3),
          color: dailyCompleted ? Colors.green : saffron,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: totalProgress,
          backgroundColor: borderColor.withOpacity(0.3),
          color: mantraCompleted ? Colors.green : gold,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }

  Widget _buildMantraDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: deepBrown,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withOpacity(0.5), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            mantraName.isNotEmpty ? mantraName : 'Loading...',
            style: const TextStyle(
              color: gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            mantraText.isNotEmpty ? mantraText : 'Mantra text will appear here',
            style: const TextStyle(
              color: saffron,
              fontSize: 16,
              height: 1.8,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCounterDisplay() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: gold.withOpacity(0.15 * _glowAnimation.value),
                blurRadius: 60,
                spreadRadius: 20,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          Text(
            '$currentDailyCount',
            style: const TextStyle(
              fontSize: 110,
              fontWeight: FontWeight.bold,
              color: gold,
              fontFamily: 'serif',
              height: 1.1,
            ),
          ),
          const Text(
            'TODAY\'S JAPA',
            style: TextStyle(
              color: saffron,
              fontSize: 11,
              letterSpacing: 4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListeningStatus() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isListening ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: deepBrown,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor.withOpacity(0.4), width: 0.5),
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
                    ? [BoxShadow(color: saffron.withOpacity(0.5), blurRadius: 6)]
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isListening ? '✓  Ready for chanting' : 'Initializing...',
              style: TextStyle(
                color: isListening ? saffron : borderColor,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeadProgress() {
    if (dailyLimit == 0) return const SizedBox();

    const totalBeads = 27;
    final progress = dailyLimit > 0 ? currentDailyCount / dailyLimit : 0;
    final filledBeads = (progress * totalBeads).clamp(0, totalBeads).toInt();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: List.generate(totalBeads, (i) {
        final filled = i < filledBeads;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? saffron : deepBrown,
            border: Border.all(color: filled ? saffron : borderColor, width: 1),
            boxShadow: filled
                ? [BoxShadow(color: saffron.withOpacity(0.3), blurRadius: 4)]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildMessageDisplay() {
    if (dailyCompleted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade900, Colors.green.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          children: [
            Text('🎉', style: TextStyle(fontSize: 32)),
            SizedBox(height: 8),
            Text(
              'Daily Japa Completed!',
              style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'Om Namah Shivaya\nStay Blessed! See you tomorrow.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Text(
      remainingToday > 0
          ? 'Press volume button to count\n\nRemaining today: $remainingToday\nRemaining total: $remainingTotal'
          : 'You have completed today\'s japa!\nCome back tomorrow for more blessings.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: borderColor.withOpacity(0.8),
        fontSize: 13,
        letterSpacing: 0.5,
        height: 1.8,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: borderColor, thickness: 0.5)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: saffron, shape: BoxShape.circle)),
          ),
          const Expanded(child: Divider(color: borderColor, thickness: 0.5)),
        ],
      ),
    );
  }
}