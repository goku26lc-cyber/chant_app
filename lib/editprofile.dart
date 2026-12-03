// import 'dart:convert';
// import 'dart:io';
// import 'package:japa_counter/user_home.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
//
// class EditProfile extends StatefulWidget {
//   const EditProfile({super.key, required this.title});
//   final String title;
//
//   @override
//   State<EditProfile> createState() => _EditProfileState();
// }
//
// class _EditProfileState extends State<EditProfile> {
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
//   // ── Form key ──────────────────────────────────────────────────
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   // ── Controllers ───────────────────────────────────────────────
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
//   // ── State ─────────────────────────────────────────────────────
//   File?     _selectedImage;
//   String    _photo_       = '';
//   DateTime? _dob;
//   String?   _gender;
//   String?   _birthStar;
//   String?   _state;
//   String?   _country;
//   bool      _obscurePass    = true;
//   bool      _obscureConfirm = true;
//   bool      _loading        = true;
//
//   // ── Data lists ────────────────────────────────────────────────
//   final List<String> _genders = ['Male', 'Female', 'Other'];
//   final List<String> _stars   = [
//     'Ashwini','Bharani','Krittika','Rohini','Mrigashira',
//     'Ardra','Punarvasu','Pushya','Ashlesha','Magha',
//     'Purva Phalguni','Uttara Phalguni','Hasta','Chitra',
//     'Swati','Vishakha','Anuradha','Jyeshtha','Mula',
//     'Purva Ashadha','Uttara Ashadha','Shravana','Dhanishta',
//     'Shatabhisha','Purva Bhadrapada','Uttara Bhadrapada','Revati',
//   ];
//   final List<String> _states = [
//     'Andhra Pradesh','Arunachal Pradesh','Assam','Bihar',
//     'Chhattisgarh','Goa','Gujarat','Haryana','Himachal Pradesh',
//     'Jharkhand','Karnataka','Kerala','Madhya Pradesh','Maharashtra',
//     'Manipur','Meghalaya','Mizoram','Nagaland','Odisha','Punjab',
//     'Rajasthan','Sikkim','Tamil Nadu','Telangana','Tripura',
//     'Uttar Pradesh','Uttarakhand','West Bengal',
//   ];
//   final List<String> _countries = [
//     'India','UAE','USA','UK','Canada',
//     'Australia','Singapore','Malaysia','Other',
//   ];
//
//   // ── Lifecycle ─────────────────────────────────────────────────
//   @override
//   void initState() {
//     super.initState();
//     _getData();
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
//
//   // ── Fetch existing profile ────────────────────────────────────
//   Future<void> _getData() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//     final img_url = sh.getString('img_url').toString();
//
//
//     final uri = Uri.parse('$url/user_view_profile/');
//     try {
//       final response = await http.post(uri, body: {'lid': lid});
//       if (response.statusCode == 200) {
//         final body = jsonDecode(response.body);
//         if (body['status'] == 'ok') {
//           // Parse DOB
//           DateTime? parsedDob;
//           try {
//             parsedDob = DateTime.parse(body['dob']);
//           } catch (_) {}
//
//           setState(() {
//             _nameCtrl.text     = body['name']     ?? '';
//             _emailCtrl.text    = body['email']    ?? '';
//             _phoneCtrl.text    = body['phone']    ?? '';
//             _placeCtrl.text    = body['place']    ?? '';
//             _postCtrl.text     = body['post']     ?? '';
//             _pinCtrl.text      = body['pin']      ?? '';
//             _districtCtrl.text = body['district'] ?? '';
//             _dob               = parsedDob;
//             _gender    = _genders.contains(body['gender'])    ? body['gender']     : null;
//             _birthStar = _stars.contains(body['birth_star'])  ? body['birth_star'] : null;
//             _state     = _states.contains(body['state'])      ? body['state']      : null;
//             _country   = _countries.contains(body['country']) ? body['country']    : null;
//             _photo_    = img_url+body['photo'];
//             _loading   = false;
//           });
//         } else {
//           Fluttertoast.showToast(msg: 'Profile not found');
//           setState(() => _loading = false);
//         }
//       } else {
//         Fluttertoast.showToast(msg: 'Network Error');
//         setState(() => _loading = false);
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: e.toString());
//       setState(() => _loading = false);
//     }
//   }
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
//       initialDate: _dob ?? DateTime(now.year - 20),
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
//     String? lid = sh.getString('lid');
//
//     if (url == null || lid == null) {
//       Fluttertoast.showToast(msg: 'Session error. Please login again.');
//       return;
//     }
//
//     final uri = Uri.parse('$url/user_edit_profile/');
//     var request = http.MultipartRequest('POST', uri);
//
//     request.fields['lid']       = lid;
//     request.fields['name']     = _nameCtrl.text.trim();
//     request.fields['email']    = _emailCtrl.text.trim();
//     request.fields['phone_no']  = _phoneCtrl.text.trim();
//     request.fields['place']     = _placeCtrl.text.trim();
//     request.fields['Post']      = _postCtrl.text.trim();
//     request.fields['PinCode']       = _pinCtrl.text.trim();
//     request.fields['District']  = _districtCtrl.text.trim();
//     request.fields['DOB']       = _dob != null
//         ? '${_dob!.year}-${_dob!.month.toString().padLeft(2,'0')}-${_dob!.day.toString().padLeft(2,'0')}'
//         : '';
//     request.fields['Gender']     = _gender    ?? '';
//     request.fields['birth_star'] = _birthStar ?? '';
//     request.fields['state']      = _state     ?? '';
//     request.fields['country']    = _country   ?? '';
//
//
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
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: 'Profile updated successfully.');
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomePage()),
//         );
//       } else {
//         Fluttertoast.showToast(msg: 'Update failed. Please try again.');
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
//               'Edit Profile',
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
//           body: _loading
//               ? const Center(
//             child: CircularProgressIndicator(
//               color: saffron,
//               strokeWidth: 2,
//             ),
//           )
//               : SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(18, 16, 18, 36),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildPhotoSection(),
//                   _buildOrnament(),
//                   _buildSectionHeader('Personal info'),
//                   _buildField(
//                     label: 'Full name',
//                     child: _buildInput(
//                       controller: _nameCtrl,
//                       hint: 'Your full name',
//                       icon: Icons.person_outline_rounded,
//                       validator: (v) =>
//                       (v == null || v.trim().isEmpty)
//                           ? 'Name is required'
//                           : null,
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
//                             onChanged: (v) =>
//                                 setState(() => _gender = v),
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
//                       onChanged: (v) =>
//                           setState(() => _birthStar = v),
//                       validator: (v) =>
//                       v == null ? 'Please select birth star' : null,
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
//                         if (v == null || v.trim().isEmpty)
//                           return 'Email is required';
//                         if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v))
//                           return 'Enter a valid email';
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
//                         if (v == null || v.trim().isEmpty)
//                           return 'Phone is required';
//                         if (!RegExp(r'^[0-9]{10}$').hasMatch(v))
//                           return 'Enter a valid 10-digit number';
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
//                             (v == null || v.trim().isEmpty)
//                                 ? 'Required'
//                                 : null,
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
//                               if (v == null || v.trim().isEmpty)
//                                 return 'Required';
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
//                             (v == null || v.trim().isEmpty)
//                                 ? 'Required'
//                                 : null,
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
//                             (v == null || v.trim().isEmpty)
//                                 ? 'Required'
//                                 : null,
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
//                             onChanged: (v) =>
//                                 setState(() => _state = v),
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
//                             onChanged: (v) =>
//                                 setState(() => _country = v),
//                             validator: (v) =>
//                             v == null ? 'Required' : null,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   _buildSaveButton(),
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
//   Widget _buildPhotoSection() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         child: Column(
//           children: [
//             GestureDetector(
//               onTap: _chooseImage,
//               child: Container(
//                 width: 88,
//                 height: 88,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: saffron, width: 2),
//                   color: surfaceBrown,
//                 ),
//                 child: ClipOval(
//                   child: _selectedImage != null
//                       ? Image.file(_selectedImage!, fit: BoxFit.cover)
//                       : _photo_.isNotEmpty
//                       ? Image.network(
//                     _photo_,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => const Icon(
//                       Icons.person_outline_rounded,
//                       color: dimBrown,
//                       size: 36,
//                     ),
//                   )
//                       : const Icon(
//                     Icons.camera_alt_outlined,
//                     color: dimBrown,
//                     size: 30,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'TAP TO CHANGE PHOTO',
//               style: TextStyle(
//                 fontSize: 10,
//                 color: dimBrown,
//                 letterSpacing: 1.5,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOrnament() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(width: 48, height: 0.5, color: border),
//           const SizedBox(width: 8),
//           Container(
//             width: 5, height: 5,
//             decoration: const BoxDecoration(
//                 shape: BoxShape.circle, color: saffron),
//           ),
//           const SizedBox(width: 8),
//           const Text(
//             'Yathisha Bliss',
//             style: TextStyle(
//               fontFamily: 'serif',
//               fontStyle: FontStyle.italic,
//               fontSize: 13,
//               color: dimBrown,
//               letterSpacing: 1,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             width: 5, height: 5,
//             decoration: const BoxDecoration(
//                 shape: BoxShape.circle, color: saffron),
//           ),
//           const SizedBox(width: 8),
//           Container(width: 48, height: 0.5, color: border),
//         ],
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
//             child: Container(
//               height: 0.5,
//               color: const Color(0xFF5C2D0030),
//             ),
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
//   InputDecoration _inputDeco({
//     required String hint,
//     IconData? icon,
//     Widget? suffix,
//   }) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
//       filled: true,
//       fillColor: surfaceBrown,
//       suffixIcon: suffix ??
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
//       contentPadding:
//       const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
//       decoration: _inputDeco(hint: hint, icon: icon),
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
//       decoration: _inputDeco(
//         hint: hint,
//         suffix: IconButton(
//           icon: Icon(
//             obscure
//                 ? Icons.visibility_outlined
//                 : Icons.visibility_off_outlined,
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
//         padding:
//         const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
//                     ? '${_dob!.day.toString().padLeft(2, '0')}/'
//                     '${_dob!.month.toString().padLeft(2, '0')}/'
//                     '${_dob!.year}'
//                     : 'DD / MM / YYYY',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: _dob != null
//                       ? gold
//                       : border.withOpacity(0.6),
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
//       decoration: _inputDeco(hint: hint),
//       hint: Text(hint,
//           style: TextStyle(
//               color: border.withOpacity(0.6), fontSize: 13)),
//       items: items
//           .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//           .toList(),
//     );
//   }
//
//   Widget _buildSaveButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton.icon(
//         onPressed: () {
//           if (_formKey.currentState!.validate()) {
//             _sendData();
//           } else {
//             Fluttertoast.showToast(
//                 msg: 'Please fix errors in the form');
//           }
//         },
//         icon: const Icon(Icons.save_outlined, size: 17),
//         label: const Text(
//           'Save Changes',
//           style: TextStyle(
//             fontFamily: 'serif',
//             fontSize: 16,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 0.5,
//           ),
//         ),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 0,
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'dart:io';

