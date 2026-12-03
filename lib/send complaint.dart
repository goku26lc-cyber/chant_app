// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:japa_counter/user_home.dart';
//
// class SendComplaintPage extends StatefulWidget {
//   const SendComplaintPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<SendComplaintPage> createState() => _SendComplaintPageState();
// }
//
// class _SendComplaintPageState extends State<SendComplaintPage> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final TextEditingController _complaintController = TextEditingController();
//
//   bool _isSubmitting = false;
//   String _selectedComplaintType = 'General';
//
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
//   static const Color errorRed     = Color(0xFFE06030);
//   static const Color successGreen = Color(0xFF4CAF50);
//
//   // ── Submit Complaint ──────────────────────────────────────────
//   Future<void> _sendComplaint() async {
//     if (!_formKey.currentState!.validate()) {
//       Fluttertoast.showToast(msg: 'Please enter your complaint');
//       return;
//     }
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       String? lid = sh.getString('lid');
//
//       if (url == null || lid == null) {
//         Fluttertoast.showToast(msg: 'User data not found. Please login again.');
//         return;
//       }
//
//       final complaintText = '${_complaintController.text.trim()}';
//
//       final response = await http.post(
//         Uri.parse('$url/send_compliant/'),
//         body: {
//           'lid': lid,
//           'complaint': complaintText,
//         },
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           Fluttertoast.showToast(
//             msg: 'Complaint sent successfully!',
//             backgroundColor: successGreen,
//             textColor: Colors.white,
//           );
//
//           // Show success dialog before navigating back
//           _showSuccessDialog();
//         } else {
//           Fluttertoast.showToast(
//             msg: data['message'] ?? 'Failed to send complaint',
//             backgroundColor: errorRed,
//             textColor: Colors.white,
//           );
//         }
//       } else {
//         Fluttertoast.showToast(
//           msg: 'Network error: ${response.statusCode}',
//           backgroundColor: errorRed,
//           textColor: Colors.white,
//         );
//       }
//     } catch (e) {
//       Fluttertoast.showToast(
//         msg: 'Error: $e',
//         backgroundColor: errorRed,
//         textColor: Colors.white,
//       );
//     } finally {
//       setState(() {
//         _isSubmitting = false;
//       });
//     }
//   }
//
//   void _showSuccessDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => Dialog(
//         backgroundColor: surfaceBrown,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//           side: const BorderSide(color: successGreen, width: 1.5),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 70,
//                 height: 70,
//                 decoration: BoxDecoration(
//                   color: successGreen.withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.check_circle_outline,
//                   color: successGreen,
//                   size: 45,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'Complaint Submitted!',
//                 style: TextStyle(
//                   color: gold,
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               const Text(
//                 'We have received your complaint and will address it as soon as possible.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: dimBrown,
//                   fontSize: 14,
//                   height: 1.5,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () {
//                         Navigator.pop(ctx);
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => const HomePage()),
//                         );
//                       },
//                       style: OutlinedButton.styleFrom(
//                         foregroundColor: saffron,
//                         side: const BorderSide(color: saffron),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: const Text('Go to Home'),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pop(ctx);
//                         _complaintController.clear();
//                         setState(() {
//                           _selectedComplaintType = 'General';
//                         });
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: saffron,
//                         foregroundColor: deepBrown,
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: const Text('Submit Another'),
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
//   // ── Build ─────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: SystemUiOverlayStyle.light,
//       child: WillPopScope(
//         onWillPop: () async {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const HomePage()),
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
//               onPressed: () => Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const HomePage()),
//               ),
//             ),
//             title: const Text(
//               'Send Complaint',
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
//                   const SizedBox(height: 20),
//                   _buildInfoCard(),
//                   const SizedBox(height: 20),
//                   _buildSectionHeader('Complaint Details'),
//                   const SizedBox(height: 8),
//                   const SizedBox(height: 16),
//                   _buildComplaintInput(),
//                   const SizedBox(height: 24),
//                   _buildSubmitButton(),
//                   const SizedBox(height: 16),
//                   _buildNoteCard(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Info Card ─────────────────────────────────────────────────
//   Widget _buildInfoCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: border.withOpacity(0.5), width: 0.5),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: saffron.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Icon(Icons.info_outline, color: saffron, size: 24),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: const [
//                 Text(
//                   'How can we help?',
//                   style: TextStyle(
//                     color: gold,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   'Your feedback helps us improve. We\'ll respond to your complaint within 48 hours.',
//                   style: TextStyle(
//                     color: dimBrown,
//                     fontSize: 12,
//                     height: 1.4,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   // ── Complaint Input Field ─────────────────────────────────────
//   Widget _buildComplaintInput() {
//     return Container(
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: border.withOpacity(0.5), width: 0.5),
//       ),
//       child: TextFormField(
//         controller: _complaintController,
//         maxLines: 8,
//         minLines: 5,
//         style: const TextStyle(color: gold, fontSize: 14, height: 1.5),
//         decoration: InputDecoration(
//           hintText: 'Please describe your complaint in detail...\n\n'
//               'Include any relevant information that would help us address your concern.',
//           hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
//           prefixIcon: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Icon(Icons.edit_note_outlined, color: dimBrown, size: 22),
//           ),
//           border: InputBorder.none,
//           contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
//         ),
//         validator: (value) {
//           if (value == null || value.trim().isEmpty) {
//             return 'Please enter your complaint';
//           }
//           if (value.trim().length < 10) {
//             return 'Please provide more details (minimum 10 characters)';
//           }
//           return null;
//         },
//       ),
//     );
//   }
//
//   // ── Note Card ─────────────────────────────────────────────────
//   Widget _buildNoteCard() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: errorRed.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: errorRed.withOpacity(0.3), width: 0.5),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Icon(Icons.info_outline, color: errorRed, size: 16),
//           const SizedBox(width: 8),
//           Expanded(
//             child: const Text(
//               'Note: Please provide accurate information so we can address your concern effectively. All complaints are confidential.',
//               style: TextStyle(
//                 color: dimBrown,
//                 fontSize: 11,
//                 height: 1.4,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Helper Widgets ────────────────────────────────────────────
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
//           'We Value Your Feedback',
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
//     return Row(
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: const TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w500,
//             color: mutedGold,
//             letterSpacing: 2,
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Container(height: 0.5, color: border.withOpacity(0.3)),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: _isSubmitting ? null : _sendComplaint,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 0,
//         ),
//         child: _isSubmitting
//             ? const SizedBox(
//           height: 20,
//           width: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             color: deepBrown,
//           ),
//         )
//             : const Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.send_rounded, size: 18),
//             SizedBox(width: 8),
//             Text(
//               'Submit Complaint',
//               style: TextStyle(
//                 fontFamily: 'serif',
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 letterSpacing: 0.5,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _complaintController.dispose();
//     super.dispose();
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:japa_counter/user_home.dart';

