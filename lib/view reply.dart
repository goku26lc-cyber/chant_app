import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/send%20complaint.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:japa_counter/user_home.dart';

class ViewReplyPage extends StatefulWidget {
  const ViewReplyPage({super.key, required this.title});
  final String title;

  @override
  State<ViewReplyPage> createState() => _ViewReplyPageState();
}

class _ViewReplyPageState extends State<ViewReplyPage> {
  List<Map<String, dynamic>> _complaints = [];
  List<Map<String, dynamic>> _filteredComplaints = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedStatusFilter = 'All';

  final List<String> _statusFilters = ['All', 'pending', 'resolved', 'in-progress'];

  // ── Palette ───────────────────────────────────────────────────
  static const Color deepBrown    = Color(0xFF120800);
  static const Color richBrown    = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border       = Color(0xFF5C2D00);
  static const Color saffron      = Color(0xFFC87820);
  static const Color gold         = Color(0xFFF5C842);
  static const Color mutedGold    = Color(0xFFA06828);
  static const Color dimBrown     = Color(0xFF8B4A10);
  static const Color pendingColor = Color(0xFFFFA726);
  static const Color resolvedColor = Color(0xFF4CAF50);
  static const Color inProgressColor = Color(0xFF2196F3);
  static const Color successGreen = Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    _fetchReplies();
  }

  // ── Fetch Replies ─────────────────────────────────────────────
  // Future<void> _fetchReplies() async {
  //   setState(() {
  //     _isLoading = true;
  //     _hasError = false;
  //     _errorMessage = '';
  //   });
  //
  //   try {
  //     SharedPreferences sh = await SharedPreferences.getInstance();
  //     String? url = sh.getString('url');
  //     String? lid = sh.getString('lid');
  //
  //     print('=== Debug Info ===');
  //     print('URL: $url');
  //     print('LID: $lid');
  //
  //     if (url == null || lid == null) {
  //       setState(() {
  //         _hasError = true;
  //         _errorMessage = 'User data not found. Please login again.';
  //         _isLoading = false;
  //       });
  //       Fluttertoast.showToast(msg: 'User data not found. Please login again.');
  //       return;
  //     }
  //
  //     final response = await http.post(
  //       Uri.parse('$url/user_view_reply/'),
  //       body: {'lid': lid},
  //     );
  //
  //     print('Response status: ${response.statusCode}');
  //     print('Response body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       print('Parsed data: $data');
  //
  //       if (data['status'] == 'ok') {
  //         final List<dynamic> complaintsData = data['data'];
  //         print('Number of complaints: ${complaintsData.length}');
  //
  //         if (complaintsData.isEmpty) {
  //           setState(() {
  //             _complaints = [];
  //             _filteredComplaints = [];
  //             _isLoading = false;
  //           });
  //         } else {
  //           List<Map<String, dynamic>> tempList = [];
  //           for (var item in complaintsData) {
  //             tempList.add({
  //               'complaint': item['complaint']?.toString() ?? '',
  //               'date': item['date']?.toString() ?? '',
  //               'status': item['status']?.toString() ?? 'pending',
  //               'reply': item['reply']?.toString() ?? '',
  //             });
  //           }
  //
  //           setState(() {
  //             _complaints = tempList;
  //             _applyFilters();
  //             _isLoading = false;
  //           });
  //         }
  //       } else {
  //         setState(() {
  //           _hasError = true;
  //           _errorMessage = data['message'] ?? 'No complaints found';
  //           _isLoading = false;
  //         });
  //         Fluttertoast.showToast(msg: data['message'] ?? 'No complaints found');
  //       }
  //     } else {
  //       setState(() {
  //         _hasError = true;
  //         _errorMessage = 'Network error: ${response.statusCode}';
  //         _isLoading = false;
  //       });
  //       Fluttertoast.showToast(msg: 'Network error: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Error: $e');
  //     setState(() {
  //       _hasError = true;
  //       _errorMessage = 'Error: $e';
  //       _isLoading = false;
  //     });
  //     Fluttertoast.showToast(msg: 'Error: $e');
  //   }
  // }
  Future<void> _fetchReplies() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';

      if (url.isEmpty || token.isEmpty) {
        setState(() {
          _hasError = true;
          _errorMessage = 'User data not found. Please login again.';
          _isLoading = false;
        });
        Fluttertoast.showToast(msg: 'User data not found. Please login again.');
        return;
      }

      final response = await http.post(
        Uri.parse('$url/api/getcomplaints/'),
        headers: {
          'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          final List<dynamic> complaintsData = data['data'] ?? [];
          final List<Map<String, dynamic>> tempList = [];

          for (var item in complaintsData) {
            tempList.add({
              'complaint': item['complaint']?.toString() ?? '',
              'date': item['date']?.toString() ?? '',
              'status': item['status']?.toString() ?? 'pending',
              'reply': item['reply']?.toString() ?? '',
            });
          }

          setState(() {
            _complaints = tempList;
            _applyFilters();
            _isLoading = false;
          });
        } else {
          setState(() {
            _hasError = true;
            _errorMessage = data['message'] ?? 'No complaints found';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = 'Network error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }



  void _applyFilters() {
    setState(() {
      _filteredComplaints = _complaints.where((complaint) {
        // Apply status filter
        if (_selectedStatusFilter != 'All' && complaint['status'] != _selectedStatusFilter) {
          return false;
        }

        // Apply search filter
        if (_searchQuery.isNotEmpty) {
          final complaintText = complaint['complaint'].toString().toLowerCase();
          final replyText = complaint['reply'].toString().toLowerCase();
          return complaintText.contains(_searchQuery.toLowerCase()) ||
              replyText.contains(_searchQuery.toLowerCase());
        }

        return true;
      }).toList();

      // Sort by date (newest first) - handle date safely
      _filteredComplaints.sort((a, b) {
        try {
          DateTime dateA = DateTime.parse(a['date'].toString());
          DateTime dateB = DateTime.parse(b['date'].toString());
          return dateB.compareTo(dateA);
        } catch (e) {
          return 0;
        }
      });
    });
  }

  void _onSearch(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'No date';
    try {
      DateTime date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return resolvedColor;
      case 'in-progress':
        return inProgressColor;
      case 'pending':
      default:
        return pendingColor;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Icons.check_circle_outline;
      case 'in-progress':
        return Icons.hourglass_empty;
      case 'pending':
      default:
        return Icons.pending_outlined;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return 'Resolved';
      case 'in-progress':
        return 'In Progress';
      case 'pending':
      default:
        return 'Pending';
    }
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: WillPopScope(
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
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: mutedGold, size: 18),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              ),
            ),
            title: const Text(
              'Complaint Status',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                color: gold,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: saffron),
                onPressed: _fetchReplies,
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(height: 0.5, color: border),
            ),
          ),
          body: Column(
            children: [
              _buildSearchBar(),
              if (_complaints.isNotEmpty) _buildStatusFilter(),
              Expanded(
                child: _isLoading
                    ? _buildLoader()
                    : _hasError
                    ? _buildErrorState()
                    : _filteredComplaints.isEmpty
                    ? _buildEmptyState()
                    : _buildComplaintList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Search Bar ────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: TextField(
        onChanged: _onSearch,
        style: const TextStyle(color: gold, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search complaints or replies...',
          hintStyle: TextStyle(color: dimBrown.withOpacity(0.7), fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: dimBrown, size: 18),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.close_rounded, color: dimBrown, size: 16),
            onPressed: () {
              _searchQuery = '';
              _applyFilters();
            },
          )
              : null,
          filled: true,
          fillColor: surfaceBrown,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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
    );
  }

  // ── Status Filter ─────────────────────────────────────────────
  Widget _buildStatusFilter() {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _statusFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _statusFilters[index];
          final isSelected = _selectedStatusFilter == filter;

          return FilterChip(
            label: Text(
              filter == 'All' ? 'All' : filter.toUpperCase(),
              style: TextStyle(
                color: isSelected ? deepBrown : (filter == 'All' ? gold : _getStatusColor(filter)),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedStatusFilter = filter;
                _applyFilters();
              });
            },
            backgroundColor: surfaceBrown,
            selectedColor: _getStatusColor(filter),
            checkmarkColor: deepBrown,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected ? _getStatusColor(filter) : border,
                width: 0.5,
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Complaint List ────────────────────────────────────────────
  Widget _buildComplaintList() {
    return RefreshIndicator(
      color: saffron,
      backgroundColor: surfaceBrown,
      onRefresh: _fetchReplies,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
        itemCount: _filteredComplaints.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildHeader();
          }
          return _buildComplaintCard(_filteredComplaints[index - 1]);
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Row(
        children: [
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
          const SizedBox(width: 8),
          Container(width: 4, height: 4,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Text(
            'MY COMPLAINTS · ${_filteredComplaints.length}',
            style: const TextStyle(
              fontSize: 9,
              color: dimBrown,
              letterSpacing: 2.5,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 4, height: 4,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
        ],
      ),
    );
  }

  Widget _buildComplaintCard(Map<String, dynamic> complaint) {
    final status = complaint['status'].toString();
    final isResolved = status.toLowerCase() == 'resolved';
    final hasReply = complaint['reply'].toString().isNotEmpty &&
        complaint['reply'].toString() != 'pending' &&
        complaint['reply'].toString() != 'null';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border.withOpacity(0.4), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status and date
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            decoration: BoxDecoration(
              color: richBrown.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(status).withOpacity(0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getStatusIcon(status), color: _getStatusColor(status), size: 12),
                      const SizedBox(width: 4),
                      Text(
                        _getStatusText(status),
                        style: TextStyle(
                          color: _getStatusColor(status),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Icon(Icons.calendar_today_outlined, color: dimBrown, size: 12),
                const SizedBox(width: 4),
                Text(
                  _formatDate(complaint['date'].toString()),
                  style: const TextStyle(color: dimBrown, fontSize: 11),
                ),
              ],
            ),
          ),

          // Complaint content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.error_outline, color: saffron, size: 16),
                    const SizedBox(width: 8),
                    const Text(
                      'Your Complaint',
                      style: TextStyle(
                        color: mutedGold,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: deepBrown,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: border.withOpacity(0.3)),
                  ),
                  child: Text(
                    complaint['complaint'],
                    style: const TextStyle(
                      color: gold,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Reply section
                Row(
                  children: [
                    Icon(
                      hasReply ? Icons.reply_outlined : Icons.hourglass_empty,
                      color: hasReply ? successGreen : pendingColor,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      hasReply ? 'Admin Response' : 'Awaiting Response',
                      style: TextStyle(
                        color: hasReply ? successGreen : pendingColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (hasReply)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          isResolved ? resolvedColor.withOpacity(0.1) : inProgressColor.withOpacity(0.1),
                          Colors.transparent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: hasReply ? _getStatusColor(status).withOpacity(0.5) : border.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              color: _getStatusColor(status),
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Reply from Support',
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          complaint['reply'],
                          style: TextStyle(
                            color: isResolved ? resolvedColor : gold,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: deepBrown,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: border.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, color: pendingColor, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'We are reviewing your complaint. You will receive a response within 48 hours.',
                            style: TextStyle(
                              color: pendingColor.withOpacity(0.8),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Bottom action buttons (only for resolved complaints)
          if (isResolved)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SendComplaintPage(title: ''),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_comment_outlined, size: 16),
                      label: const Text('File New Complaint'),
                      style: TextButton.styleFrom(
                        foregroundColor: saffron,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
          Text(
            'Loading your complaints...',
            style: TextStyle(color: dimBrown.withOpacity(0.7), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: dimBrown, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _fetchReplies,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: saffron,
              foregroundColor: deepBrown,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📋', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          const Text(
            'No Complaints Found',
            style: TextStyle(
              color: gold,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'No results for "$_searchQuery"'
                : 'You haven\'t filed any complaints yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dimBrown,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SendComplaintPage(title: ''),
                ),
              );
            },
            icon: const Icon(Icons.add_comment_outlined, size: 16),
            label: const Text('File a Complaint'),
            style: ElevatedButton.styleFrom(
              backgroundColor: saffron,
              foregroundColor: deepBrown,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}