import 'package:japa_counter/user_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key, required this.title});
  final String title;

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);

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
  String _photo_ = '';
  DateTime? _dob;
  String? _gender;
  String? _birthStar;
  String? _state;
  String? _country;
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = true;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _stars = [
    'Ashwini','Bharani','Krittika','Rohini','Mrigashira',
    'Ardra','Punarvasu','Pushya','Ashlesha','Magha',
    'Purva Phalguni','Uttara Phalguni','Hasta','Chitra',
    'Swati','Vishakha','Anuradha','Jyeshtha','Mula',
    'Purva Ashadha','Uttara Ashadha','Shravana','Dhanishta',
    'Shatabhisha','Purva Bhadrapada','Uttara Bhadrapada','Revati',
  ];
  final List<String> _states = [
    'Andhra Pradesh','Arunachal Pradesh','Assam','Bihar',
    'Chhattisgarh','Goa','Gujarat','Haryana','Himachal Pradesh',
    'Jharkhand','Karnataka','Kerala','Madhya Pradesh','Maharashtra',
    'Manipur','Meghalaya','Mizoram','Nagaland','Odisha','Punjab',
    'Rajasthan','Sikkim','Tamil Nadu','Telangana','Tripura',
    'Uttar Pradesh','Uttarakhand','West Bengal',
  ];
  final List<String> _countries = [
    'India','UAE','USA','UK','Canada',
    'Australia','Singapore','Malaysia','Other',
  ];

  @override
  void initState() {
    super.initState();
    _getData();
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

  Future<void> _getData() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? token = sh.getString('token');

      if (url == null || url.isEmpty) {
        Fluttertoast.showToast(msg: 'Server URL not found');
        setState(() => _loading = false);
        return;
      }

      final uri = Uri.parse('$url/api/profile/');
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
        },
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['status'] == 'ok') {
        final data = body['data'] ?? {};
        DateTime? parsedDob;
        try {
          if ((data['dob'] ?? '').toString().isNotEmpty) {
            parsedDob = DateTime.parse(data['dob'].toString());
          }
        } catch (_) {}

        setState(() {
          _nameCtrl.text = data['name']?.toString() ?? '';
          _emailCtrl.text = data['email']?.toString() ?? '';
          _phoneCtrl.text = data['phone']?.toString() ?? '';
          _placeCtrl.text = data['place']?.toString() ?? '';
          _postCtrl.text = data['post']?.toString() ?? '';
          _pinCtrl.text = data['pin']?.toString() ?? '';
          _districtCtrl.text = data['district']?.toString() ?? '';
          _dob = parsedDob;
          _gender = _genders.contains(data['gender']?.toString())
              ? data['gender'].toString()
              : null;
          _birthStar = _stars.contains(data['birthstar']?.toString())
              ? data['birthstar'].toString()
              : _stars.contains(data['birth_star']?.toString())
              ? data['birth_star'].toString()
              : null;
          _state = _states.contains(data['state']?.toString())
              ? data['state'].toString()
              : null;
          _country = _countries.contains(data['country']?.toString())
              ? data['country'].toString()
              : null;
          _photo_ = data['photo']?.toString() ?? '';
          _loading = false;
        });
      } else {
        Fluttertoast.showToast(
          msg: body['message']?.toString() ?? 'Profile not found',
        );
        setState(() => _loading = false);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      setState(() => _loading = false);
    }
  }

  Future<void> _chooseImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    } else {
      Fluttertoast.showToast(msg: 'No image selected');
    }
  }

  Future<void> _pickDOB() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20),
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

  Future<void> _sendData() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? token = sh.getString('token');

      if (url == null || url.isEmpty || token == null || token.isEmpty) {
        Fluttertoast.showToast(msg: 'Session error. Please login again.');
        return;
      }

      final uri = Uri.parse('$url/api/edit-profile/');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Token $token';

      request.fields['name'] = _nameCtrl.text.trim();
      request.fields['email'] = _emailCtrl.text.trim();
      request.fields['phone_no'] = _phoneCtrl.text.trim();
      request.fields['place'] = _placeCtrl.text.trim();
      request.fields['Post'] = _postCtrl.text.trim();
      request.fields['PinCode'] = _pinCtrl.text.trim();
      request.fields['District'] = _districtCtrl.text.trim();
      request.fields['DOB'] = _dob != null
          ? '${_dob!.year}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}'
          : '';
      request.fields['Gender'] = _gender ?? '';
      request.fields['birth_star'] = _birthStar ?? '';
      request.fields['state'] = _state ?? '';
      request.fields['country'] = _country ?? '';

      if (_selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', _selectedImage!.path),
        );
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: 'Profile updated successfully.');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message']?.toString() ?? 'Update failed. Please try again.',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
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
              'Edit Profile',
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
          body: _loading
              ? const Center(
            child: CircularProgressIndicator(
              color: saffron,
              strokeWidth: 2,
            ),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 36),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPhotoSection(),
                  _buildOrnament(),
                  _buildSectionHeader('Personal info'),
                  _buildField(
                    label: 'Full name',
                    child: _buildInput(
                      controller: _nameCtrl,
                      hint: 'Your full name',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Name is required'
                          : null,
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
                      validator: (v) =>
                      v == null ? 'Please select birth star' : null,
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
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!RegExp(r'\S+@\S+\.\S+').hasMatch(v)) {
                          return 'Enter a valid email';
                        }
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
                        if (v == null || v.trim().isEmpty) {
                          return 'Phone is required';
                        }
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
                            (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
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
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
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
                            (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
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
                            (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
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
                  const SizedBox(height: 8),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _chooseImage,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: saffron, width: 2),
                  color: surfaceBrown,
                ),
                child: ClipOval(
                  child: _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.cover)
                      : _photo_.isNotEmpty
                      ? Image.network(
                    _photo_,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person_outline_rounded,
                      color: dimBrown,
                      size: 36,
                    ),
                  )
                      : const Icon(
                    Icons.camera_alt_outlined,
                    color: dimBrown,
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'TAP TO CHANGE PHOTO',
              style: TextStyle(
                fontSize: 10,
                color: dimBrown,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrnament() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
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
          const SizedBox(width: 8),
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
          const SizedBox(width: 8),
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
            child: Container(
              height: 0.5,
              color: const Color(0xFF5C2D0030),
            ),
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

  InputDecoration _inputDeco({
    required String hint,
    IconData? icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
      filled: true,
      fillColor: surfaceBrown,
      suffixIcon: suffix ??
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
      decoration: _inputDeco(hint: hint, icon: icon),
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
      decoration: _inputDeco(hint: hint),
      hint: Text(
        hint,
        style: TextStyle(color: border.withOpacity(0.6), fontSize: 13),
      ),
      items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _sendData();
          } else {
            Fluttertoast.showToast(msg: 'Please fix errors in the form');
          }
        },
        icon: const Icon(Icons.save_outlined, size: 17),
        label: const Text(
          'Save Changes',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}