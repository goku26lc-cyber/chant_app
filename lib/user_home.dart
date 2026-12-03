import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/change%20password.dart';
import 'package:japa_counter/chatbot.dart';
import 'package:japa_counter/login.dart';
import 'package:japa_counter/send%20complaint.dart';
import 'package:japa_counter/view%20approved%20request.dart';
import 'package:japa_counter/view%20reply.dart';
import 'package:japa_counter/view_guru.dart';
import 'package:japa_counter/viewprofile.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() {
  runApp(const MyApp());
}

// ─────────────────────────────────────────────
//  Colour palette
// ─────────────────────────────────────────────
class AppColors {
  static const deepBrown    = Color(0xFF120800);
  static const richBrown    = Color(0xFF1A0800);
  static const surfaceBrown = Color(0xFF1A0D00);
  static const border       = Color(0xFF5C2D00);
  static const saffron      = Color(0xFFC87820);
  static const gold         = Color(0xFFF5C842);
  static const mutedGold    = Color(0xFFA06828);
  static const dimBrown     = Color(0xFF8B4A10);
  static const darkBrown    = Color(0xFF2A1200);
}

// ─────────────────────────────────────────────
//  App root
// ─────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spiritual Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.saffron),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.deepBrown,
        fontFamily: 'Georgia',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.richBrown,
          foregroundColor: AppColors.gold,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ─────────────────────────────────────────────
