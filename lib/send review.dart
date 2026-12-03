// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:japa_counter/user_home.dart';
// import 'package:japa_counter/view%20approved%20request.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// class sendreview extends StatefulWidget {
//   const sendreview({super.key, required this.title});
//   final String title;
//
//   @override
//   State<sendreview> createState() => _sendreviewState();
// }
//
// class _sendreviewState extends State<sendreview> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final _nameCtrl = TextEditingController();
//   final _ratingctrl = TextEditingController();
//
//   // Rating state
//   int _selectedRating = 0;
//   double _hoverRating = 0;
//
//   // ── Palette ───────────────────────────────────────────────────
//   static const Color deepBrown    = Color(0xFF120800);
//   static const Color richBrown    = Color(0xFF1A0800);
//   static const Color surfaceBrown = Color(0xFF1A0D00);
//   static const Color border       = Color(0xFF5C2D00);
//   static const Color saffron      = Color(0xFFC87820);
//   static const Color gold         = Color(0xFFF5C842);
//   static const Color mutedGold    = Color(0xFFA06828);
//   static const Color dimBrown     = Color(0xFF8B4A10);
//   static const Color starColor    = Color(0xFFFFD700);
//
//   // ── Submit ────────────────────────────────────────────────────
//   Future<void> _sendData() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? gid = sh.getString('gid');
//     String? lid = sh.getString('lid');
//     if (url == null) {
//       Fluttertoast.showToast(msg: 'Server URL not found.');
//       return;
//     }
//
//     final uri = Uri.parse('$url/send_review_guru/');
//     var request = http.MultipartRequest('POST', uri);
//     request.fields['review'] = _nameCtrl.text.trim();
//     request.fields['rating'] = _selectedRating.toString();
//     request.fields['gid'] = gid.toString();
//     request.fields['lid'] = lid.toString();
//
//     try {
//       var response = await request.send();
//       var respStr  = await response.stream.bytesToString();
//       var data     = jsonDecode(respStr);
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: 'Review sent successfully.');
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomePage()),
//         );
//       } else {
//         Fluttertoast.showToast(msg: data['message'] ?? 'Failed to send review');
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Error: $e');
//     }
//   }
//
//   // ── Build ─────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: SystemUiOverlayStyle.light,
//       child: WillPopScope(
//         onWillPop: () async {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '',)),
//           );
//           return false;
//         },
//         child: Scaffold(
//           backgroundColor: deepBrown,
//           appBar: AppBar(
//             backgroundColor: richBrown,
//             elevation: 0,
//             centerTitle: true,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios_new_rounded,
//                   color: mutedGold, size: 18),
//               onPressed: () {
//                 Navigator.pushReplacement(
//                   context,
//                   MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '',)),
//                 );
//               }
//             ),
//             title: const Text(
//               'Write a Review',
//               style: TextStyle(
//                 fontFamily: 'serif',
//                 fontSize: 18,
//                 color: gold,
//                 fontWeight: FontWeight.w500,
//                 letterSpacing: 0.5,
//               ),
//             ),
//             bottom: PreferredSize(
//               preferredSize: const Size.fromHeight(0.5),
//               child: Container(height: 0.5, color: border),
//             ),
//           ),
//           body: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(18, 20, 18, 36),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildOrnament(),
//                   const SizedBox(height: 4),
//                   _buildSectionHeader('Your Review'),
//                   _buildRatingSection(),
//                   const SizedBox(height: 20),
//                   _buildField(
//                     label: 'Your Review',
//                     child: _buildReviewInput(
//                       controller: _nameCtrl,
//                       hint: 'Share your experience with the guru...',
//                       icon: Icons.reviews,
//                       maxLines: 5,
//                       validator: (v) =>
//                       (v == null || v.trim().isEmpty) ? 'Review is required' : null,
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//                   _buildSubmitButton(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Rating Section ────────────────────────────────────────────
//   Widget _buildRatingSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: border.withOpacity(0.5), width: 0.5),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'RATING',
//             style: TextStyle(
//               fontSize: 10,
//               color: dimBrown,
//               letterSpacing: 1.2,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(5, (index) {
//               return GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     _selectedRating = index + 1;
//                   });
//                 },
//                 onTapDown: (details) {
//                   setState(() {
//                     _hoverRating = index + 1.0;
//                   });
//                 },
//                 onTapCancel: () {
//                   setState(() {
//                     _hoverRating = 0;
//                   });
//                 },
//                 child: MouseRegion(
//                   onEnter: (_) {
//                     setState(() {
//                       _hoverRating = index + 1.0;
//                     });
//                   },
//                   onExit: (_) {
//                     setState(() {
//                       _hoverRating = 0;
//                     });
//                   },
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     margin: const EdgeInsets.symmetric(horizontal: 4),
//                     child: Icon(
//                       _getStarIcon(index + 1),
//                       color: _getStarColor(index + 1),
//                       size: 40,
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//           const SizedBox(height: 12),
//           Center(
//             child: Text(
//               _getRatingText(),
//               style: TextStyle(
//                 color: saffron,
//                 fontSize: 13,
//                 fontStyle: FontStyle.italic,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_selectedRating > 0)
//             Center(
//               child: Container(
//                 margin: const EdgeInsets.only(top: 8),
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: saffron.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: saffron.withOpacity(0.5)),
//                 ),
//                 child: Text(
//                   '⭐ $_selectedRating / 5',
//                   style: const TextStyle(
//                     color: gold,
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   IconData _getStarIcon(int starNumber) {
//     if (_hoverRating >= starNumber) {
//       return Icons.star_rounded;
//     } else if (_selectedRating >= starNumber) {
//       return Icons.star_rounded;
//     } else if (_selectedRating >= starNumber - 0.5) {
//       return Icons.star_half_rounded;
//     }
//     return Icons.star_border_rounded;
//   }
//
//   Color _getStarColor(int starNumber) {
//     if (_hoverRating >= starNumber) {
//       return starColor;
//     } else if (_selectedRating >= starNumber) {
//       return starColor;
//     }
//     return dimBrown;
//   }
//
//   String _getRatingText() {
//     switch (_selectedRating) {
//       case 1:
//         return 'Poor - Needs improvement';
//       case 2:
//         return 'Fair - Below expectations';
//       case 3:
//         return 'Good - Satisfactory';
//       case 4:
//         return 'Very Good - Impressive';
//       case 5:
//         return 'Excellent - Outstanding! 🌟';
//       default:
//         return 'Tap a star to rate your experience';
//     }
//   }
//
//   // ── Helper Widgets ────────────────────────────────────────────
//
//   Widget _buildOrnament() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(width: 48, height: 0.5, color: border),
//         const SizedBox(width: 8),
//         Container(width: 5, height: 5,
//             decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
//         const SizedBox(width: 6),
//         const Text(
//           'Share Your Experience',
//           style: TextStyle(
//             fontFamily: 'serif',
//             fontStyle: FontStyle.italic,
//             fontSize: 13,
//             color: dimBrown,
//             letterSpacing: 1,
//           ),
//         ),
//         const SizedBox(width: 6),
//         Container(width: 5, height: 5,
//             decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron)),
//         const SizedBox(width: 8),
//         Container(width: 48, height: 0.5, color: border),
//       ],
//     );
//   }
//
//   Widget _buildSectionHeader(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 10, bottom: 12),
//       child: Row(
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: const TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//               color: mutedGold,
//               letterSpacing: 2,
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Container(height: 0.5, color: const Color(0xFF5C2D0030)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildField({required String label, required Widget child}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: const TextStyle(
//               fontSize: 10,
//               color: dimBrown,
//               letterSpacing: 1.2,
//             ),
//           ),
//           const SizedBox(height: 5),
//           child,
//         ],
//       ),
//     );
//   }
//
//   InputDecoration _inputDecoration({
//     required String hint,
//     IconData? icon,
//     Widget? suffixWidget,
//   }) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
//       filled: true,
//       fillColor: surfaceBrown,
//       suffixIcon: suffixWidget ??
//           (icon != null ? Icon(icon, color: dimBrown, size: 17) : null),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: border, width: 0.5),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: border, width: 0.5),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: saffron, width: 1),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: Color(0xFF8B1A00), width: 0.5),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: Color(0xFF8B1A00), width: 1),
//       ),
//       errorStyle: const TextStyle(color: Color(0xFFE06030), fontSize: 11),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//     );
//   }
//
//   Widget _buildReviewInput({
//     required TextEditingController controller,
//     required String hint,
//     IconData? icon,
//     int maxLines = 1,
//     TextInputType keyboardType = TextInputType.text,
//     List<TextInputFormatter>? inputFormatters,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       inputFormatters: inputFormatters,
//       maxLines: maxLines,
//       style: const TextStyle(color: gold, fontSize: 13),
//       decoration: _inputDecoration(hint: hint, icon: icon),
//       validator: validator,
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: () {
//           if (_selectedRating == 0) {
//             Fluttertoast.showToast(msg: 'Please select a rating');
//             return;
//           }
//           if (_formKey.currentState!.validate()) {
//             _sendData();
//           } else {
//             Fluttertoast.showToast(msg: 'Please enter your review');
//           }
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 0,
//         ),
//         child: const Text(
//           'Submit Review',
//           style: TextStyle(
//             fontFamily: 'serif',
//             fontSize: 16,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 0.5,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _ratingctrl.dispose();
//     super.dispose();
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/user_home.dart';
import 'package:japa_counter/view%20approved%20request.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class sendreview extends StatefulWidget {
  const sendreview({super.key, required this.title});
  final String title;

  @override
  State<sendreview> createState() => _sendreviewState();
}

class _sendreviewState extends State<sendreview> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _reviewCtrl = TextEditingController();

  int _selectedRating = 0;
  double _hoverRating = 0;

  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);
  static const Color starColor = Color(0xFFFFD700);

  Future<void> _sendData() async {
    final sh = await SharedPreferences.getInstance();
    final url = sh.getString('url');
    final gid = sh.getString('gid');

    if (url == null || url.isEmpty) {
      Fluttertoast.showToast(msg: 'Server URL not found.');
      return;
    }

    if (gid == null || gid.isEmpty) {
      Fluttertoast.showToast(msg: 'Guru data not found.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$url/api/reviewguru/'),
        body: {
          'gid': gid,
          'review': _reviewCtrl.text.trim(),
          'rating': _selectedRating.toString(),
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: 'Review sent successfully.');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Failed to send review',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '')),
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
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ViewApprovedRequestsPage(title: '')),
                );
              },
            ),
            title: const Text(
              'Write a Review',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                color: gold,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(height: 0.5, color: border),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 36),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrnament(),
                  const SizedBox(height: 4),
                  _buildSectionHeader('Your Review'),
                  _buildRatingSection(),
                  const SizedBox(height: 20),
                  _buildField(
                    label: 'Your Review',
                    child: _buildReviewInput(
                      controller: _reviewCtrl,
                      hint: 'Share your experience with the guru...',
                      icon: Icons.reviews,
                      maxLines: 5,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Review is required' : null,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border.withOpacity(0.5), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RATING',
            style: TextStyle(fontSize: 10, color: dimBrown, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => setState(() => _selectedRating = index + 1),
                onTapDown: (_) => setState(() => _hoverRating = index + 1.0),
                onTapCancel: () => setState(() => _hoverRating = 0),
                child: MouseRegion(
                  onEnter: (_) => setState(() => _hoverRating = index + 1.0),
                  onExit: (_) => setState(() => _hoverRating = 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      _getStarIcon(index + 1),
                      color: _getStarColor(index + 1),
                      size: 40,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _getRatingText(),
              style: const TextStyle(
                color: saffron,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStarIcon(int starNumber) {
    if (_hoverRating >= starNumber || _selectedRating >= starNumber) {
      return Icons.star_rounded;
    }
    return Icons.star_border_rounded;
  }

  Color _getStarColor(int starNumber) {
    if (_hoverRating >= starNumber || _selectedRating >= starNumber) {
      return starColor;
    }
    return dimBrown;
  }

  String _getRatingText() {
    switch (_selectedRating) {
      case 1:
        return 'Poor - Needs improvement';
      case 2:
        return 'Fair - Below expectations';
      case 3:
        return 'Good - Satisfactory';
      case 4:
        return 'Very Good - Impressive';
      case 5:
        return 'Excellent - Outstanding! 🌟';
      default:
        return 'Tap a star to rate your experience';
    }
  }

  Widget _buildOrnament() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 48, height: 0.5, color: border),
        const SizedBox(width: 8),
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
        ),
        const SizedBox(width: 6),
        const Text(
          'Share Your Experience',
          style: TextStyle(
            fontFamily: 'serif',
            fontStyle: FontStyle.italic,
            fontSize: 13,
            color: dimBrown,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
        ),
        const SizedBox(width: 8),
        Container(width: 48, height: 0.5, color: border),
      ],
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: mutedGold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(height: 0.5, color: const Color(0xFF5C2D0030)),
          ),
        ],
      ),
    );
  }

  Widget _buildField({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              color: dimBrown,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
      filled: true,
      fillColor: surfaceBrown,
      suffixIcon: icon != null ? Icon(icon, color: dimBrown, size: 17) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: saffron, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF8B1A00), width: 0.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF8B1A00), width: 1),
      ),
      errorStyle: const TextStyle(color: Color(0xFFE06030), fontSize: 11),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    );
  }

  Widget _buildReviewInput({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: gold, fontSize: 13),
      decoration: _inputDecoration(hint: hint, icon: icon),
      validator: validator,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (_selectedRating == 0) {
            Fluttertoast.showToast(msg: 'Please select a rating');
            return;
          }
          if (_formKey.currentState!.validate()) {
            _sendData();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Submit Review',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}