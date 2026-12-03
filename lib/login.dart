// import 'dart:convert';
// import 'package:japa_counter/forgot%20password.dart';
// import 'package:japa_counter/ippage.dart';
// import 'package:japa_counter/registration_page.dart';
// import 'package:japa_counter/user_home.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:url_launcher/url_launcher.dart';
//
// void main() {
//   runApp(const MaterialApp(
//     debugShowCheckedModeBanner: false,
//     home: MyLoginPage(title: 'Login'),
//   ));
// }
//
// class MyLoginPage extends StatefulWidget {
//   const MyLoginPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<MyLoginPage> createState() => _MyLoginPageState();
// }
//
// class _MyLoginPageState extends State<MyLoginPage> {
//   final TextEditingController _usernametextController = TextEditingController();
//   final TextEditingController _passwordtextController = TextEditingController();
//   bool _obscurePassword = true;
//
//   // Devotional color palette
//   static const Color deepBrown    = Color(0xFF120800);
//   static const Color richBrown    = Color(0xFF1A0800);
//   static const Color surfaceBrown = Color(0xFF1A0D00);
//   static const Color border       = Color(0xFF5C2D00);
//   static const Color saffron      = Color(0xFFC87820);
//   static const Color gold         = Color(0xFFF5C842);
//   static const Color mutedGold    = Color(0xFFA06828);
//   static const Color dimBrown     = Color(0xFF8B4A10);
//
//   @override
//   Widget build(BuildContext context) {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: SystemUiOverlayStyle.light,
//       child: WillPopScope(
//         onWillPop: () async {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => const MyHomePage(title: ''),
//             ),
//           );
//           return false;
//         },
//         child: Scaffold(
//           backgroundColor: deepBrown,
//           body: SingleChildScrollView(
//             child: Column(
//               children: [
//                 _buildHero(),
//                 _buildForm(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Hero section ────────────────────────────────────────────────
//   Widget _buildHero() {
//     return Container(
//       width: double.infinity,
//       color: richBrown,
//       padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
//       child: Column(
//         children: [
//           // Diya icon container
//           Container(
//             width: 72,
//             height: 72,
//             decoration: BoxDecoration(
//               color: const Color(0xFF2D1200),
//               shape: BoxShape.circle,
//               border: Border.all(color: saffron, width: 1),
//             ),
//             child: const Center(
//               child: Text(
//                 '🪔',
//                 style: TextStyle(fontSize: 32),
//               ),
//             ),
//           ),
//           const SizedBox(height: 14),
//
//           // Brand name
//           const Text(
//             'Yathisha Bliss',
//             style: TextStyle(
//               fontFamily: 'serif',
//               fontSize: 30,
//               fontWeight: FontWeight.w600,
//               color: gold,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           const Text(
//             'DEVOTIONAL',
//             style: TextStyle(
//               fontSize: 11,
//               color: mutedGold,
//               letterSpacing: 4,
//             ),
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Your sacred spiritual companion',
//             style: TextStyle(
//               fontFamily: 'serif',
//               fontStyle: FontStyle.italic,
//               fontSize: 13,
//               color: dimBrown,
//             ),
//           ),
//
//           // Ornament divider
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(width: 48, height: 0.5, color: border),
//                 const SizedBox(width: 10),
//                 Container(
//                   width: 6,
//                   height: 6,
//                   decoration: const BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: saffron,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 const Text(
//                   'OM',
//                   style: TextStyle(
//                     fontFamily: 'serif',
//                     fontStyle: FontStyle.italic,
//                     fontSize: 13,
//                     color: dimBrown,
//                     letterSpacing: 2,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Container(
//                   width: 6,
//                   height: 6,
//                   decoration: const BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: saffron,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Container(width: 48, height: 0.5, color: border),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Form section ────────────────────────────────────────────────
//   Widget _buildForm() {
//     return Container(
//       color: deepBrown,
//       padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildLabel('EMAIL ADDRESS'),
//           const SizedBox(height: 7),
//           _buildTextField(
//             controller: _usernametextController,
//             hint: 'your@email.com',
//             icon: Icons.mail_outline_rounded,
//             keyboardType: TextInputType.emailAddress,
//           ),
//           const SizedBox(height: 18),
//           _buildLabel('PASSWORD'),
//           const SizedBox(height: 7),
//           _buildPasswordField(),
//           Align(
//             alignment: Alignment.centerRight,
//             child: TextButton(
//               onPressed: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>ForgotPasswordPage(title: '',)));
//               },
//               style: TextButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 0,
//                   vertical: 8,
//                 ),
//               ),
//               child: const Text(
//                 'Forgot password?',
//                 style: TextStyle(color: dimBrown, fontSize: 12),
//               ),
//             ),
//           ),
//           const SizedBox(height: 4),
//           _buildMainButton(),
//           const SizedBox(height: 20),
//           _buildDivider(),
//           const SizedBox(height: 16),
//           _buildSocialMediaButtons(),
//           const SizedBox(height: 24),
//           _buildRegisterRow(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLabel(String text) {
//     return Text(
//       text,
//       style: const TextStyle(
//         fontSize: 11,
//         fontWeight: FontWeight.w500,
//         color: mutedGold,
//         letterSpacing: 1.5,
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return TextField(
//       controller: controller,
//       keyboardType: keyboardType,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(color: border),
//         filled: true,
//         fillColor: surfaceBrown,
//         suffixIcon: Icon(icon, color: dimBrown, size: 18),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: border, width: 0.5),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: border, width: 0.5),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: saffron, width: 1),
//         ),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 13,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPasswordField() {
//     return TextField(
//       controller: _passwordtextController,
//       obscureText: _obscurePassword,
//       style: const TextStyle(color: gold, fontSize: 14),
//       decoration: InputDecoration(
//         hintText: '••••••••',
//         hintStyle: const TextStyle(color: border),
//         filled: true,
//         fillColor: surfaceBrown,
//         suffixIcon: GestureDetector(
//           onTap: () => setState(() => _obscurePassword = !_obscurePassword),
//           child: Icon(
//             _obscurePassword
//                 ? Icons.visibility_outlined
//                 : Icons.visibility_off_outlined,
//             color: dimBrown,
//             size: 18,
//           ),
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: border, width: 0.5),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: border, width: 0.5),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: saffron, width: 1),
//         ),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 13,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMainButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: _sendData,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           elevation: 0,
//         ),
//         child: const Text(
//           'Begin your journey',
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
//   Widget _buildDivider() {
//     return Row(
//       children: [
//         Expanded(
//           child: Container(height: 0.5, color: const Color(0xFF5C2D0050)),
//         ),
//         const Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12),
//           child: Text(
//             'or',
//             style: TextStyle(fontSize: 12, color: border),
//           ),
//         ),
//         Expanded(
//           child: Container(height: 0.5, color: const Color(0xFF5C2D0050)),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialMediaButtons() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         // Instagram Button
//         _buildSocialIcon(
//           icon: Icons.camera_alt_outlined,
//           color: const Color(0xFFE4405F),
//           onPressed: () => _launchURL('https://www.instagram.com/yathisha_official?igsh=MXhlOTFyMGRjdmgzOQ=='), // Replace with your Instagram link
//         ),
//         const SizedBox(width: 20),
//
//         // YouTube Button
//         _buildSocialIcon(
//           icon: Icons.play_circle_outline,
//           color: const Color(0xFFFF0000),
//           onPressed: () => _launchURL('https://youtube.com/@yathishamalayalam?si=5gPFHtren-JpO1Nr'), // Replace with your YouTube link
//         ),
//         const SizedBox(width: 20),
//
//         // Facebook Button
//         _buildSocialIcon(
//           icon: Icons.facebook,
//           color: const Color(0xFF1877F2),
//           onPressed: () => _launchURL('https://www.facebook.com/share/17k9TxFQ1v/?mibextid=wwXIfr'), // Replace with your Facebook link
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialIcon({
//     required IconData icon,
//     required Color color,
//     required VoidCallback onPressed,
//   }) {
//     return InkWell(
//       onTap: onPressed,
//       borderRadius: BorderRadius.circular(30),
//       child: Container(
//         width: 44,
//         height: 44,
//         decoration: BoxDecoration(
//           color: surfaceBrown,
//           shape: BoxShape.circle,
//           border: Border.all(color: border, width: 0.5),
//         ),
//         child: Icon(
//           icon,
//           color: color,
//           size: 22,
//         ),
//       ),
//     );
//   }
//
//   void _launchURL(String url) async {
//     final Uri uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       Fluttertoast.showToast(msg: 'Could not launch $url');
//     }
//   }
//
//   Widget _buildRegisterRow() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'New to Yathisha Bliss? ',
//           style: TextStyle(color: border, fontSize: 13),
//         ),
//         GestureDetector(
//           onTap: () {
//             Navigator.push(context, MaterialPageRoute(builder: (context)=>MyAddUserPage(title: '',)));
//           },
//           child: const Text(
//             'Register',
//             style: TextStyle(
//               color: saffron,
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ── API call ─────────────────────────────────────────────────────
//   void _sendData() async {
//     String uname = _usernametextController.text;
//     String password = _passwordtextController.text;
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//
//     final urls = Uri.parse('$url/user_login_post/');
//     try {
//       final response = await http.post(urls, body: {
//         'Username': uname,
//         'Password': password,
//       });
//       if (response.statusCode == 200) {
//         String status = jsonDecode(response.body)['status'];
//         if (status == 'ok') {
//           String lid = jsonDecode(response.body)['lid'];
//           sh.setString('lid', lid);
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => HomePage()),
//           );
//         } else {
//           Fluttertoast.showToast(msg: 'Not Found');
//         }
//       } else {
//         Fluttertoast.showToast(msg: 'Network Error');
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: e.toString());
//     }
//   }
// }

