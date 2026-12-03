// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:japa_counter/login.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// class ForgotPasswordPage extends StatefulWidget {
//   const ForgotPasswordPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
// }
//
// class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final TextEditingController _emailController = TextEditingController();
//
//   bool _isLoading = false;
//   bool _emailSent = false;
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
//   static const Color successGreen = Color(0xFF4CAF50);
//   static const Color errorRed     = Color(0xFFE06030);
//
//   // ── Send Reset Link ───────────────────────────────────────────
//   Future<void> _sendResetLink() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//
//       if (url == null) {
//         Fluttertoast.showToast(
//           msg: 'Server URL not found.',
//           backgroundColor: errorRed,
//           textColor: Colors.white,
//         );
//         setState(() {
//           _isLoading = false;
//         });
//         return;
//       }
//
//       final response = await http.post(
//         Uri.parse('$url/forgot_password/'),
//         body: {
//           'email': _emailController.text.trim(),
//         },
//       );
//
//       print('Response status: ${response.statusCode}');
//       print('Response body: ${response.body}');
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           setState(() {
//             _emailSent = true;
//             _isLoading = false;
//           });
//           Fluttertoast.showToast(
//             msg: data['message'] ?? 'Password reset link sent to your email!',
//             backgroundColor: successGreen,
//             textColor: Colors.white,
//             toastLength: Toast.LENGTH_LONG,
//           );
//         } else {
//           setState(() {
//             _isLoading = false;
//           });
//           Fluttertoast.showToast(
//             msg: data['message'] ?? 'Email not found. Please try again.',
//             backgroundColor: errorRed,
//             textColor: Colors.white,
//           );
//         }
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//         Fluttertoast.showToast(
//           msg: 'Network error: ${response.statusCode}',
//           backgroundColor: errorRed,
//           textColor: Colors.white,
//         );
//       }
//     } catch (e) {
//       print('Error: $e');
//       setState(() {
//         _isLoading = false;
//       });
//       Fluttertoast.showToast(
//         msg: 'Error: $e',
//         backgroundColor: errorRed,
//         textColor: Colors.white,
//       );
//     }
//   }
//
//   String? _validateEmail(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Please enter your email address';
//     }
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//     if (!emailRegex.hasMatch(value.trim())) {
//       return 'Please enter a valid email address';
//     }
//     return null;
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
//             MaterialPageRoute(builder: (_) => const MyLoginPage(title: '',)),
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
//                 MaterialPageRoute(builder: (_) => const MyLoginPage(title: '',)),
//               ),
//             ),
//             title: const Text(
//               'Forgot Password',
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
//             padding: const EdgeInsets.fromLTRB(20, 40, 20, 36),
//             child: _emailSent ? _buildSuccessWidget() : _buildForm(),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildForm() {
//     return Form(
//       key: _formKey,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildOrnament(),
//           const SizedBox(height: 30),
//           _buildInfoCard(),
//           const SizedBox(height: 30),
//           _buildSectionHeader('Reset Password'),
//           const SizedBox(height: 16),
//           _buildEmailField(),
//           const SizedBox(height: 30),
//           _buildSubmitButton(),
//           const SizedBox(height: 20),
//           _buildBackToLogin(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSuccessWidget() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 100,
//           height: 100,
//           decoration: BoxDecoration(
//             color: successGreen.withOpacity(0.2),
//             shape: BoxShape.circle,
//           ),
//           child: const Icon(
//             Icons.email_outlined,
//             color: successGreen,
//             size: 50,
//           ),
//         ),
//         const SizedBox(height: 24),
//         const Text(
//           'Check Your Email',
//           style: TextStyle(
//             color: gold,
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 16),
//         Text(
//           'We have sent a password reset link to\n${_emailController.text.trim()}',
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             color: dimBrown,
//             fontSize: 14,
//             height: 1.5,
//           ),
//         ),
//         const SizedBox(height: 30),
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: surfaceBrown,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: border.withOpacity(0.5)),
//           ),
//           child: const Column(
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.access_time, color: saffron, size: 16),
//                   SizedBox(width: 8),
//                   Text(
//                     'Link expires in 24 hours',
//                     style: TextStyle(color: mutedGold, fontSize: 12),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.mark_email_read, color: saffron, size: 16),
//                   SizedBox(width: 8),
//                   Text(
//                     'Check your spam folder if not received',
//                     style: TextStyle(color: mutedGold, fontSize: 12),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 30),
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton.icon(
//                 onPressed: () {
//                   setState(() {
//                     _emailSent = false;
//                     _emailController.clear();
//                   });
//                 },
//                 icon: const Icon(Icons.edit_outlined, size: 16),
//                 label: const Text('Try Another Email'),
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: saffron,
//                   side: const BorderSide(color: saffron),
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: ElevatedButton.icon(
//                 onPressed: () {
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(builder: (_) => const MyLoginPage(title: '',)),
//                   );
//                 },
//                 icon: const Icon(Icons.login_outlined, size: 16),
//                 label: const Text('Back to Login'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: saffron,
//                   foregroundColor: deepBrown,
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   // ── Widgets ───────────────────────────────────────────────────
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
//           'Reset Your Password',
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
//   Widget _buildInfoCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [saffron.withOpacity(0.1), Colors.transparent],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: saffron.withOpacity(0.3), width: 0.5),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: saffron.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Icon(Icons.lock_reset, color: saffron, size: 24),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: const [
//                 Text(
//                   'Forgot Password?',
//                   style: TextStyle(
//                     color: gold,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   'Enter your registered email address and we\'ll send you a link to reset your password.',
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
//   Widget _buildEmailField() {
//     return TextFormField(
//       controller: _emailController,
//       keyboardType: TextInputType.emailAddress,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         labelText: 'Email Address',
//         labelStyle: TextStyle(color: dimBrown, fontSize: 12),
//         prefixIcon: const Icon(Icons.email_outlined, color: dimBrown, size: 20),
//         hintText: 'you@example.com',
//         hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
//         filled: true,
//         fillColor: surfaceBrown,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: border, width: 0.5),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: border.withOpacity(0.5), width: 0.5),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: saffron, width: 1),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: errorRed, width: 0.5),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       ),
//       validator: _validateEmail,
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _sendResetLink,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 0,
//         ),
//         child: _isLoading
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
//               'Send Reset Link',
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
//   Widget _buildBackToLogin() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           'Remember your password? ',
//           style: TextStyle(color: dimBrown, fontSize: 13),
//         ),
//         TextButton(
//           onPressed: () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const MyLoginPage(title: '',)),
//             );
//           },
//           style: TextButton.styleFrom(
//             foregroundColor: saffron,
//             padding: EdgeInsets.zero,
//           ),
//           child: const Text(
//             'Back to Login',
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     super.dispose();
//   }
// }


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.title});
  final String title;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;
  bool _emailSent = false;

  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed = Color(0xFFE06030);

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url');

      if (url == null || url.isEmpty) {
        Fluttertoast.showToast(
          msg: 'Server URL not found.',
          backgroundColor: errorRed,
          textColor: Colors.white,
        );
        return;
      }

      final response = await http.post(
        Uri.parse('$url/forgot_password/'),
        body: {'email': _emailController.text.trim()},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        setState(() {
          _emailSent = true;
        });
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Password sent to your email',
          backgroundColor: successGreen,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
        );
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Email not found. Please try again.',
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
        setState(() => _isLoading = false);
      }
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  @override
  void dispose() {
    _emailController.dispose();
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
            MaterialPageRoute(builder: (_) => const MyLoginPage(title: '')),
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
                MaterialPageRoute(builder: (_) => const MyLoginPage(title: '')),
              ),
            ),
            title: const Text(
              'Forgot Password',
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
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 36),
            child: _emailSent ? _buildSuccessWidget() : _buildForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrnament(),
          const SizedBox(height: 30),
          _buildInfoCard(),
          const SizedBox(height: 30),
          _buildSectionHeader('Reset Password'),
          const SizedBox(height: 16),
          _buildEmailField(),
          const SizedBox(height: 30),
          _buildSubmitButton(),
          const SizedBox(height: 20),
          _buildBackToLogin(),
        ],
      ),
    );
  }

  Widget _buildSuccessWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: successGreen.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.email_outlined,
            color: successGreen,
            size: 50,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Check Your Email',
          style: TextStyle(
            color: gold,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'We have sent a password reset message to\n${_emailController.text.trim()}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: dimBrown,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceBrown,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border.withOpacity(0.5)),
          ),
          child: const Column(
            children: [
              Row(
                children: [
                  Icon(Icons.access_time, color: saffron, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Check your inbox for the new password',
                    style: TextStyle(color: mutedGold, fontSize: 12),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.mark_email_read, color: saffron, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Check spam folder if you do not see it',
                    style: TextStyle(color: mutedGold, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _emailSent = false;
                    _emailController.clear();
                  });
                },
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Try Another Email'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: saffron,
                  side: const BorderSide(color: saffron),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MyLoginPage(title: '')),
                  );
                },
                icon: const Icon(Icons.login_outlined, size: 16),
                label: const Text('Back to Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: saffron,
                  foregroundColor: deepBrown,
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
          'Reset Your Password',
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

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [saffron.withOpacity(0.1), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: saffron.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: saffron.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lock_reset, color: saffron, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Enter your registered email address and we will send you a new password.',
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

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Email Address',
        labelStyle: const TextStyle(color: dimBrown, fontSize: 12),
        prefixIcon: const Icon(Icons.email_outlined, color: dimBrown, size: 20),
        hintText: 'you@example.com',
        hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
        filled: true,
        fillColor: surfaceBrown,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed, width: 0.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: _validateEmail,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _sendResetLink,
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: _isLoading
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
              'Send Reset Link',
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

  Widget _buildBackToLogin() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Remember your password? ',
          style: const TextStyle(color: dimBrown, fontSize: 13),
        ),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MyLoginPage(title: '')),
            );
          },
          style: TextButton.styleFrom(
            foregroundColor: saffron,
            padding: EdgeInsets.zero,
          ),
          child: const Text(
            'Back to Login',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}