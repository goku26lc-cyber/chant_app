// import 'dart:convert';
// import 'dart:io';
// import 'package:japa_counter/login.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
//
// class MyAddUserPage extends StatefulWidget {
//   const MyAddUserPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<MyAddUserPage> createState() => _MyAddUserPageState();
// }
//
// class _MyAddUserPageState extends State<MyAddUserPage> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final _nameCtrl     = TextEditingController();
//   final _emailCtrl    = TextEditingController();
//   final _phoneCtrl    = TextEditingController();
//   final _placeCtrl    = TextEditingController();
//   final _pinCtrl      = TextEditingController();
//   final _postCtrl     = TextEditingController();
//   final _districtCtrl = TextEditingController();
//   final _passCtrl     = TextEditingController();
//   final _confirmCtrl  = TextEditingController();
//
//   File?   _selectedImage;
//   DateTime? _dob;
//   String? _gender;
//   String? _birthStar;
//   String? _state;
//   String? _country;
//
//   bool _obscurePass    = true;
//   bool _obscureConfirm = true;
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
//
//   // ── Data lists ────────────────────────────────────────────────
//   final List<String> _genders = ['Male', 'Female', 'Other'];
//   final List<String> _stars   = [
//     'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira',
//     'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha', 'Magha',
//     'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra',
//     'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha', 'Mula',
//     'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta',
//     'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
//   ];
//   final List<String> _states  = [
//     'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar',
//     'Chhattisgarh', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh',
//     'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra',
//     'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab',
//     'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana', 'Tripura',
//     'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
//   ];
//   final List<String> _countries = [
//     'India', 'UAE', 'USA', 'UK', 'Canada',
//     'Australia', 'Singapore', 'Malaysia', 'Other',
//   ];
//
//   // ── Image picker ──────────────────────────────────────────────
//   Future<void> _chooseImage() async {
//     final picked = await ImagePicker().pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 80,
//     );
//     if (picked != null) {
//       setState(() => _selectedImage = File(picked.path));
//     } else {
//       Fluttertoast.showToast(msg: 'No image selected');
//     }
//   }
//
//   // ── Date picker ───────────────────────────────────────────────
//   Future<void> _pickDOB() async {
//     final now = DateTime.now();
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime(now.year - 20),
//       firstDate: DateTime(1920),
//       lastDate: DateTime(now.year - 5),
//       builder: (ctx, child) => Theme(
//         data: Theme.of(ctx).copyWith(
//           colorScheme: const ColorScheme.dark(
//             primary: saffron,
//             onPrimary: deepBrown,
//             surface: richBrown,
//             onSurface: gold,
//           ),
//           dialogBackgroundColor: deepBrown,
//         ),
//         child: child!,
//       ),
//     );
//     if (picked != null) setState(() => _dob = picked);
//   }
//
//   // ── Submit ────────────────────────────────────────────────────
//   Future<void> _sendData() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     if (url == null) {
//       Fluttertoast.showToast(msg: 'Server URL not found.');
//       return;
//     }
//
//     final uri = Uri.parse('$url/user_signup/');
//     var request = http.MultipartRequest('POST', uri);
//     request.fields['name']    = _nameCtrl.text.trim();
//     request.fields['email']   = _emailCtrl.text.trim();
//     request.fields['phone_no'] = _phoneCtrl.text.trim();
//     request.fields['DOB']      = _dob != null
//         ? '${_dob!.year}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}'
//         : '';
//     request.fields['Gender']    = _gender ?? '';
//     request.fields['birth_star']= _birthStar ?? '';
//     request.fields['District']  = _districtCtrl.text.trim();
//     request.fields['state']     = _state ?? '';
//     request.fields['country']   = _country ?? '';
//     request.fields['place']     = _placeCtrl.text.trim();
//     request.fields['PinCode']       = _pinCtrl.text.trim();
//     request.fields['Post']      = _postCtrl.text.trim();
//     request.fields['password']  = _passCtrl.text;
//     request.fields['confirm_password']  = _passCtrl.text;
//
//     if (_selectedImage != null) {
//       request.files.add(
//         await http.MultipartFile.fromPath('photo', _selectedImage!.path),
//       );
//     }
//
//     try {
//       var response = await request.send();
//       var respStr  = await response.stream.bytesToString();
//       var data     = jsonDecode(respStr);
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: 'Registered successfully.');
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const MyLoginPage(title: '',)),
//         );
//       } else {
//         Fluttertoast.showToast(msg: data['message']);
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
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: const Text(
//               'Create Account',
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
//                   _buildPhotoSection(),
//                   _buildSectionHeader('Personal info'),
//                   _buildField(
//                     label: 'Full name',
//                     child: _buildInput(
//                       controller: _nameCtrl,
//                       hint: 'Your full name',
//                       icon: Icons.person_outline_rounded,
//                       validator: (v) =>
//                       (v == null || v.trim().isEmpty) ? 'Name is required' : null,
//                     ),
//                   ),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: _buildField(
//                           label: 'Date of birth',
//                           child: _buildDOBField(),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildField(
//                           label: 'Gender',
//                           child: _buildDropdown(
//                             value: _gender,
//                             hint: 'Select',
//                             items: _genders,
//                             onChanged: (v) => setState(() => _gender = v),
//                             validator: (v) =>
//                             v == null ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   _buildField(
//                     label: 'Birth star (Nakshatra)',
//                     child: _buildDropdown(
//                       value: _birthStar,
//                       hint: 'Select nakshatra',
//                       items: _stars,
//                       onChanged: (v) => setState(() => _birthStar = v),
//                       validator: (v) =>
//                       v == null ? 'Please select your birth star' : null,
//                     ),
//                   ),
//                   _buildSectionHeader('Contact'),
//                   _buildField(
//                     label: 'Email address',
//                     child: _buildInput(
//                       controller: _emailCtrl,
//                       hint: 'your@email.com',
//                       icon: Icons.mail_outline_rounded,
//                       keyboardType: TextInputType.emailAddress,
//                       validator: (v) {
//                         if (v == null || v.trim().isEmpty) return 'Email is required';
//                         if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v)) {
//                           return 'Enter a valid email';
//                         }
//                         return null;
//                       },
//                     ),
//                   ),
//                   _buildField(
//                     label: 'Phone number',
//                     child: _buildInput(
//                       controller: _phoneCtrl,
//                       hint: '10-digit mobile number',
//                       icon: Icons.phone_outlined,
//                       keyboardType: TextInputType.phone,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly,
//                         LengthLimitingTextInputFormatter(10),
//                       ],
//                       validator: (v) {
//                         if (v == null || v.trim().isEmpty) return 'Phone is required';
//                         if (!RegExp(r'^[0-9]{10}$').hasMatch(v)) {
//                           return 'Enter a valid 10-digit number';
//                         }
//                         return null;
//                       },
//                     ),
//                   ),
//                   _buildSectionHeader('Location'),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: _buildField(
//                           label: 'Place',
//                           child: _buildInput(
//                             controller: _placeCtrl,
//                             hint: 'City / town',
//                             validator: (v) =>
//                             (v == null || v.trim().isEmpty) ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildField(
//                           label: 'Pin code',
//                           child: _buildInput(
//                             controller: _pinCtrl,
//                             hint: '000000',
//                             keyboardType: TextInputType.number,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.digitsOnly,
//                               LengthLimitingTextInputFormatter(6),
//                             ],
//                             validator: (v) {
//                               if (v == null || v.trim().isEmpty) return 'Required';
//                               if (v.length != 6) return '6 digits';
//                               return null;
//                             },
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: _buildField(
//                           label: 'Post',
//                           child: _buildInput(
//                             controller: _postCtrl,
//                             hint: 'Post office',
//                             validator: (v) =>
//                             (v == null || v.trim().isEmpty) ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildField(
//                           label: 'District',
//                           child: _buildInput(
//                             controller: _districtCtrl,
//                             hint: 'District',
//                             validator: (v) =>
//                             (v == null || v.trim().isEmpty) ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: _buildField(
//                           label: 'State',
//                           child: _buildDropdown(
//                             value: _state,
//                             hint: 'State',
//                             items: _states,
//                             onChanged: (v) => setState(() => _state = v),
//                             validator: (v) =>
//                             v == null ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildField(
//                           label: 'Country',
//                           child: _buildDropdown(
//                             value: _country,
//                             hint: 'Country',
//                             items: _countries,
//                             onChanged: (v) => setState(() => _country = v),
//                             validator: (v) =>
//                             v == null ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   _buildSectionHeader('Security'),
//                   _buildField(
//                     label: 'Password',
//                     child: _buildPasswordInput(
//                       controller: _passCtrl,
//                       hint: 'Create a strong password',
//                       obscure: _obscurePass,
//                       toggle: () => setState(() => _obscurePass = !_obscurePass),
//                       validator: (v) {
//                         if (v == null || v.isEmpty) return 'Password is required';
//                         if (v.length < 6) return 'Minimum 6 characters';
//                         return null;
//                       },
//                     ),
//                   ),
//                   _buildField(
//                     label: 'Confirm password',
//                     child: _buildPasswordInput(
//                       controller: _confirmCtrl,
//                       hint: 'Repeat your password',
//                       obscure: _obscureConfirm,
//                       toggle: () =>
//                           setState(() => _obscureConfirm = !_obscureConfirm),
//                       validator: (v) {
//                         if (v == null || v.isEmpty) return 'Please confirm password';
//                         if (v != _passCtrl.text) return 'Passwords do not match';
//                         return null;
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 8),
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
//           'Yathisha Bliss',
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
//   Widget _buildPhotoSection() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         child: GestureDetector(
//           onTap: _chooseImage,
//           child: _selectedImage != null
//               ? CircleAvatar(
//             radius: 44,
//             backgroundImage: FileImage(_selectedImage!),
//             backgroundColor: surfaceBrown,
//           )
//               : Container(
//             width: 88,
//             height: 88,
//             decoration: BoxDecoration(
//               color: surfaceBrown,
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: border,
//                 width: 1,
//                 style: BorderStyle.solid,
//               ),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: const [
//                 Icon(Icons.camera_alt_outlined, color: dimBrown, size: 26),
//                 SizedBox(height: 4),
//                 Text(
//                   'PHOTO',
//                   style: TextStyle(
//                     fontSize: 10,
//                     color: dimBrown,
//                     letterSpacing: 1.5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionHeader(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 20, bottom: 12),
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
//   Widget _buildInput({
//     required TextEditingController controller,
//     required String hint,
//     IconData? icon,
//     TextInputType keyboardType = TextInputType.text,
//     List<TextInputFormatter>? inputFormatters,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       inputFormatters: inputFormatters,
//       style: const TextStyle(color: gold, fontSize: 13),
//       decoration: _inputDecoration(hint: hint, icon: icon),
//       validator: validator,
//     );
//   }
//
//   Widget _buildPasswordInput({
//     required TextEditingController controller,
//     required String hint,
//     required bool obscure,
//     required VoidCallback toggle,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscure,
//       style: const TextStyle(color: gold, fontSize: 13),
//       decoration: _inputDecoration(
//         hint: hint,
//         icon: Icons.lock_outline_rounded,
//         suffixWidget: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
//             color: dimBrown,
//             size: 17,
//           ),
//           onPressed: toggle,
//         ),
//       ),
//       validator: validator,
//     );
//   }
//
//   Widget _buildDOBField() {
//     return GestureDetector(
//       onTap: _pickDOB,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//         decoration: BoxDecoration(
//           color: surfaceBrown,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: border, width: 0.5),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 _dob != null
//                     ? '${_dob!.day.toString().padLeft(2, '0')}/${_dob!.month.toString().padLeft(2, '0')}/${_dob!.year}'
//                     : 'DD / MM / YYYY',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: _dob != null ? gold : border.withOpacity(0.6),
//                 ),
//               ),
//             ),
//             const Icon(Icons.calendar_today_outlined,
//                 color: dimBrown, size: 16),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDropdown({
//     required String? value,
//     required String hint,
//     required List<String> items,
//     required void Function(String?) onChanged,
//     String? Function(String?)? validator,
//   }) {
//     return DropdownButtonFormField<String>(
//       value: value,
//       onChanged: onChanged,
//       validator: validator,
//       dropdownColor: richBrown,
//       icon: const Icon(Icons.keyboard_arrow_down_rounded,
//           color: dimBrown, size: 18),
//       style: const TextStyle(color: gold, fontSize: 13),
//       decoration: _inputDecoration(hint: hint),
//       hint: Text(hint,
//           style: TextStyle(color: border.withOpacity(0.6), fontSize: 13)),
//       items: items
//           .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//           .toList(),
//     );
//   }
//
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: () {
//           if (_formKey.currentState!.validate()) {
//             _sendData();
//           } else {
//             Fluttertoast.showToast(msg: 'Please fix errors in the form');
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
//           'Register',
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
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _placeCtrl.dispose();
//     _pinCtrl.dispose();
//     _postCtrl.dispose();
//     _districtCtrl.dispose();
//     _passCtrl.dispose();
//     _confirmCtrl.dispose();
//     super.dispose();
//   }
// }


import 'dart:convert';
import 'dart:io';

import 'package:japa_counter/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class MyAddUserPage extends StatefulWidget {
  const MyAddUserPage({super.key, required this.title});
  final String title;

  @override
  State<MyAddUserPage> createState() => _MyAddUserPageState();
}

class _MyAddUserPageState extends State<MyAddUserPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _postCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  File? _selectedImage;
  DateTime? _dob;
  String? _gender;
  String? _birthStar;
  String? _state;
  String? _country;

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _stars = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira',
    'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha', 'Magha',
    'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra',
    'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha', 'Mula',
    'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta',
    'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
  ];
  final List<String> _states = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar',
    'Chhattisgarh', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh',
    'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra',
    'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab',
    'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana', 'Tripura',
    'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
  ];
  final List<String> _countries = [
    'India', 'UAE', 'USA', 'UK', 'Canada',
    'Australia', 'Singapore', 'Malaysia', 'Other',
  ];

  Future<void> _chooseImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<void> _pickDOB() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 5),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: saffron,
            onPrimary: deepBrown,
            surface: richBrown,
            onSurface: gold,
          ),
          dialogBackgroundColor: deepBrown,
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<String?> _getBaseUrl() async {
    final sh = await SharedPreferences.getInstance();
    return sh.getString('url');
  }

  Future<void> _sendData() async {
    if (_selectedImage == null) {
      Fluttertoast.showToast(msg: 'Please select a photo');
      return;
    }

    if (_dob == null) {
      Fluttertoast.showToast(msg: 'Please select date of birth');
      return;
    }

    setState(() => _loading = true);

    try {
      final baseUrl = await _getBaseUrl();
      if (baseUrl == null || baseUrl.isEmpty) {
        Fluttertoast.showToast(msg: 'Server URL not found.');
        setState(() => _loading = false);
        return;
      }

      final uri = Uri.parse('$baseUrl/api/register/');
      final request = http.MultipartRequest('POST', uri);

      request.fields['name'] = _nameCtrl.text.trim();
      request.fields['email'] = _emailCtrl.text.trim();
      request.fields['phone_no'] = _phoneCtrl.text.trim();
      request.fields['Gender'] = _gender ?? '';
      request.fields['place'] = _placeCtrl.text.trim();
      request.fields['District'] = _districtCtrl.text.trim();
      request.fields['Post'] = _postCtrl.text.trim();
      request.fields['PinCode'] = _pinCtrl.text.trim();
      request.fields['DOB'] =
      '${_dob!.year}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}';
      request.fields['state'] = _state ?? '';
      request.fields['country'] = _country ?? '';
      request.fields['password'] = _passCtrl.text;
      request.fields['confirm_password'] = _confirmCtrl.text;
      request.fields['birth_star'] = _birthStar ?? '';

      request.files.add(
        await http.MultipartFile.fromPath('photo', _selectedImage!.path),
      );

      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: 'Registered successfully.');
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const MyLoginPage(title: ''),
              ),
            );
          }
        } else {
          Fluttertoast.showToast(msg: data['message']?.toString() ?? 'Registration failed');
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Registration failed',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }

    if (mounted) {
      setState(() => _loading = false);
    }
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
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Create Account',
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
                  _buildPhotoSection(),
                  _buildSectionHeader('Personal info'),
                  _buildField(
                    label: 'Full name',
                    child: _buildInput(
                      controller: _nameCtrl,
                      hint: 'Your full name',
                      icon: Icons.person_outline_rounded,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'Date of birth',
                          child: _buildDOBField(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildField(
                          label: 'Gender',
                          child: _buildDropdown(
                            value: _gender,
                            hint: 'Select',
                            items: _genders,
                            onChanged: (v) => setState(() => _gender = v),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildField(
                    label: 'Birth star (Nakshatra)',
                    child: _buildDropdown(
                      value: _birthStar,
                      hint: 'Select nakshatra',
                      items: _stars,
                      onChanged: (v) => setState(() => _birthStar = v),
                      validator: (v) => v == null ? 'Please select your birth star' : null,
                    ),
                  ),
                  _buildSectionHeader('Contact'),
                  _buildField(
                    label: 'Email address',
                    child: _buildInput(
                      controller: _emailCtrl,
                      hint: 'your@email.com',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Email is required';
                        if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v)) return 'Enter a valid email';
                        return null;
                      },
                    ),
                  ),
                  _buildField(
                    label: 'Phone number',
                    child: _buildInput(
                      controller: _phoneCtrl,
                      hint: '10-digit mobile number',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Phone is required';
                        if (!RegExp(r'^[0-9]{10}$').hasMatch(v)) {
                          return 'Enter a valid 10-digit number';
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildSectionHeader('Location'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'Place',
                          child: _buildInput(
                            controller: _placeCtrl,
                            hint: 'City / town',
                            validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildField(
                          label: 'Pin code',
                          child: _buildInput(
                            controller: _pinCtrl,
                            hint: '000000',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Required';
                              if (v.length != 6) return '6 digits';
                              return null;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'Post',
                          child: _buildInput(
                            controller: _postCtrl,
                            hint: 'Post office',
                            validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildField(
                          label: 'District',
                          child: _buildInput(
                            controller: _districtCtrl,
                            hint: 'District',
                            validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'State',
                          child: _buildDropdown(
                            value: _state,
                            hint: 'State',
                            items: _states,
                            onChanged: (v) => setState(() => _state = v),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildField(
                          label: 'Country',
                          child: _buildDropdown(
                            value: _country,
                            hint: 'Country',
                            items: _countries,
                            onChanged: (v) => setState(() => _country = v),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildSectionHeader('Security'),
                  _buildField(
                    label: 'Password',
                    child: _buildPasswordInput(
                      controller: _passCtrl,
                      hint: 'Create a strong password',
                      obscure: _obscurePass,
                      toggle: () => setState(() => _obscurePass = !_obscurePass),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password is required';
                        if (v.length < 6) return 'Minimum 6 characters';
                        return null;
                      },
                    ),
                  ),
                  _buildField(
                    label: 'Confirm password',
                    child: _buildPasswordInput(
                      controller: _confirmCtrl,
                      hint: 'Repeat your password',
                      obscure: _obscureConfirm,
                      toggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please confirm password';
                        if (v != _passCtrl.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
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
          decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
        ),
        const SizedBox(width: 6),
        const Text(
          'Yathisha Bliss',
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

  Widget _buildPhotoSection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: GestureDetector(
          onTap: _chooseImage,
          child: _selectedImage != null
              ? CircleAvatar(
            radius: 44,
            backgroundImage: FileImage(_selectedImage!),
            backgroundColor: surfaceBrown,
          )
              : Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: surfaceBrown,
              shape: BoxShape.circle,
              border: Border.all(
                color: border,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.camera_alt_outlined, color: dimBrown, size: 26),
                SizedBox(height: 4),
                Text(
                  'PHOTO',
                  style: TextStyle(
                    fontSize: 10,
                    color: dimBrown,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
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
    Widget? suffixWidget,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
      filled: true,
      fillColor: surfaceBrown,
      suffixIcon: suffixWidget ??
          (icon != null ? Icon(icon, color: dimBrown, size: 17) : null),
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

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: gold, fontSize: 13),
      decoration: _inputDecoration(hint: hint, icon: icon),
      validator: validator,
    );
  }

  Widget _buildPasswordInput({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: gold, fontSize: 13),
      decoration: _inputDecoration(
        hint: hint,
        icon: Icons.lock_outline_rounded,
        suffixWidget: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: dimBrown,
            size: 17,
          ),
          onPressed: toggle,
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDOBField() {
    return GestureDetector(
      onTap: _pickDOB,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: surfaceBrown,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 0.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _dob != null
                    ? '${_dob!.day.toString().padLeft(2, '0')}/${_dob!.month.toString().padLeft(2, '0')}/${_dob!.year}'
                    : 'DD / MM / YYYY',
                style: TextStyle(
                  fontSize: 13,
                  color: _dob != null ? gold : border.withOpacity(0.6),
                ),
              ),
            ),
            const Icon(Icons.calendar_today_outlined,
                color: dimBrown, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      validator: validator,
      dropdownColor: richBrown,
      icon: const Icon(Icons.keyboard_arrow_down_rounded,
          color: dimBrown, size: 18),
      style: const TextStyle(color: gold, fontSize: 13),
      decoration: _inputDecoration(hint: hint),
      hint: Text(hint,
          style: TextStyle(color: border.withOpacity(0.6), fontSize: 13)),
      items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loading
            ? null
            : () {
          if (_formKey.currentState!.validate()) {
            _sendData();
          } else {
            Fluttertoast.showToast(msg: 'Please fix errors in the form');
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
        child: Text(
          _loading ? 'Registering...' : 'Register',
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _placeCtrl.dispose();
    _pinCtrl.dispose();
    _postCtrl.dispose();
    _districtCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
}