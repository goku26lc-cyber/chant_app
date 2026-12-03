import 'dart:convert';
import 'package:japa_counter/user_home.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ViewGuruPage extends StatefulWidget {
  const ViewGuruPage({super.key, required this.title});
  final String title;

  @override
  State<ViewGuruPage> createState() => _ViewGuruPageState();
}

class _ViewGuruPageState extends State<ViewGuruPage>
    with SingleTickerProviderStateMixin {

  // ── Palette ───────────────────────────────────────────────────
  static const Color deepBrown    = Color(0xFF120800);
  static const Color richBrown    = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border       = Color(0xFF5C2D00);
  static const Color saffron      = Color(0xFFC87820);
  static const Color gold         = Color(0xFFF5C842);
  static const Color mutedGold    = Color(0xFFA06828);
  static const Color dimBrown     = Color(0xFF8B4A10);

  // ── Tab controller ────────────────────────────────────────────
  late TabController _tabController;

  // ── Data ──────────────────────────────────────────────────────
  List<Map<String, dynamic>> users          = [];
  List<Map<String, dynamic>> filteredUsers  = [];

  // Tracks guru IDs where a request is being sent (shows loader)
  final Set<dynamic> _sendingRequest = {};

  // Tracks guru IDs that have already been requested this session
  final Set<dynamic> _requestedIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _fetchUsers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Fetch gurus ───────────────────────────────────────────────
  Future<void> _fetchUsers() async {
    try {
      final sh     = await SharedPreferences.getInstance();
      final url    = sh.getString('url')     ?? '';
      final imgUrl = sh.getString('img_url') ?? '';

      final response = await http.post(Uri.parse('$url/user_view_guru/'), body: {});
      final data     = json.decode(response.body);

      if (data['status'] == 'ok') {
        final List<Map<String, dynamic>> temp = [];
        for (var item in data['data']) {
          temp.add({
            'id'         : item['id'].toString(), // Convert to string
            'name'       : item['name']        ?? '',
            'email'      : item['email']       ?? '',
            'phone'      : item['phone']       ?? '',
            'place'      : item['place']       ?? '',
            'district'   : item['district']    ?? '',
            'post'       : item['post']        ?? '',
            'pin'        : item['pin']         ?? '',
            'photo'      : imgUrl + (item['photo'] ?? ''),
            'gender'     : item['gender']      ?? '',
            'dob'        : item['dob']         ?? '',
            'description': item['description'] ?? '',
            'state'      : item['state']       ?? '',
          });
        }
        setState(() {
          users        = temp;
          filteredUsers = temp;
        });
      }
    } catch (e) {
      debugPrint('Error fetching gurus: $e');
    }
  }

  // ── Search ────────────────────────────────────────────────────
  void _onSearch(String value) {
    setState(() {
      filteredUsers = users
          .where((u) => u['name']
          .toString()
          .toLowerCase()
          .contains(value.toLowerCase()))
          .toList();
    });
  }

  // Future<void> _sendRequest(Map<String, dynamic> guru) async {
  //   final confirmed = await showDialog<bool>(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       backgroundColor: surfaceBrown,
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(16),
  //         side: const BorderSide(color: border),
  //       ),
  //       title: Row(
  //         children: const [
  //           Icon(Icons.volunteer_activism, color: saffron, size: 28),
  //           SizedBox(width: 10),
  //           Text('Send Request',
  //               style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
  //         ],
  //       ),
  //       content: RichText(
  //         text: TextSpan(
  //           style: const TextStyle(color: dimBrown, fontSize: 14, height: 1.5),
  //           children: [
  //             const TextSpan(text: 'Do you want to send a discipleship request to\n'),
  //             TextSpan(
  //               text: guru['name'],
  //               style: const TextStyle(
  //                   color: gold, fontWeight: FontWeight.bold, fontSize: 15),
  //             ),
  //             const TextSpan(text: '?'),
  //           ],
  //         ),
  //       ),
  //       actionsAlignment: MainAxisAlignment.center,
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, false),
  //           style: TextButton.styleFrom(foregroundColor: dimBrown),
  //           child: const Text('Cancel'),
  //         ),
  //         ElevatedButton.icon(
  //           onPressed: () async {
  //             try {
  //               SharedPreferences sh = await SharedPreferences.getInstance();
  //
  //               String? url = sh.getString('url');
  //               String? userid = sh.getString('lid');
  //
  //               if (url == null || userid == null) {
  //                 Fluttertoast.showToast(msg: "Missing user data");
  //                 return;
  //               }
  //
  //               String guruid = guru['id'].toString();
  //
  //               final uri = Uri.parse('$url/user_send_request/');
  //
  //               final response = await http.post(
  //                 uri,
  //                 body: {
  //                   'gid': guruid,
  //                   'lid': userid,
  //                 },
  //               );
  //
  //               if (response.statusCode == 200) {
  //                 final data = jsonDecode(response.body);
  //
  //                 if (data['status'] == 'ok') {
  //                   Fluttertoast.showToast(msg: "Request Sent");
  //
  //                   Navigator.pushReplacement(
  //                     context,
  //                     MaterialPageRoute(
  //                       builder: (context) => HomePage(),
  //                     ),
  //                   );
  //                 } else {
  //                   Fluttertoast.showToast(
  //                     msg: data['status'].toString(),
  //                   );
  //                 }
  //               } else {
  //                 Fluttertoast.showToast(
  //                   msg: "Server Error ${response.statusCode}",
  //                 );
  //               }
  //             } catch (e) {
  //               Fluttertoast.showToast(
  //                 msg: "Error: $e",
  //               );
  //             }
  //           },
  //
  //           icon: const Icon(
  //             Icons.send_rounded,
  //             size: 16,
  //           ),
  //
  //           label: const Text('Send'),
  //
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: saffron,
  //             foregroundColor: deepBrown,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //           ),
  //         )
  //       ],
  //     ),
  //   );
  //
  //   if (confirmed != true) return;
  //
  //   // Mark as loading
  //   setState(() => _sendingRequest.add(guru['id']));
  //
  //   try {
  //     final sh  = await SharedPreferences.getInstance();
  //     final url = sh.getString('url') ?? '';
  //     final lid = sh.getString('lid') ?? '';
  //
  //     final response = await http.post(
  //       Uri.parse('$url/user_send_request/'),
  //       body: {
  //         'lid': lid,
  //         'guru_id': guru['id'].toString(), // Convert to string
  //       },
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final body = json.decode(response.body);
  //       if (body['status'] == 'ok') {
  //         setState(() => _requestedIds.add(guru['id']));
  //         Fluttertoast.showToast(
  //           msg: 'Request sent to ${guru['name']}!',
  //           backgroundColor: saffron,
  //           textColor: deepBrown,
  //           toastLength: Toast.LENGTH_LONG,
  //         );
  //       } else {
  //         Fluttertoast.showToast(
  //           msg: body['message'] ?? 'Request failed. Please try again.',
  //           backgroundColor: Colors.redAccent,
  //         );
  //       }
  //     } else {
  //       Fluttertoast.showToast(
  //         msg: 'Network error: ${response.statusCode}',
  //         backgroundColor: Colors.redAccent,
  //       );
  //     }
  //   } catch (e) {
  //     Fluttertoast.showToast(
  //       msg: 'Error: ${e.toString()}',
  //       backgroundColor: Colors.redAccent,
  //     );
  //   } finally {
  //     setState(() => _sendingRequest.remove(guru['id']));
  //   }
  // }

  Future<void> _sendRequest(Map<String, dynamic> guru) async {
    final guruId = guru['id'].toString();
    setState(() => _sendingRequest.add(guruId));

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';

      final response = await http.post(
        Uri.parse('$url/api/sendrequesttoguru/'),
        headers: {
          'Authorization': 'Token $token',
        },
        body: {
          'gid': guruId,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'ok') {
          setState(() => _requestedIds.add(guruId));
          Fluttertoast.showToast(msg: 'Request sent to ${guru['name']}!');
        } else {
          Fluttertoast.showToast(msg: data['message'] ?? 'Request failed');
        }
      } else {
        Fluttertoast.showToast(msg: 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      if (mounted) {
        setState(() => _sendingRequest.remove(guruId));
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────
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
        appBar: AppBar(
          backgroundColor: richBrown,
          foregroundColor: gold,
          centerTitle: true,
          title: const Text(
            'Guru List',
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
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: TextField(
                onChanged: _onSearch,
                style: const TextStyle(color: gold, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search guru…',
                  hintStyle: TextStyle(color: dimBrown.withOpacity(0.7), fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: dimBrown, size: 18),
                  filled: true,
                  fillColor: surfaceBrown,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: border, width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: border.withOpacity(0.5), width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: saffron, width: 1),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: filteredUsers.isEmpty
            ? _buildEmptyState('No gurus found')
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          itemCount: filteredUsers.length,
          itemBuilder: (context, index) {
            return _buildUserCard(filteredUsers[index]);
          },
        ),
      ),
    );
  }

  // ── GURU CARD ─────────────────────────────────────────────────
  Widget _buildUserCard(Map<String, dynamic> user) {
    final guruId      = user['id'];
    final isRequested = _requestedIds.contains(guruId);
    final isSending   = _sendingRequest.contains(guruId);

    return InkWell(
      onTap: () => _showFullDetailDialog(user),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: surfaceBrown,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border.withOpacity(0.4), width: 0.5),
        ),
        child: Column(
          children: [
            // ── Info row ─────────────────────────
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: saffron, width: 1.5),
                  color: const Color(0xFF2D1200),
                ),
                child: ClipOval(
                  child: user['photo'].toString().isNotEmpty
                      ? Image.network(user['photo'], fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.person_outline_rounded, color: dimBrown, size: 22))
                      : const Icon(Icons.person_outline_rounded, color: dimBrown, size: 22),
                ),
              ),
              title: Text(user['name'],
                  style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.mail_outline_rounded, color: dimBrown, size: 11),
                    const SizedBox(width: 4),
                    Expanded(child: Text(user['email'],
                        style: const TextStyle(color: dimBrown, fontSize: 11),
                        overflow: TextOverflow.ellipsis)),
                  ]),
                  Row(children: [
                    const Icon(Icons.phone_outlined, color: dimBrown, size: 11),
                    const SizedBox(width: 4),
                    Text(user['phone'],
                        style: const TextStyle(color: dimBrown, fontSize: 11)),
                  ]),
                  if (user['place'].toString().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, color: dimBrown, size: 11),
                      const SizedBox(width: 4),
                      Expanded(child: Text(user['place'],
                          style: const TextStyle(color: dimBrown, fontSize: 11),
                          overflow: TextOverflow.ellipsis)),
                    ]),
                  ],
                ],
              ),
            ),
            // ── Send Request button only ───────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSendRequestButton(
                      guruId    : guruId,
                      isRequested: isRequested,
                      isSending  : isSending,
                      onPressed  : isRequested || isSending
                          ? null
                          : () => _sendRequest(user),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FULL DETAIL DIALOG ────────────────────────────────────────
  void _showFullDetailDialog(Map<String, dynamic> user) {
    final isRequested = _requestedIds.contains(user['id']);
    final isSending   = _sendingRequest.contains(user['id']);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: surfaceBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 1.5),
        ),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: saffron, width: 2.5),
                    color: const Color(0xFF2D1200),
                  ),
                  child: ClipOval(
                    child: user['photo'].toString().isNotEmpty
                        ? Image.network(user['photo'], fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.person_outline_rounded, color: dimBrown, size: 50))
                        : const Icon(Icons.person_outline_rounded, color: dimBrown, size: 50),
                  ),
                ),
                const SizedBox(height: 16),

                // Name
                Text(
                  user['name'],
                  style: const TextStyle(
                    color: gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),

                // Divider
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  color: border.withOpacity(0.5),
                ),

                // Details Section
                _buildDetailRow(Icons.email_outlined, 'Email', user['email']),
                _buildDetailRow(Icons.phone_outlined, 'Phone', user['phone']),
                if (user['gender'].toString().isNotEmpty && user['gender'] != 'null')
                  _buildDetailRow(Icons.person_outline, 'Gender', user['gender']),
                if (user['dob'].toString().isNotEmpty && user['dob'] != 'null')
                  _buildDetailRow(Icons.cake_outlined, 'Date of Birth', user['dob']),
                if (user['place'].toString().isNotEmpty && user['place'] != 'null')
                  _buildDetailRow(Icons.location_on_outlined, 'Place', user['place']),
                if (user['district'].toString().isNotEmpty && user['district'] != 'null')
                  _buildDetailRow(Icons.location_city, 'District', user['district']),
                if (user['post'].toString().isNotEmpty && user['post'] != 'null')
                  _buildDetailRow(Icons.local_post_office, 'Post Office', user['post']),
                if (user['pin'].toString().isNotEmpty && user['pin'] != 'null')
                  _buildDetailRow(Icons.pin_drop, 'PIN Code', user['pin']),
                if (user['state'].toString().isNotEmpty && user['state'] != 'null')
                  _buildDetailRow(Icons.map_outlined, 'State', user['state']),

                // Description
                if (user['description'].toString().isNotEmpty && user['description'] != 'null') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D1200),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border.withOpacity(0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.description, color: saffron, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'About',
                              style: TextStyle(
                                color: saffron,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user['description'],
                          style: const TextStyle(
                            color: mutedGold,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: TextButton.styleFrom(
                          foregroundColor: dimBrown,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isRequested || isSending
                            ? null
                            : () {
                          Navigator.pop(ctx);
                          _sendRequest(user);
                        },
                        icon: Icon(
                          isRequested ? Icons.check_circle_outline : Icons.volunteer_activism,
                          size: 16,
                        ),
                        label: Text(
                          isRequested
                              ? 'Request Sent'
                              : isSending
                              ? 'Sending...'
                              : 'Send Request',
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRequested ? Colors.green.shade800 : saffron,
                          foregroundColor: isRequested ? Colors.white : deepBrown,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget for detail rows
  Widget _buildDetailRow(IconData icon, String label, String value) {
    if (value.isEmpty || value == 'null') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: saffron, size: 18),
          const SizedBox(width: 12),
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(
                color: dimBrown,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: gold,
                fontSize: 13,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  // ── Send Request button (3 states) ────────────────────────────
  Widget _buildSendRequestButton({
    required dynamic      guruId,
    required bool         isRequested,
    required bool         isSending,
    required VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: isRequested
              ? null
              : const LinearGradient(
            colors: [saffron, Color(0xFFA05810)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          color: isRequested ? Colors.green.shade800 : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isRequested ? Colors.green.shade600 : saffron,
            width: 0.5,
          ),
          boxShadow: isRequested
              ? null
              : [BoxShadow(color: saffron.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: isSending
              ? [
            const SizedBox(
              width: 12, height: 12,
              child: CircularProgressIndicator(
                color: deepBrown, strokeWidth: 1.5,
              ),
            ),
            const SizedBox(width: 5),
            const Text('Sending…',
                style: TextStyle(color: deepBrown, fontSize: 10, fontWeight: FontWeight.w600)),
          ]
              : [
            Icon(
              isRequested ? Icons.check_circle_outline : Icons.volunteer_activism,
              color: isRequested ? Colors.white : deepBrown,
              size: 14,
            ),
            const SizedBox(width: 5),
            Text(
              isRequested ? 'Request Sent' : 'Send Request',
              style: TextStyle(
                  color: isRequested ? Colors.white : deepBrown,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────
  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🪔', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(
                  color: dimBrown, fontSize: 14, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}