//  Home page — shell with Drawer + BottomNav
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int    _currentIndex = 0;
  String _name         = '';
  String _photo        = '';
  String _totalGuru    = '0';
  String _totalMantra  = '0';
  String _totalVideo   = '0';
  String _todayCount   = '0';  // Today's chanting count for the user

  List<Widget> get _pages => [
    _HomeTab(
      totalGuru: _totalGuru,
      totalMantra: _totalMantra,
      totalVideo: _totalVideo,
      todayCount: _todayCount,
    ),
    ViewProfilePage(title: ''),
    const ChatScreen(),
    ViewGuruPage(title: ''),
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadCounts();
    _loadTodayCount();
  }

  // ── API: load logged-in user profile ───────

  Future<void> _loadProfile() async {
    final sh = await SharedPreferences.getInstance();
    final url = sh.getString('url') ?? '';
    final imgUrl = sh.getString('img_url') ?? '';
    final token = sh.getString('token') ?? '';

    try {
      final response = await http.post(
        Uri.parse('$url/api/get-user-profile/'),
        headers: {'Authorization': 'Token $token'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'ok' && body['data'] != null) {
          final data = body['data'];
          setState(() {
            _name = data['name'] ?? '';
            _photo = data['photo'] != null ? imgUrl + data['photo'] : '';
          });
        } else {
          Fluttertoast.showToast(msg: body['message'] ?? 'Profile not found');
        }
      } else {
        Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
  // Future<void> _loadProfile() async {
  //   final sh      = await SharedPreferences.getInstance();
  //   final url     = sh.getString('url')     ?? '';
  //   final imgUrl  = sh.getString('img_url') ?? '';
  //   final lid     = sh.getString('lid')     ?? '';
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$url/user_view_profile/'),
  //       body: {'lid': lid},
  //     );
  //     if (response.statusCode == 200) {
  //       final body = jsonDecode(response.body);
  //       if (body['status'] == 'ok') {
  //         setState(() {
  //           _name  = body['name']  ?? '';
  //           _photo = body['photo'] != null ? imgUrl + body['photo'] : '';
  //         });
  //       } else {
  //         Fluttertoast.showToast(msg: 'Profile not found');
  //       }
  //     } else {
  //       Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: e.toString());
  //   }
  // }

  // Load total counts from database

  Future<void> _loadCounts() async {
    final sh = await SharedPreferences.getInstance();
    final url = sh.getString('url') ?? '';
    final token = sh.getString('token') ?? '';

    try {
      final response = await http.post(
        Uri.parse('$url/api/get-dashboard-count/'),
        headers: {'Authorization': 'Token $token'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'ok') {
          setState(() {
            _totalGuru = body['guru'].toString();
            _totalMantra = body['mantra'].toString();
            _totalVideo = body['video'].toString();
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
  // Future<void> _loadCounts() async {
  //   final sh      = await SharedPreferences.getInstance();
  //   final url     = sh.getString('url')     ?? '';
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$url/user_view_count/'),
  //       body: {},
  //     );
  //     if (response.statusCode == 200) {
  //       final body = jsonDecode(response.body);
  //       if (body['status'] == 'ok') {
  //         setState(() {
  //           _totalGuru   = body['guru'].toString()   ?? '0';
  //           _totalMantra = body['mantra'].toString() ?? '0';
  //           _totalVideo  = body['video'].toString()  ?? '0';
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: e.toString());
  //   }
  // }

  // Load today's chanting count for the logged-in user

  Future<void> _loadTodayCount() async {
    final sh = await SharedPreferences.getInstance();
    final url = sh.getString('url') ?? '';
    final token = sh.getString('token') ?? '';

    try {
      final response = await http.post(
        Uri.parse('$url/api/get-today-count/'),
        headers: {'Authorization': 'Token $token'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'ok') {
          setState(() {
            _todayCount = body['today_count'].toString();
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
  // Future<void> _loadTodayCount() async {
  //   final sh      = await SharedPreferences.getInstance();
  //   final url     = sh.getString('url')     ?? '';
  //   final lid     = sh.getString('lid')     ?? '';
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$url/user_today_count/'),
  //       body: {'user_id': lid},
  //     );
  //     if (response.statusCode == 200) {
  //       final body = jsonDecode(response.body);
  //       if (body['status'] == 'ok') {
  //         setState(() {
  //           _todayCount = body['today_count'].toString() ?? '0';
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: e.toString());
  //   }
  // }

  // ── Logout dialog ──────────────────────────
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Icon(Icons.logout, color: AppColors.saffron, size: 40),
        content: const Text(
          'Are you sure you want to log out?',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.dimBrown),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.dimBrown)),
          ),
          ElevatedButton(
            onPressed: () async {
              // Clear shared preferences
              final sh = await SharedPreferences.getInstance();
              await sh.clear();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
                    (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.saffron,
              foregroundColor: AppColors.deepBrown,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  // ── Bottom-nav tap handler ─────────────────
  void _onNavTap(int index) {
    if (index == 4) {
      _showLogoutDialog();
    } else {
      setState(() => _currentIndex = index);
    }
  }

  // ── Drawer nav tap handler ─────────────────
  void _onDrawerNav(int index) {
    Navigator.pop(context);
    if (index == 3) {
      _showLogoutDialog();
    } else {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarWidget = _photo.isNotEmpty
        ? CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.border,
      backgroundImage: NetworkImage(_photo),
    )
        : const CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.border,
      child: Icon(Icons.person, color: AppColors.gold, size: 18),
    );

    return Scaffold(
      backgroundColor: AppColors.deepBrown,
      drawer: _AppDrawer(
        name    : _name,
        photo   : _photo,
        onNav   : _onDrawerNav,
        onLogout: () {
          Navigator.pop(context);
          _showLogoutDialog();
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.richBrown,
        foregroundColor: AppColors.gold,
        automaticallyImplyLeading: true,
        title: const Text(
          'Spiritual Center',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 12), child: avatarWidget),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.richBrown, AppColors.deepBrown],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Bottom Navigation Bar
// ─────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.richBrown,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.dimBrown,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            activeIcon: Icon(Icons.chat),
            label: 'Chatbot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_stories_outlined),
            activeIcon: Icon(Icons.auto_stories),
            label: 'Guru',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            activeIcon: Icon(Icons.logout),
            label: 'Logout',
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Left Drawer
// ─────────────────────────────────────────────
class _AppDrawer extends StatelessWidget {
  final String name;
  final String photo;
  final ValueChanged<int> onNav;
  final VoidCallback onLogout;

  const _AppDrawer({
    required this.name,
    required this.photo,
    required this.onNav,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final avatarImage = photo.isNotEmpty ? NetworkImage(photo) as ImageProvider : null;

    return Drawer(
      backgroundColor: AppColors.richBrown,
      child: Column(
        children: [
          DrawerHeader(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.darkBrown,
                  backgroundImage: avatarImage,
                  child: avatarImage == null
                      ? const Icon(Icons.person, color: AppColors.gold, size: 32)
                      : null,
                ),
                const SizedBox(height: 10),
                Text(
                  name.isNotEmpty ? 'Namaste 🙏  $name' : 'Namaste 🙏',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Welcome back',
                  style: TextStyle(color: AppColors.gold.withOpacity(0.7), fontSize: 12),
                ),
              ],
            ),
          ),
          _tile(Icons.home_outlined,      'Home',            () => onNav(0)),
          _tile(Icons.person_outline,     'My Profile',      () => onNav(1)),
          _tile(Icons.auto_stories_outlined, 'Guru List',    () => onNav(2)),
          _tile(Icons.comment,'Complaint', () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>SendComplaintPage(title: '',)));
          }),
          _tile(Icons.read_more,'Reply', () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewReplyPage(title: '',)));
          }),
          _tile(Icons.lock_outline,'Change Password', () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>ChangePasswordPage(title: '',)));
          }),
          const Spacer(),
          const Divider(color: AppColors.border, thickness: 0.5, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.dimBrown),
            title: const Text('Log Out', style: TextStyle(color: AppColors.dimBrown, fontSize: 14)),
            onTap: onLogout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.mutedGold, size: 22),
      title: Text(label, style: const TextStyle(color: AppColors.gold, fontSize: 14)),
      onTap: onTap,
    );
  }
}

// ─────────────────────────────────────────────
//  Auto-scrolling Quote Card Widget
// ─────────────────────────────────────────────
class _AutoScrollQuotes extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const _AutoScrollQuotes({required this.quotes});

  @override
  State<_AutoScrollQuotes> createState() => _AutoScrollQuotesState();
}

class _AutoScrollQuotesState extends State<_AutoScrollQuotes> {
  late PageController _pageController;
  late int _currentPage;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _currentPage = 0;

    // Auto-scroll every 4 seconds
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentPage < widget.quotes.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.horizontal,
      onPageChanged: (int page) {
        setState(() {
          _currentPage = page;
        });
      },
      itemCount: widget.quotes.length,
      itemBuilder: (context, index) {
        return _QuoteCard(
          quote: widget.quotes[index]['quote']!,
          author: widget.quotes[index]['author']!,
        );
      },
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final String quote;
  final String author;

  const _QuoteCard({
    required this.quote,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.surfaceBrown,
            AppColors.darkBrown,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border.withOpacity(0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.format_quote,
            color: AppColors.gold,
            size: 32,
          ),
          const SizedBox(height: 14),
          Text(
            quote,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedGold,
              fontSize: 15,
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '— $author',
            style: const TextStyle(
              color: AppColors.saffron,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TAB 0 — Home
// ─────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  final String totalGuru;
  final String totalMantra;
  final String totalVideo;
  final String todayCount;

  const _HomeTab({
    super.key,
    required this.totalGuru,
    required this.totalMantra,
    required this.totalVideo,
    required this.todayCount,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> quotes = const [
      {'quote': 'The mind is everything.\nWhat you think, you become.', 'author': 'Buddha'},
      {'quote': 'Whenever dharma declines and adharma rises, I manifest myself.', 'author': 'Lord Krishna'},
      {'quote': 'A person who is devoted to God never loses peace.', 'author': 'Bhagavad Gita'},
      {'quote': 'With devotion, patience, and faith, all difficulties disappear.', 'author': 'Sai Baba'},
      {'quote': 'The soul is neither born, and nor does it die.', 'author': 'Lord Krishna'},
      {'quote': 'Where there is righteousness in the heart, there is beauty in character.', 'author': 'Lord Rama'},
      {'quote': 'Meditation brings wisdom; lack of meditation leaves ignorance.', 'author': 'Buddha'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ornament(),
          const SizedBox(height: 24),

          const Text(
            'Quick Actions',
            style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _QuickCard(
                  icon: Icons.person,
                  label: 'My Profile',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ViewProfilePage(title: '')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickCard(
                  icon: Icons.person,
                  label: 'Gurus',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ViewGuruPage(title: '')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickCard(
                  icon: Icons.auto_stories_outlined,
                  label: 'Request',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ViewApprovedRequestsPage(title: '')),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),
          const Text(
            "Today's Stats",
            style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(child: _StatCard(label: 'Today\'s Chants', value: todayCount)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Total Gurus', value: totalGuru)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Total Mantras', value: totalMantra)),
            ],
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Total Videos', value: totalVideo)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Total Progress', value: '0%')),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Daily Goal', value: '108')),
            ],
          ),

          const SizedBox(height: 28),
          const Text(
            'Wisdom Quotes',
            style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 200,
            child: _AutoScrollQuotes(quotes: quotes),
          ),
        ],
      ),
    );
  }

  Widget _ornament() {
    return Row(
      children: [
        Expanded(child: Container(height: 0.5, color: AppColors.border.withOpacity(0.4))),
        const SizedBox(width: 8),
        Container(width: 5, height: 5,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.saffron)),
        const SizedBox(width: 8),
        const Text('ॐ',
            style: TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Container(width: 5, height: 5,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.saffron)),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.5, color: AppColors.border.withOpacity(0.4))),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Reusable widgets
// ─────────────────────────────────────────────
class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.saffron, AppColors.darkBrown],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.saffron.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.deepBrown, size: 26),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.deepBrown,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceBrown,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.dimBrown, fontSize: 11)),
        ],
      ),
    );
  }
}