class SendComplaintPage extends StatefulWidget {
  const SendComplaintPage({super.key, required this.title});
  final String title;

  @override
  State<SendComplaintPage> createState() => _SendComplaintPageState();
}

class _SendComplaintPageState extends State<SendComplaintPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _complaintController = TextEditingController();

  bool _isSubmitting = false;

  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);
  static const Color errorRed = Color(0xFFE06030);
  static const Color successGreen = Color(0xFF4CAF50);

  Future<void> _sendComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url');
      final token = sh.getString('token');

      if (url == null || url.isEmpty || token == null || token.isEmpty) {
        Fluttertoast.showToast(
          msg: 'User data not found. Please login again.',
          backgroundColor: errorRed,
          textColor: Colors.white,
        );
        return;
      }

      final response = await http.post(
        Uri.parse('$url/api/submitcomplaint/'),
        headers: {
          'Authorization': 'Token $token',
        },
        body: {
          'complaint': _complaintController.text.trim(),
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: 'Complaint sent successfully!',
          backgroundColor: successGreen,
          textColor: Colors.white,
        );
        if (mounted) {
          _showSuccessDialog();
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Failed to send complaint',
          backgroundColor: errorRed,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: errorRed,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: surfaceBrown,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: successGreen, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: successGreen.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: successGreen,
                  size: 45,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Complaint Submitted!',
                style: TextStyle(
                  color: gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'We have received your complaint and will address it as soon as possible.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dimBrown,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomePage()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: saffron,
                        side: const BorderSide(color: saffron),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Go to Home'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _complaintController.clear();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: saffron,
                        foregroundColor: deepBrown,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Submit Another'),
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
    _complaintController.dispose();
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
              'Send Complaint',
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
                  const SizedBox(height: 20),
                  _buildInfoCard(),
                  const SizedBox(height: 20),
                  _buildSectionHeader('Complaint Details'),
                  const SizedBox(height: 16),
                  _buildComplaintInput(),
                  const SizedBox(height: 24),
                  _buildSubmitButton(),
                  const SizedBox(height: 16),
                  _buildNoteCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border.withOpacity(0.5), width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: saffron.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.info_outline, color: saffron, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How can we help?',
                  style: TextStyle(
                    color: gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your feedback helps us improve. We will respond to your complaint within 48 hours.',
                  style: TextStyle(
                    color: dimBrown,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintInput() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withOpacity(0.5), width: 0.5),
      ),
      child: TextFormField(
        controller: _complaintController,
        maxLines: 8,
        minLines: 5,
        style: const TextStyle(color: gold, fontSize: 14, height: 1.5),
        decoration: InputDecoration(
          hintText: 'Please describe your complaint in detail...',
          hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.edit_note_outlined, color: dimBrown, size: 22),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your complaint';
          }
          if (value.trim().length < 10) {
            return 'Please provide more details (minimum 10 characters)';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: errorRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: errorRed.withOpacity(0.3), width: 0.5),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: errorRed, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Note: Please provide accurate information so we can address your concern effectively. All complaints are confidential.',
              style: TextStyle(
                color: dimBrown,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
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
          'We Value Your Feedback',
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
    return Row(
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
          child: Container(height: 0.5, color: border.withOpacity(0.3)),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _sendComplaint,
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: deepBrown,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              'Submit Complaint',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}