import 'dart:convert';
import 'package:japa_counter/forgot%20password.dart';
import 'package:japa_counter/ippage.dart';
import 'package:japa_counter/registration_page.dart';
import 'package:japa_counter/user_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MyLoginPage(title: 'Login'),
  ));
}

class MyLoginPage extends StatefulWidget {
  const MyLoginPage({super.key, required this.title});
  final String title;

  @override
  State<MyLoginPage> createState() => _MyLoginPageState();
}

class _MyLoginPageState extends State<MyLoginPage> {
  final TextEditingController _usernametextController = TextEditingController();
  final TextEditingController _passwordtextController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  // Devotional color palette
  static const Color deepBrown    = Color(0xFF120800);
  static const Color richBrown    = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border       = Color(0xFF5C2D00);
  static const Color saffron      = Color(0xFFC87820);
  static const Color gold         = Color(0xFFF5C842);
  static const Color mutedGold    = Color(0xFFA06828);
  static const Color dimBrown     = Color(0xFF8B4A10);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MyHomePage(title: ''),
            ),
          );
          return false;
        },
        child: Scaffold(
          backgroundColor: deepBrown,
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHero(),
                _buildForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Hero section ────────────────────────────────────────────────
  Widget _buildHero() {
    return Container(
      width: double.infinity,
      color: richBrown,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
      child: Column(
        children: [
          // Diya icon container
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF2D1200),
              shape: BoxShape.circle,
              border: Border.all(color: saffron, width: 1),
            ),
            child: const Center(
              child: Text(
                '🪔',
                style: TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Brand name
          const Text(
            'Yathisha Bliss',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: gold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'DEVOTIONAL',
            style: TextStyle(
              fontSize: 11,
              color: mutedGold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your sacred spiritual companion',
            style: TextStyle(
              fontFamily: 'serif',
              fontStyle: FontStyle.italic,
              fontSize: 13,
              color: dimBrown,
            ),
          ),

          // Ornament divider
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 48, height: 0.5, color: border),
                const SizedBox(width: 10),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: saffron,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'OM',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                    color: dimBrown,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: saffron,
                  ),
                ),
                const SizedBox(width: 10),
                Container(width: 48, height: 0.5, color: border),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Form section ────────────────────────────────────────────────
  Widget _buildForm() {
    return Container(
      color: deepBrown,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('EMAIL ADDRESS'),
          const SizedBox(height: 7),
          _buildTextField(
            controller: _usernametextController,
            hint: 'your@email.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 18),
          _buildLabel('PASSWORD'),
          const SizedBox(height: 7),
          _buildPasswordField(),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context)=>ForgotPasswordPage(title: '',)));
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 8,
                ),
              ),
              child: const Text(
                'Forgot password?',
                style: TextStyle(color: dimBrown, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _buildMainButton(),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 16),
          _buildSocialMediaButtons(),
          const SizedBox(height: 24),
          _buildRegisterRow(),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: mutedGold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: border),
        filled: true,
        fillColor: surfaceBrown,
        suffixIcon: Icon(icon, color: dimBrown, size: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: saffron, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordtextController,
      obscureText: _obscurePassword,
      style: const TextStyle(color: gold, fontSize: 14),
      decoration: InputDecoration(
        hintText: '••••••••',
        hintStyle: const TextStyle(color: border),
        filled: true,
        fillColor: surfaceBrown,
        suffixIcon: GestureDetector(
          onTap: () => setState(() => _obscurePassword = !_obscurePassword),
          child: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: dimBrown,
            size: 18,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: saffron, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
    );
  }

  Widget _buildMainButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _sendData,
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: deepBrown,
            strokeWidth: 2,
          ),
        )
            : const Text(
          'Begin your journey',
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

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(height: 0.5, color: const Color(0xFF5C2D0050)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or',
            style: TextStyle(fontSize: 12, color: border),
          ),
        ),
        Expanded(
          child: Container(height: 0.5, color: const Color(0xFF5C2D0050)),
        ),
      ],
    );
  }

  Widget _buildSocialMediaButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Instagram Button
        _buildSocialIcon(
          icon: Icons.camera_alt_outlined,
          color: const Color(0xFFE4405F),
          onPressed: () => _launchURL('https://www.instagram.com/yathisha_official?igsh=MXhlOTFyMGRjdmgzOQ=='),
        ),
        const SizedBox(width: 20),

        // YouTube Button
        _buildSocialIcon(
          icon: Icons.play_circle_outline,
          color: const Color(0xFFFF0000),
          onPressed: () => _launchURL('https://youtube.com/@yathishamalayalam?si=5gPFHtren-JpO1Nr'),
        ),
        const SizedBox(width: 20),

        // Facebook Button
        _buildSocialIcon(
          icon: Icons.facebook,
          color: const Color(0xFF1877F2),
          onPressed: () => _launchURL('https://www.facebook.com/share/17k9TxFQ1v/?mibextid=wwXIfr'),
        ),
      ],
    );
  }

  Widget _buildSocialIcon({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: surfaceBrown,
          shape: BoxShape.circle,
          border: Border.all(color: border, width: 0.5),
        ),
        child: Icon(
          icon,
          color: color,
          size: 22,
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Fluttertoast.showToast(msg: 'Could not launch $url');
    }
  }

  Widget _buildRegisterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'New to Yathisha Bliss? ',
          style: TextStyle(color: border, fontSize: 13),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>MyAddUserPage(title: '',)));
          },
          child: const Text(
            'Register',
            style: TextStyle(
              color: saffron,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  void _sendData() async {
    String uname = _usernametextController.text.trim();
    String password = _passwordtextController.text.trim();

    if (uname.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter your email');
      return;
    }
    if (password.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter your password');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? baseUrl = sh.getString('url');

    if (baseUrl == null || baseUrl.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Server configuration not found. Please restart the app.',
        backgroundColor: Colors.red,
      );
      return;
    }

    final Uri urls = Uri.parse('$baseUrl/api/login/');

    try {
      final response = await http.post(
        urls,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'Username': uname,  // Must match DRF serializer field
          'Password': password,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['status'] == 'ok') {
          String lid = responseData['user_id'].toString();
          String token = responseData['token'] ?? '';

          await sh.setString('lid', lid);
          await sh.setString('token', token);
          await sh.setBool('is_logged_in', true);

          Fluttertoast.showToast(
            msg: 'Welcome back! 🙏',
            backgroundColor: Colors.green,
          );

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomePage()),
            );
          }
        } else {
          String errorMessage = responseData['message'] ?? 'Invalid credentials';
          Fluttertoast.showToast(
            msg: errorMessage,
            backgroundColor: Colors.red,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Server error. Please try again.',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Connection error: ${e.toString()}',
        backgroundColor: Colors.red,
        timeInSecForIosWeb: 3,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}