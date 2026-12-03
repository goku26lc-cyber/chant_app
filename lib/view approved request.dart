import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/chatpage.dart';
import 'package:japa_counter/send%20review.dart';
import 'package:japa_counter/user_home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:japa_counter/view_mathras.dart';
import 'package:japa_counter/view_videos.dart';

class ViewApprovedRequestsPage extends StatefulWidget {
  const ViewApprovedRequestsPage({super.key, required this.title});
  final String title;

  @override
  State<ViewApprovedRequestsPage> createState() =>
      _ViewApprovedRequestsPageState();
}

class _ViewApprovedRequestsPageState extends State<ViewApprovedRequestsPage> {
  // ── Palette ───────────────────────────────────────────────────
  static const Color deepBrown    = Color(0xFF120800);
  static const Color richBrown    = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border       = Color(0xFF5C2D00);
  static const Color saffron      = Color(0xFFC87820);
  static const Color gold         = Color(0xFFF5C842);
  static const Color mutedGold    = Color(0xFFA06828);
  static const Color dimBrown     = Color(0xFF8B4A10);
  static const Color darkBrown    = Color(0xFF2A1200);

  // ── State ─────────────────────────────────────────────────────
  List<Map<String, dynamic>> _allGurus      = [];
  List<Map<String, dynamic>> _filteredGurus = [];
  bool   _isLoading   = true;
  String _searchValue = '';

  @override
  void initState() {
    super.initState();
    _fetchApprovedRequests();
  }

  // ── API: fetch approved requests ──────────────────────────────
  // Future<void> _fetchApprovedRequests() async {
  //   setState(() => _isLoading = true);
  //   try {
  //     final sh     = await SharedPreferences.getInstance();
  //     final url    = sh.getString('url')     ?? '';
  //     final imgUrl = sh.getString('img_url') ?? '';
  //     final lid    = sh.getString('lid')     ?? '';
  //
  //     final response = await http.post(
  //       Uri.parse('$url/user_view_approved_requests/'),
  //       body: {'lid': lid},
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       if (data['status'] == 'ok') {
  //         final List<Map<String, dynamic>> temp = [];
  //         for (var item in data['data']) {
  //           temp.add({
  //             'gid'         : item['gid'] ?? '',
  //             'GLID'    : item['GLID'] ?? '',
  //             'name'       : item['guru_name']        ?? '',
  //             'email'      : item['guru_email']       ?? '',
  //             'phone'      : item['guru_phone']       ?? '',
  //             'place'      : item['guru_place']       ?? '',
  //             'district'   : item['guru_district']    ?? '',
  //             'state'      : item['guru_state']       ?? '',
  //             'photo'      : imgUrl + (item['guru_photo'] ?? ''),
  //             'gender'     : item['guru_gender']      ?? '',
  //             'description': item['guru_description'] ?? '',
  //             'dob'        : item['guru_dob']         ?? '',
  //             'status'     : item['status']           ?? '',
  //             'req_date'   : item['req_date']         ?? '',
  //             'approved_on': item['apr_date']         ?? '',
  //           });
  //         }
  //         setState(() {
  //           _allGurus      = temp;
  //           _filteredGurus = temp;
  //         });
  //
  //         if (temp.isEmpty) {
  //           Fluttertoast.showToast(msg: 'No approved requests found');
  //         }
  //       } else {
  //         Fluttertoast.showToast(msg: data['message'] ?? 'No approved requests found');
  //       }
  //     } else {
  //       Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: 'Error: ${e.toString()}');
  //     debugPrint('Error fetching approved requests: $e');
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }

  Future<void> _fetchApprovedRequests() async {
    setState(() => _isLoading = true);
    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final imgUrl = sh.getString('img_url') ?? '';
      final token = sh.getString('token') ?? '';

      final response = await http.post(
        Uri.parse('$url/api/getapprovedusers/'),
        headers: {
          'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          final List<Map<String, dynamic>> temp = [];
          for (var item in data['data']) {
            temp.add({
              'gid': item['gid'] ?? '',
              'name': item['name'] ?? item['guru_name'] ?? '',
              'email': item['email'] ?? item['guru_email'] ?? '',
              'phone': item['phone'] ?? item['guru_phone'] ?? '',
              'place': item['place'] ?? item['guru_place'] ?? '',
              'district': item['district'] ?? item['guru_district'] ?? '',
              'state': item['state'] ?? item['guru_state'] ?? '',
              'photo': imgUrl + (item['photo'] ?? item['guru_photo'] ?? ''),
              'gender': item['gender'] ?? item['guru_gender'] ?? '',
              'description': item['description'] ?? item['guru_description'] ?? '',
              'dob': item['dob'] ?? item['guru_dob'] ?? '',
              'status': item['status'] ?? '',
              'approved_on': item['apr_date'] ?? item['approved_on'] ?? '',
            });
          }

          setState(() {
            _allGurus = temp;
            _filteredGurus = temp;
          });

          if (temp.isEmpty) {
            Fluttertoast.showToast(msg: 'No approved requests found');
          }
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'No approved requests found',
          );
        }
      } else {
        Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ── Search ────────────────────────────────────────────────────
  void _onSearch(String value) {
    setState(() {
      _searchValue   = value;
      _filteredGurus = _allGurus
          .where((g) => g['name']
          .toString()
          .toLowerCase()
          .contains(value.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: deepBrown,
        appBar: _buildAppBar(),
        body: _isLoading
            ? _buildLoader()
            : _filteredGurus.isEmpty
            ? _buildEmptyState()
            : _buildList(),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: richBrown,
      foregroundColor: gold,
      centerTitle: true,
      title: const Text(
        'My Gurus',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: 1),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [richBrown, deepBrown],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: mutedGold),
          tooltip: 'Refresh',
          onPressed: _fetchApprovedRequests,
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: TextField(
            onChanged: _onSearch,
            style: const TextStyle(color: gold, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search your gurus…',
              hintStyle: TextStyle(color: dimBrown.withOpacity(0.7), fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: dimBrown, size: 18),
              filled: true,
              fillColor: surfaceBrown,
              contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: border, width: 0.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                BorderSide(color: border.withOpacity(0.5), width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: saffron, width: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── List ──────────────────────────────────────────────────────
  Widget _buildList() {
    return RefreshIndicator(
      color: saffron,
      backgroundColor: surfaceBrown,
      onRefresh: _fetchApprovedRequests,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
        itemCount: _filteredGurus.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _buildOrnament('APPROVED GURUS · ${_filteredGurus.length}');
          return _buildGuruCard(_filteredGurus[index - 1]);
        },
      ),
    );
  }

  // ── Guru card ─────────────────────────────────────────────────
  Widget _buildGuruCard(Map<String, dynamic> guru) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withOpacity(0.5), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header row ───────────────────────
          ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: _buildAvatar(guru['photo'], radius: 26),
            title: Text(
              guru['name'],
              style: const TextStyle(
                  color: gold, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 3),
                _iconText(Icons.mail_outline_rounded,   guru['email']),
                _iconText(Icons.phone_outlined,          guru['phone']),
                if (guru['place'].toString().isNotEmpty)
                  _iconText(Icons.location_on_outlined,  guru['place']),
                if (guru['approved_on'].toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green.shade900.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.green.shade700.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded,
                            color: Colors.green.shade400, size: 11),
                        const SizedBox(width: 4),
                        Text(
                          'Approved  ${guru['approved_on']}',
                          style: TextStyle(
                              color: Colors.green.shade400, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.info_outline_rounded,
                  color: dimBrown, size: 20),
              onPressed: () => _showDetailSheet(guru),
            ),
          ),

          // ── Divider ──────────────────────────
          Container(height: 0.5, color: border.withOpacity(0.3),
              margin: const EdgeInsets.symmetric(horizontal: 14)),
          const SizedBox(height: 10),

          // ── Action buttons ───────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                // Videos
                Expanded(
                  child: _actionBtn(
                    icon    : Icons.play_circle_outline,
                    label   : 'Videos',
                    bgColor : const Color(0xFF1E0C00),
                    fgColor : saffron,
                    border  : border,
                    onTap   : () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('gid', guru['gid'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewVideosPage(title: '',)));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // Mantras
                Expanded(
                  child: _actionBtn(
                    icon    : Icons.music_note_outlined,
                    label   : 'Mantras',
                    bgColor : const Color(0xFF1E0C00),
                    fgColor : gold,
                    border  : border,
                    onTap   : () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('gid', guru['gid'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>CounterPage()));
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                // Chat
                Expanded(
                  child: _actionBtn(
                    icon    : Icons.chat_bubble_outline_rounded,
                    label   : 'Chat',
                    bgColor : const Color(0xFF0A1A2A),
                    fgColor : const Color(0xFF4FC3F7),
                    border  : const Color(0xFF1A4A6A),
                    onTap   : () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('agrname', guru['name'].toString());
                      sh.setString('toid', guru['GLID'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>MyChatPage(title: '',)));
                    },
                    glowColor: const Color(0xFF4FC3F7),
                  ),
                ),
                const SizedBox(width: 8),

                //review
                Expanded(
                  child: _actionBtn(
                    icon    : Icons.reviews,
                    label   : 'Review',
                    bgColor : const Color(0xFF1E0C00),
                    fgColor : gold,
                    border  : border,
                    onTap   : () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('gid', guru['gid'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>sendreview(title: '',)));
                    },
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }

  // ── Reusable action button ────────────────────────────────────
  Widget _actionBtn({
    required IconData icon,
    required String   label,
    required Color    bgColor,
    required Color    fgColor,
    required Color    border,
    required VoidCallback onTap,
    Color? glowColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: border, width: 0.6),
          boxShadow: glowColor != null
              ? [BoxShadow(
            color: glowColor.withOpacity(0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fgColor, size: 15),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    color: fgColor, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ── Detail bottom sheet ───────────────────────────────────────
  void _showDetailSheet(Map<String, dynamic> guru) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: surfaceBrown,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: border.withOpacity(0.5)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Avatar + name
            _buildAvatar(guru['photo'], radius: 38),
            const SizedBox(height: 14),
            Text(guru['name'],
                style: const TextStyle(
                    color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            if (guru['approved_on'].toString().isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_rounded,
                      color: Colors.green.shade400, size: 14),
                  const SizedBox(width: 4),
                  Text('Approved on ${guru['approved_on']}',
                      style: TextStyle(
                          color: Colors.green.shade400, fontSize: 12)),
                ],
              ),
            const SizedBox(height: 16),

            // Info grid
            _infoTile(Icons.mail_outline_rounded,  'Email',    guru['email']),
            _infoTile(Icons.phone_outlined,          'Phone',    guru['phone']),
            if (guru['place'].toString().isNotEmpty && guru['place'] != 'null')
              _infoTile(Icons.location_on_outlined,  'Place',    guru['place']),
            if (guru['district'].toString().isNotEmpty && guru['district'] != 'null')
              _infoTile(Icons.map_outlined,          'District', guru['district']),
            if (guru['state'].toString().isNotEmpty && guru['state'] != 'null')
              _infoTile(Icons.flag_outlined,         'State',    guru['state']),
            if (guru['gender'].toString().isNotEmpty && guru['gender'] != 'null')
              _infoTile(Icons.person_outline,        'Gender',   guru['gender']),
            if (guru['dob'].toString().isNotEmpty && guru['dob'] != 'null')
              _infoTile(Icons.cake_outlined,         'Date of Birth', guru['dob']),
            if (guru['description'].toString().isNotEmpty && guru['description'] != 'null') ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: darkBrown,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border.withOpacity(0.4)),
                ),
                child: Text(
                  guru['description'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: mutedGold,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      height: 1.5),
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Bottom sheet action buttons
            Row(
              children: [
                Expanded(
                  child: _actionBtn(
                    icon: Icons.play_circle_outline,
                    label: 'Videos',
                    bgColor: darkBrown,
                    fgColor: saffron,
                    border: border,
                    onTap: () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('gid', guru['gid'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewVideosPage(title: '',)));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionBtn(
                    icon: Icons.music_note_outlined,
                    label: 'Mantras',
                    bgColor: darkBrown,
                    fgColor: gold,
                    border: border,
                    onTap: () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('gid', guru['gid'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>CounterPage()));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionBtn(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Chat',
                    bgColor: const Color(0xFF0A1A2A),
                    fgColor: const Color(0xFF4FC3F7),
                    border: const Color(0xFF1A4A6A),
                    glowColor: const Color(0xFF4FC3F7),
                    onTap: () async {
                      SharedPreferences sh=await SharedPreferences.getInstance();
                      sh.setString('agrname', guru['name'].toString());
                      sh.setString('toid', guru['GLID'].toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>MyChatPage(title: '',)));
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────
  Widget _buildAvatar(String photoUrl, {double radius = 26}) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: saffron, width: 1.8),
        color: darkBrown,
      ),
      child: ClipOval(
        child: photoUrl.isNotEmpty && photoUrl != 'null'
            ? Image.network(photoUrl, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.person_outline_rounded, color: dimBrown, size: radius * 0.8))
            : Icon(Icons.person_outline_rounded, color: dimBrown, size: radius * 0.8),
      ),
    );
  }

  Widget _iconText(IconData icon, String text) {
    if (text.isEmpty || text == 'null') return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, color: dimBrown, size: 11),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: dimBrown, fontSize: 11),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    if (value.isEmpty || value == 'null') return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: mutedGold, size: 16),
          const SizedBox(width: 10),
          Text('$label  ',
              style: const TextStyle(color: dimBrown, fontSize: 12)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: gold, fontSize: 13, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _buildOrnament(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Row(
        children: [
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
          const SizedBox(width: 8),
          Container(width: 4, height: 4,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  fontSize: 9,
                  color: dimBrown,
                  letterSpacing: 2,
                  fontStyle: FontStyle.italic)),
          const SizedBox(width: 8),
          Container(width: 4, height: 4,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
        ],
      ),
    );
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: saffron, strokeWidth: 2),
          const SizedBox(height: 16),
          Text('Loading your gurus…',
              style: TextStyle(color: dimBrown.withOpacity(0.7), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🪔', style: TextStyle(fontSize: 42)),
          const SizedBox(height: 14),
          const Text('No Approved Requests',
              style: TextStyle(
                  color: gold, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            _searchValue.isNotEmpty
                ? 'No results for "$_searchValue"'
                : 'Your approved guru connections will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: dimBrown, fontSize: 13, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _fetchApprovedRequests,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: saffron,
              foregroundColor: deepBrown,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}