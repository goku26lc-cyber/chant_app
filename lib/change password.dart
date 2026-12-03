// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:japa_counter/login.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:japa_counter/user_home.dart';
//
// class ChangePasswordPage extends StatefulWidget {
//   const ChangePasswordPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ChangePasswordPage> createState() => _ChangePasswordPageState();
// }
//
// class _ChangePasswordPageState extends State<ChangePasswordPage> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _currentPasswordController = TextEditingController();
//   final TextEditingController _newPasswordController = TextEditingController();
//   final TextEditingController _confirmPasswordController = TextEditingController();
//
//   bool _isLoading = false;
//   bool _obscureCurrentPassword = true;
//   bool _obscureNewPassword = true;
//   bool _obscureConfirmPassword = true;
//
//   // Password strength variables
//   int _passwordStrength = 0;
//   String _passwordStrengthText = '';
//   Color _passwordStrengthColor = Colors.grey;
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
//   static const Color weakRed      = Color(0xFFEF5350);
//   static const Color mediumOrange = Color(0xFFFFA726);
//   static const Color strongGreen  = Color(0xFF66BB6A);
//
//   // ── Password Strength Checker ─────────────────────────────────
//   void _checkPasswordStrength(String password) {
//     if (password.isEmpty) {
//       setState(() {
//         _passwordStrength = 0;
//         _passwordStrengthText = '';
//         _passwordStrengthColor = Colors.grey;
//       });
//       return;
//     }
//
//     int strength = 0;
//
//     // Length check
//     if (password.length >= 8) strength++;
//     if (password.length >= 12) strength++;
//
//     // Contains number
//     if (password.contains(RegExp(r'[0-9]'))) strength++;
//
//     // Contains lowercase letter
//     if (password.contains(RegExp(r'[a-z]'))) strength++;
//
//     // Contains uppercase letter
//     if (password.contains(RegExp(r'[A-Z]'))) strength++;
//
//     // Contains special character
//     if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;
//
//     setState(() {
//       _passwordStrength = strength;
//       if (strength <= 2) {
//         _passwordStrengthText = 'Weak';
//         _passwordStrengthColor = weakRed;
//       } else if (strength <= 4) {
//         _passwordStrengthText = 'Medium';
//         _passwordStrengthColor = mediumOrange;
//       } else {
//         _passwordStrengthText = 'Strong';
//         _passwordStrengthColor = strongGreen;
//       }
//     });
//   }
//
//   // ── Change Password ───────────────────────────────────────────
//   Future<void> _changePassword() async {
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
//       String? lid = sh.getString('lid');
//
//       if (url == null || lid == null) {
//         Fluttertoast.showToast(
//           msg: 'User data not found. Please login again.',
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
//         Uri.parse('$url/user_changepassword_post/'),
//         body: {
//           'lid': lid,
//           'current_pass': _currentPasswordController.text.trim(),
//           'new_pass': _newPasswordController.text.trim(),
//           'confirm_pass': _confirmPasswordController.text.trim(),
//         },
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           Fluttertoast.showToast(
//             msg: 'Password changed successfully!',
//             backgroundColor: successGreen,
//             textColor: Colors.white,
//           );
//           Navigator.push(context, MaterialPageRoute(builder: (context)=>MyLoginPage(title: '',)));
//         } else {
//           Fluttertoast.showToast(
//             msg: data['message'] ?? 'Failed to change password',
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
//         _isLoading = false;
//       });
//     }
//   }
//
//
//   // ── Validation Methods ───────────────────────────────────────
//   String? _validateCurrentPassword(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Please enter your current password';
//     }
//     return null;
//   }
//
//   String? _validateNewPassword(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Please enter a new password';
//     }
//     if (value.length < 6) {
//       return 'Password must be at least 6 characters';
//     }
//     if (_currentPasswordController.text.trim() == value.trim()) {
//       return 'New password cannot be the same as current password';
//     }
//     return null;
//   }
//
//   String? _validateConfirmPassword(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Please confirm your new password';
//     }
//     if (value.trim() != _newPasswordController.text.trim()) {
//       return 'Passwords do not match';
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
//               'Change Password',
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
//                   _buildSecurityTips(),
//                   const SizedBox(height: 24),
//                   _buildSectionHeader('Change Password'),
//                   const SizedBox(height: 16),
//                   _buildCurrentPasswordField(),
//                   const SizedBox(height: 16),
//                   _buildNewPasswordField(),
//                   if (_newPasswordController.text.isNotEmpty) ...[
//                     const SizedBox(height: 8),
//                     _buildPasswordStrengthIndicator(),
//                   ],
//                   const SizedBox(height: 16),
//                   _buildConfirmPasswordField(),
//                   const SizedBox(height: 24),
//                   _buildPasswordRequirements(),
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
//   // ── Security Tips Card ────────────────────────────────────────
//   Widget _buildSecurityTips() {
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
//             child: const Icon(Icons.shield_outlined, color: saffron, size: 24),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: const [
//                 Text(
//                   'Password Tips',
//                   style: TextStyle(
//                     color: gold,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   'Use a strong password that you haven\'t used before',
//                   style: TextStyle(
//                     color: dimBrown,
//                     fontSize: 12,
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
//   // ── Password Strength Indicator ───────────────────────────────
//   Widget _buildPasswordStrengthIndicator() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           height: 4,
//           decoration: BoxDecoration(
//             color: border.withOpacity(0.3),
//             borderRadius: BorderRadius.circular(2),
//           ),
//           child: FractionallySizedBox(
//             heightFactor: 1,
//             widthFactor: _passwordStrength / 6,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: _passwordStrengthColor,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 6),
//         Row(
//           children: [
//             Text(
//               'Password Strength: ',
//               style: TextStyle(color: dimBrown, fontSize: 11),
//             ),
//             Text(
//               _passwordStrengthText,
//               style: TextStyle(
//                 color: _passwordStrengthColor,
//                 fontSize: 11,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   // ── Password Requirements ─────────────────────────────────────
//   Widget _buildPasswordRequirements() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: border.withOpacity(0.3), width: 0.5),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Password Requirements:',
//             style: TextStyle(
//               color: mutedGold,
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//               letterSpacing: 1,
//             ),
//           ),
//           const SizedBox(height: 8),
//           _buildRequirement(
//             'At least 6 characters',
//             _newPasswordController.text.length >= 6,
//           ),
//           _buildRequirement(
//             'Contains a number (0-9)',
//             _newPasswordController.text.contains(RegExp(r'[0-9]')),
//           ),
//           _buildRequirement(
//             'Contains a lowercase letter (a-z)',
//             _newPasswordController.text.contains(RegExp(r'[a-z]')),
//           ),
//           _buildRequirement(
//             'Contains an uppercase letter (A-Z)',
//             _newPasswordController.text.contains(RegExp(r'[A-Z]')),
//           ),
//           _buildRequirement(
//             'Contains a special character (!@#\$%^&*)',
//             _newPasswordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRequirement(String text, bool isMet) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         children: [
//           Icon(
//             isMet ? Icons.check_circle : Icons.radio_button_unchecked,
//             size: 14,
//             color: isMet ? successGreen : dimBrown,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             text,
//             style: TextStyle(
//               color: isMet ? successGreen : dimBrown,
//               fontSize: 11,
//               decoration: isMet ? TextDecoration.lineThrough : null,
//               decorationColor: successGreen,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Form Fields ───────────────────────────────────────────────
//   Widget _buildCurrentPasswordField() {
//     return TextFormField(
//       controller: _currentPasswordController,
//       obscureText: _obscureCurrentPassword,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         labelText: 'Current Password',
//         labelStyle: TextStyle(color: dimBrown, fontSize: 12),
//         prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
//         suffixIcon: IconButton(
//           icon: Icon(
//             _obscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
//             color: dimBrown,
//             size: 18,
//           ),
//           onPressed: () {
//             setState(() {
//               _obscureCurrentPassword = !_obscureCurrentPassword;
//             });
//           },
//         ),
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
//       validator: _validateCurrentPassword,
//     );
//   }
//
//   Widget _buildNewPasswordField() {
//     return TextFormField(
//       controller: _newPasswordController,
//       obscureText: _obscureNewPassword,
//       onChanged: _checkPasswordStrength,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         labelText: 'New Password',
//         labelStyle: TextStyle(color: dimBrown, fontSize: 12),
//         prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
//         suffixIcon: IconButton(
//           icon: Icon(
//             _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
//             color: dimBrown,
//             size: 18,
//           ),
//           onPressed: () {
//             setState(() {
//               _obscureNewPassword = !_obscureNewPassword;
//             });
//           },
//         ),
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
//       validator: _validateNewPassword,
//     );
//   }
//
//   Widget _buildConfirmPasswordField() {
//     return TextFormField(
//       controller: _confirmPasswordController,
//       obscureText: _obscureConfirmPassword,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         labelText: 'Confirm New Password',
//         labelStyle: TextStyle(color: dimBrown, fontSize: 12),
//         prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
//         suffixIcon: IconButton(
//           icon: Icon(
//             _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
//             color: dimBrown,
//             size: 18,
//           ),
//           onPressed: () {
//             setState(() {
//               _obscureConfirmPassword = !_obscureConfirmPassword;
//             });
//           },
//         ),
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
//       validator: _validateConfirmPassword,
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _changePassword,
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
//             Icon(Icons.lock_reset, size: 18),
//             SizedBox(width: 8),
//             Text(
//               'Update Password',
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
//           'Secure Your Account',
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
//   @override
//   void dispose() {
//     _currentPasswordController.dispose();
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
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

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, required this.title});
  final String title;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  int _passwordStrength = 0;
  String _passwordStrengthText = '';
  Color _passwordStrengthColor = Colors.grey;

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
  static const Color weakRed = Color(0xFFEF5350);
  static const Color mediumOrange = Color(0xFFFFA726);
  static const Color strongGreen = Color(0xFF66BB6A);

  void _checkPasswordStrength(String password) {
    if (password.isEmpty) {
      setState(() {
        _passwordStrength = 0;
        _passwordStrengthText = '';
        _passwordStrengthColor = Colors.grey;
      });
      return;
    }

    int strength = 0;
    if (password.length >= 8) strength++;
    if (password.length >= 12) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[a-z]'))) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;

    setState(() {
      _passwordStrength = strength;
      if (strength <= 2) {
        _passwordStrengthText = 'Weak';
        _passwordStrengthColor = weakRed;
      } else if (strength <= 4) {
        _passwordStrengthText = 'Medium';
        _passwordStrengthColor = mediumOrange;
      } else {
        _passwordStrengthText = 'Strong';
        _passwordStrengthColor = strongGreen;
      }
    });
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final sh = await SharedPreferences.getInstance();
      final url = sh.getString('url');
      final token = sh.getString('token');

      if (url == null || url.isEmpty || token == null || token.isEmpty) {
        Fluttertoast.showToast(
          msg: 'Session expired. Please login again.',
          backgroundColor: errorRed,
          textColor: Colors.white,
        );
        return;
      }

      final response = await http.post(
        Uri.parse('$url/api/changepassword/'),
        headers: {'Authorization': 'Token $token'},
        body: {
          'current_pass': _currentPasswordController.text.trim(),
          'new_pass': _newPasswordController.text.trim(),
          'confirm_pass': _confirmPasswordController.text.trim(),
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(
          msg: 'Password changed successfully!',
          backgroundColor: successGreen,
          textColor: Colors.white,
        );
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Failed to change password',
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

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your current password';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a new password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (_currentPasswordController.text.trim() == value.trim()) {
      return 'New password cannot be the same as current password';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please confirm your new password';
    }
    if (value.trim() != _newPasswordController.text.trim()) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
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
              'Change Password',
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
                  _buildSecurityTips(),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Change Password'),
                  const SizedBox(height: 16),
                  _buildCurrentPasswordField(),
                  const SizedBox(height: 16),
                  _buildNewPasswordField(),
                  if (_newPasswordController.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildPasswordStrengthIndicator(),
                  ],
                  const SizedBox(height: 16),
                  _buildConfirmPasswordField(),
                  const SizedBox(height: 24),
                  _buildPasswordRequirements(),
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

  Widget _buildSecurityTips() {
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
            child: const Icon(Icons.shield_outlined, color: saffron, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Password Tips',
                  style: TextStyle(
                    color: gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Use a strong password that you haven\'t used before',
                  style: TextStyle(
                    color: dimBrown,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: border.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            heightFactor: 1,
            widthFactor: _passwordStrength / 6,
            child: Container(
              decoration: BoxDecoration(
                color: _passwordStrengthColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Password Strength: ',
                style: TextStyle(color: dimBrown, fontSize: 11)),
            Text(
              _passwordStrengthText,
              style: TextStyle(
                color: _passwordStrengthColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withOpacity(0.3), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Password Requirements:',
            style: TextStyle(
              color: mutedGold,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          _buildRequirement('At least 6 characters',
              _newPasswordController.text.length >= 6),
          _buildRequirement('Contains a number (0-9)',
              _newPasswordController.text.contains(RegExp(r'[0-9]'))),
          _buildRequirement('Contains a lowercase letter (a-z)',
              _newPasswordController.text.contains(RegExp(r'[a-z]'))),
          _buildRequirement('Contains an uppercase letter (A-Z)',
              _newPasswordController.text.contains(RegExp(r'[A-Z]'))),
          _buildRequirement('Contains a special character (!@#\$%^&*)',
              _newPasswordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))),
        ],
      ),
    );
  }

  Widget _buildRequirement(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: isMet ? successGreen : dimBrown,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isMet ? successGreen : dimBrown,
              fontSize: 11,
              decoration: isMet ? TextDecoration.lineThrough : null,
              decorationColor: successGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPasswordField() {
    return TextFormField(
      controller: _currentPasswordController,
      obscureText: _obscureCurrentPassword,
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Current Password',
        labelStyle: const TextStyle(color: dimBrown, fontSize: 12),
        prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
            color: dimBrown,
            size: 18,
          ),
          onPressed: () {
            setState(() {
              _obscureCurrentPassword = !_obscureCurrentPassword;
            });
          },
        ),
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
      validator: _validateCurrentPassword,
    );
  }

  Widget _buildNewPasswordField() {
    return TextFormField(
      controller: _newPasswordController,
      obscureText: _obscureNewPassword,
      onChanged: (v) {
        _checkPasswordStrength(v);
        setState(() {});
      },
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'New Password',
        labelStyle: const TextStyle(color: dimBrown, fontSize: 12),
        prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
            color: dimBrown,
            size: 18,
          ),
          onPressed: () {
            setState(() {
              _obscureNewPassword = !_obscureNewPassword;
            });
          },
        ),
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
      validator: _validateNewPassword,
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Confirm New Password',
        labelStyle: const TextStyle(color: dimBrown, fontSize: 12),
        prefixIcon: const Icon(Icons.lock_outline, color: dimBrown, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
            color: dimBrown,
            size: 18,
          ),
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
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
      validator: _validateConfirmPassword,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _changePassword,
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
            Icon(Icons.lock_reset, size: 18),
            SizedBox(width: 8),
            Text(
              'Update Password',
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

  Widget _buildOrnament() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 48, height: 0.5, color: border),
        const SizedBox(width: 8),
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: saffron,
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'Secure Your Account',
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
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: saffron,
          ),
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
}