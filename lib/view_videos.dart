import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/view%20approved%20request.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ViewVideosPage extends StatefulWidget {
  const ViewVideosPage({super.key, required this.title});
  final String title;

  @override
  State<ViewVideosPage> createState() => _ViewVideosPageState();
}

class _ViewVideosPageState extends State<ViewVideosPage> {

  // ── Palette ───────────────────────────────────────────────────
  static const Color deepBrown    = Color(0xFF120800);
  static const Color richBrown    = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border       = Color(0xFF5C2D00);
  static const Color saffron      = Color(0xFFC87820);
  static const Color gold         = Color(0xFFF5C842);
  static const Color mutedGold    = Color(0xFFA06828);
  static const Color dimBrown     = Color(0xFF8B4A10);

  List<Map<String, dynamic>> videos         = [];
  List<Map<String, dynamic>> filteredVideos = [];
  String _searchValue = '';
  bool   _loading     = true;

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchVideos() async {
    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final token = sh.getString('token') ?? '';
      final videoBaseUrl = sh.getString('video_url') ?? sh.getString('img_url') ?? '';
      final gid = sh.getString('gid') ?? '';

      if (url.isEmpty || token.isEmpty || gid.isEmpty) {
        setState(() => _loading = false);
        Fluttertoast.showToast(msg: 'Missing login data');
        return;
      }

      final response = await http.post(
        Uri.parse('$url/api/get-guru-videos/'),
        headers: {'Authorization': 'Token $token'},
        body: {'gid': gid},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'ok') {
          final temp = <Map<String, dynamic>>[];
          for (final item in data['data']) {
            final videoPath = item['video']?.toString() ?? '';
            final videoUrl = videoPath.startsWith('http')
                ? videoPath
                : videoBaseUrl + videoPath;

            temp.add({
              'id': item['id'] ?? '',
              'title': item['title'] ?? '',
              'description': item['description'] ?? '',
              'video_url': videoUrl,
            });
          }

          setState(() {
            videos = temp;
            filteredVideos = temp;
            _loading = false;
          });
        } else {
          setState(() => _loading = false);
          Fluttertoast.showToast(msg: data['message'] ?? 'Server error');
        }
      } else {
        setState(() => _loading = false);
        Fluttertoast.showToast(msg: 'HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _loading = false);
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  // Future<void> _fetchVideos() async {
  //   try {
  //     SharedPreferences sh = await SharedPreferences.getInstance();
  //     String url    = sh.getString('url')     ?? '';
  //     String imgUrl = sh.getString('img_url') ?? '';
  //     String gid = sh.getString('gid').toString();
  //
  //     print('Fetching videos from: $url/user_view_video/');
  //     print('GID: $gid');
  //
  //     var response = await http.post(
  //       Uri.parse('$url/user_view_video/'),
  //       body: {'gid': gid},
  //     ).timeout(Duration(seconds: 30)); // Add timeout
  //
  //     print('Response status: ${response.statusCode}');
  //     print('Response body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       var data = json.decode(response.body);
  //
  //       if (data['status'] == 'ok') {
  //         List<Map<String, dynamic>> temp = [];
  //
  //         for (var item in data['data']) {
  //           // Get the video URL - ensure it's a full URL
  //           String videoPath = item['video']?.toString() ?? '';
  //           String videoUrl = videoPath.startsWith('http')
  //               ? videoPath
  //               : imgUrl + videoPath;
  //
  //           print('Video URL: $videoUrl');
  //
  //           temp.add({
  //             'id': item['id'] ?? '',
  //             'title': item['title'] ?? '',
  //             'description': item['description'] ?? '',
  //             'video_url': videoUrl,
  //           });
  //         }
  //
  //         setState(() {
  //           videos = temp;
  //           filteredVideos = temp;
  //           _loading = false;
  //         });
  //
  //         if (temp.isEmpty) {
  //           Fluttertoast.showToast(msg: 'No videos found for this guru');
  //         } else {
  //           Fluttertoast.showToast(msg: 'Found ${temp.length} videos');
  //         }
  //       } else {
  //         Fluttertoast.showToast(msg: 'Server returned error status');
  //         setState(() => _loading = false);
  //       }
  //     } else {
  //       Fluttertoast.showToast(msg: 'HTTP Error: ${response.statusCode}');
  //       setState(() => _loading = false);
  //     }
  //   } catch (e) {
  //     print('Error in _fetchVideos: $e');
  //     Fluttertoast.showToast(msg: 'Error: $e');
  //     setState(() => _loading = false);
  //   }
  // }

  void _onSearch(String value) {
    setState(() {
      _searchValue = value;
      _applyFilters();
    });
  }

  void _applyFilters() {
    filteredVideos = videos.where((v) {
      final matchSearch = _searchValue.isEmpty ||
          v['title'].toString().toLowerCase()
              .contains(_searchValue.toLowerCase()) ||
          v['description'].toString().toLowerCase()
              .contains(_searchValue.toLowerCase());
      return matchSearch;
    }).toList();
  }

  Future<void> _playVideo(String videoUrl, String title) async {
    if (videoUrl.isEmpty) {
      Fluttertoast.showToast(msg: 'Video URL not available');
      return;
    }

    print('Attempting to play video: $videoUrl');

    try {
      Uri uri = Uri.parse(videoUrl);

      // Check if the URL can be launched
      if (await canLaunchUrl(uri)) {
        print('Can launch URL, attempting to open...');
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        print('Cannot launch URL: $videoUrl');
        // Show dialog with URL for debugging
        _showVideoUrlDialog(videoUrl);
      }
    } catch (e) {
      print('Error opening video: $e');
      Fluttertoast.showToast(msg: 'Error opening video: $e');
      _showVideoUrlDialog(videoUrl);
    }
  }

  void _showVideoUrlDialog(String videoUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceBrown,
        title: Text('Cannot Open Video', style: TextStyle(color: gold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Video URL:', style: TextStyle(color: mutedGold)),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: deepBrown,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                videoUrl,
                style: TextStyle(color: gold, fontSize: 12),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'This video cannot be opened automatically. You can copy the URL and open it manually in a browser.',
              style: TextStyle(color: mutedGold, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: saffron)),
          ),
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: videoUrl));
              Fluttertoast.showToast(msg: 'URL copied to clipboard');
              Navigator.pop(context);
            },
            child: Text('Copy URL', style: TextStyle(color: saffron)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '',)),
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
                MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '',)),
              ),
            ),
            title: const Column(
              children: [
                Text(
                  'Devotional Videos',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 18,
                    color: gold,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'YATHISHA BLISS',
                  style: TextStyle(
                    fontSize: 9,
                    color: mutedGold,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(height: 0.5, color: border),
            ),
          ),
          body: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: _loading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: saffron,
                    strokeWidth: 2,
                  ),
                )
                    : filteredVideos.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                  color: saffron,
                  backgroundColor: richBrown,
                  onRefresh: _fetchVideos,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 30),
                    itemCount: filteredVideos.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildOrnament('DEVOTIONAL VIDEOS');
                      }
                      return _buildVideoCard(filteredVideos[index - 1]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Search bar ────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      color: richBrown,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: gold, fontSize: 13),
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: 'Search videos...',
          hintStyle: TextStyle(color: border.withOpacity(0.7), fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: dimBrown, size: 18),
          suffixIcon: _searchValue.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.close_rounded, color: dimBrown, size: 16),
            onPressed: () {
              _searchCtrl.clear();
              _onSearch('');
            },
          )
              : null,
          filled: true,
          fillColor: surfaceBrown,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: border, width: 0.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: border, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: saffron, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),
    );
  }

  // ── Ornament ──────────────────────────────────────────────────
  Widget _buildOrnament(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Row(
        children: [
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
          const SizedBox(width: 8),
          Container(width: 4, height: 4, decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 9, color: dimBrown, letterSpacing: 2.5, fontStyle: FontStyle.italic)),
          const SizedBox(width: 8),
          Container(width: 4, height: 4, decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.3))),
        ],
      ),
    );
  }

  // ── Video card ────────────────────────────────────────────────
  Widget _buildVideoCard(Map<String, dynamic> video) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withOpacity(0.4), width: 0.5),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Info ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video['title'],
                  style: const TextStyle(
                    color: gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 8),
                if (video['description'].toString().isNotEmpty)
                  Text(
                    video['description'],
                    style: TextStyle(color: mutedGold, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 12),

                // Watch button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _playVideo(video['video_url'], video['title']),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text(
                      'Watch Now',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: saffron,
                      foregroundColor: deepBrown,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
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

  // ── Empty state ───────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text('🪔', style: TextStyle(fontSize: 40)),
          SizedBox(height: 12),
          Text(
            'No videos found',
            style: TextStyle(
              color: dimBrown,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}