// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:japa_counter/editprofile.dart';
// import 'package:japa_counter/user_home.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ViewProfilePage extends StatefulWidget {
//   const ViewProfilePage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewProfilePage> createState() => _ViewProfilePageState();
// }
//
// class _ViewProfilePageState extends State<ViewProfilePage> {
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
//   // ── Data fields ───────────────────────────────────────────────
//   String name_      = '';
//   String dob_       = '';
//   String gender_    = '';
//   String email_     = '';
//   String phone_     = '';
//   String place_     = '';
//   String post_      = '';
//   String pin_       = '';
//   String district_  = '';
//   String state_     = '';
//   String country_   = '';
//   String birthStar_ = '';
//   String photo_     = '';
//   bool   _loading   = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProfile();
//   }
//
//   Future<void> _loadProfile() async {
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
//           setState(() {
//             name_      = body['name']       ?? '';
//             dob_       = body['dob']        ?? '';
//             gender_    = body['gender']     ?? '';
//             email_     = body['email']      ?? '';
//             phone_     = body['phone']      ?? '';
//             place_     = body['place']      ?? '';
//             post_      = body['post']       ?? '';
//             pin_       = body['pin']        ?? '';
//             district_  = body['district']   ?? '';
//             state_     = body['state']      ?? '';
//             country_   = body['country']    ?? '';
//             birthStar_ = body['birth_star'] ?? '';
//             photo_     = img_url+body['photo'];
//             _loading = false;
//           });
//         } else {
//           Fluttertoast.showToast(msg: 'Not Found');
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
//   // ── Build ─────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async{
//         Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));
//         return true;
//       },
//       child: Scaffold(
//         backgroundColor: deepBrown,
//         appBar: AppBar(
//           backgroundColor: richBrown,
//           elevation: 0,
//           centerTitle: true,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios_new_rounded,
//                 color: mutedGold, size: 18),
//             onPressed: () =>Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage())),
//
//           ),
//           title: const Text(
//             'My Profile',
//             style: TextStyle(
//               fontFamily: 'serif',
//               fontSize: 18,
//               color: gold,
//               fontWeight: FontWeight.w500,
//               letterSpacing: 0.5,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.push(context, MaterialPageRoute(
//                     builder: (_) => EditProfile(title: 'Edit Profile')));
//               },
//               child: const Text(
//                 'Edit',
//                 style: TextStyle(color: saffron, fontSize: 12),
//               ),
//             ),
//           ],
//           bottom: PreferredSize(
//             preferredSize: const Size.fromHeight(0.5),
//             child: Container(height: 0.5, color: border),
//           ),
//         ),
//         body: _loading
//             ? const Center(
//           child: CircularProgressIndicator(
//             color: saffron,
//             strokeWidth: 2,
//           ),
//         )
//             : SingleChildScrollView(
//           child: Column(
//             children: [
//               _buildHero(),
//               _buildOrnamentDivider(),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSectionHeader('Personal info'),
//                     _buildGrid([
//                       _buildInfoTile(
//                         icon: Icons.calendar_today_outlined,
//                         label: 'Date of birth',
//                         value: dob_.isNotEmpty ? dob_ : '—',
//                       ),
//                       _buildInfoTile(
//                         icon: Icons.auto_awesome_outlined,
//                         label: 'Birth star',
//                         value: birthStar_.isNotEmpty ? birthStar_ : '—',
//                       ),
//                     ]),
//                     _buildInfoRow(
//                       icon: Icons.wc_outlined,
//                       label: 'Gender',
//                       value: gender_.isNotEmpty ? gender_ : '—',
//                     ),
//                     _buildSectionHeader('Contact'),
//                     _buildInfoRow(
//                       icon: Icons.phone_outlined,
//                       label: 'Phone number',
//                       value: phone_.isNotEmpty ? phone_ : '—',
//                     ),
//                     _buildInfoRow(
//                       icon: Icons.mail_outline_rounded,
//                       label: 'Email address',
//                       value: email_.isNotEmpty ? email_ : '—',
//                     ),
//                     _buildSectionHeader('Location'),
//                     _buildGrid([
//                       _buildInfoTile(
//                         icon: Icons.location_on_outlined,
//                         label: 'Place',
//                         value: place_.isNotEmpty ? place_ : '—',
//                       ),
//                       _buildInfoTile(
//                         icon: Icons.markunread_mailbox_outlined,
//                         label: 'Pin code',
//                         value: pin_.isNotEmpty ? pin_ : '—',
//                       ),
//                     ]),
//                     _buildGrid([
//                       _buildInfoTile(
//                         icon: Icons.local_post_office_outlined,
//                         label: 'Post',
//                         value: post_.isNotEmpty ? post_ : '—',
//                       ),
//                       _buildInfoTile(
//                         icon: Icons.map_outlined,
//                         label: 'District',
//                         value: district_.isNotEmpty ? district_ : '—',
//                       ),
//                     ]),
//                     _buildGrid([
//                       _buildInfoTile(
//                         icon: Icons.terrain_outlined,
//                         label: 'State',
//                         value: state_.isNotEmpty ? state_ : '—',
//                       ),
//                       _buildInfoTile(
//                         icon: Icons.public_outlined,
//                         label: 'Country',
//                         value: country_.isNotEmpty ? country_ : '—',
//                       ),
//                     ]),
//                     const SizedBox(height: 8),
//                     _buildEditButton(),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Hero ──────────────────────────────────────────────────────
//   Widget _buildHero() {
//     return Container(
//       width: double.infinity,
//       color: richBrown,
//       padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//       child: Column(
//         children: [
//           // Avatar
//           Container(
//             width: 90,
//             height: 90,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: saffron, width: 2),
//               color: surfaceBrown,
//             ),
//             child: ClipOval(
//               child: photo_.isNotEmpty
//                   ? Image.network(
//                 photo_,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => const Icon(
//                   Icons.person_outline_rounded,
//                   color: dimBrown,
//                   size: 40,
//                 ),
//               )
//                   : const Icon(
//                 Icons.person_outline_rounded,
//                 color: dimBrown,
//                 size: 40,
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//
//           // Name
//           Text(
//             name_.isNotEmpty ? name_ : 'Your Name',
//             style: const TextStyle(
//               fontFamily: 'serif',
//               fontSize: 22,
//               fontWeight: FontWeight.w600,
//               color: gold,
//               letterSpacing: 0.3,
//             ),
//           ),
//           const SizedBox(height: 4),
//
//           // Email under name
//           Text(
//             email_.isNotEmpty ? email_ : '',
//             style: const TextStyle(
//               fontSize: 12,
//               color: dimBrown,
//               letterSpacing: 0.3,
//             ),
//           ),
//           const SizedBox(height: 12),
//
//           // Gender + Birth star badges
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               if (gender_.isNotEmpty) _buildBadge(Icons.wc_outlined, gender_),
//               if (gender_.isNotEmpty && birthStar_.isNotEmpty)
//                 const SizedBox(width: 8),
//               if (birthStar_.isNotEmpty)
//                 _buildBadge(Icons.auto_awesome_outlined, birthStar_),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBadge(IconData icon, String label) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: border, width: 0.5),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, color: mutedGold, size: 13),
//           const SizedBox(width: 5),
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 11,
//               color: mutedGold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Ornament divider ──────────────────────────────────────────
//   Widget _buildOrnamentDivider() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
//       child: Row(
//         children: [
//           Expanded(child: Container(height: 0.5, color: border.withOpacity(0.4))),
//           const SizedBox(width: 8),
//           Container(
//             width: 5, height: 5,
//             decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
//           ),
//           const SizedBox(width: 8),
//           const Text(
//             'PERSONAL DETAILS',
//             style: TextStyle(
//               fontSize: 10,
//               color: dimBrown,
//               letterSpacing: 2,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             width: 5, height: 5,
//             decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
//           ),
//           const SizedBox(width: 8),
//           Expanded(child: Container(height: 0.5, color: border.withOpacity(0.4))),
//         ],
//       ),
//     );
//   }
//
//   // ── Section header ────────────────────────────────────────────
//   Widget _buildSectionHeader(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 16, bottom: 10),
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
//               color: border.withOpacity(0.3),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Full-width info row ───────────────────────────────────────
//   Widget _buildInfoRow({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: border.withOpacity(0.4), width: 0.5),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, color: dimBrown, size: 17),
//           const SizedBox(width: 12),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label.toUpperCase(),
//                 style: const TextStyle(
//                   fontSize: 9,
//                   color: border,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 value,
//                 style: const TextStyle(fontSize: 13, color: gold),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── 2-column grid ─────────────────────────────────────────────
//   Widget _buildGrid(List<Widget> children) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         children: [
//           Expanded(child: children[0]),
//           const SizedBox(width: 8),
//           Expanded(child: children.length > 1 ? children[1] : const SizedBox()),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoTile({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//       decoration: BoxDecoration(
//         color: surfaceBrown,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: border.withOpacity(0.4), width: 0.5),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, color: dimBrown, size: 15),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label.toUpperCase(),
//                   style: const TextStyle(
//                     fontSize: 9,
//                     color: border,
//                     letterSpacing: 1,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(fontSize: 12, color: gold),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Edit button ───────────────────────────────────────────────
//   Widget _buildEditButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton.icon(
//         onPressed: () {
//           Navigator.push(context, MaterialPageRoute(
//             builder: (_) => EditProfile(title: 'Edit Profile')));
//         },
//         icon: const Icon(Icons.edit_outlined, size: 17),
//         label: const Text(
//           'Edit Profile',
//           style: TextStyle(
//             fontFamily: 'serif',
//             fontSize: 15,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 0.5,
//           ),
//         ),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: saffron,
//           foregroundColor: deepBrown,
//           padding: const EdgeInsets.symmetric(vertical: 14),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 0,
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:japa_counter/editprofile.dart';
import 'package:japa_counter/user_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ViewProfilePage extends StatefulWidget {
  const ViewProfilePage({super.key, required this.title});
  final String title;

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage> {
  static const Color deepBrown = Color(0xFF120800);
  static const Color richBrown = Color(0xFF1A0800);
  static const Color surfaceBrown = Color(0xFF1A0D00);
  static const Color border = Color(0xFF5C2D00);
  static const Color saffron = Color(0xFFC87820);
  static const Color gold = Color(0xFFF5C842);
  static const Color mutedGold = Color(0xFFA06828);
  static const Color dimBrown = Color(0xFF8B4A10);

  String name_ = '';
  String dob_ = '';
  String gender_ = '';
  String email_ = '';
  String phone_ = '';
  String place_ = '';
  String post_ = '';
  String pin_ = '';
  String district_ = '';
  String state_ = '';
  String country_ = '';
  String birthStar_ = '';
  String photo_ = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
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
        setState(() {
          name_ = data['name']?.toString() ?? '';
          dob_ = data['dob']?.toString() ?? '';
          gender_ = data['gender']?.toString() ?? '';
          email_ = data['email']?.toString() ?? '';
          phone_ = data['phone']?.toString() ?? '';
          place_ = data['place']?.toString() ?? '';
          post_ = data['post']?.toString() ?? '';
          pin_ = data['pin']?.toString() ?? '';
          district_ = data['district']?.toString() ?? '';
          state_ = data['state']?.toString() ?? '';
          country_ = data['country']?.toString() ?? '';
          birthStar_ = data['birthstar']?.toString() ??
              data['birth_star']?.toString() ?? '';
          photo_ = data['photo']?.toString() ?? '';
          _loading = false;
        });
      } else {
        Fluttertoast.showToast(
          msg: body['message']?.toString() ?? 'Failed to load profile',
        );
        setState(() => _loading = false);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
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
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomePage()),
            ),
          ),
          title: const Text(
            'My Profile',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              color: gold,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfile(title: 'Edit Profile'),
                  ),
                );
              },
              child: const Text(
                'Edit',
                style: TextStyle(color: saffron, fontSize: 12),
              ),
            ),
          ],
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
          child: Column(
            children: [
              _buildHero(),
              _buildOrnamentDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Personal info'),
                    _buildGrid([
                      _buildInfoTile(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date of birth',
                        value: dob_.isNotEmpty ? dob_ : '—',
                      ),
                      _buildInfoTile(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Birth star',
                        value: birthStar_.isNotEmpty ? birthStar_ : '—',
                      ),
                    ]),
                    _buildInfoRow(
                      icon: Icons.wc_outlined,
                      label: 'Gender',
                      value: gender_.isNotEmpty ? gender_ : '—',
                    ),
                    _buildSectionHeader('Contact'),
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone number',
                      value: phone_.isNotEmpty ? phone_ : '—',
                    ),
                    _buildInfoRow(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email address',
                      value: email_.isNotEmpty ? email_ : '—',
                    ),
                    _buildSectionHeader('Location'),
                    _buildGrid([
                      _buildInfoTile(
                        icon: Icons.location_on_outlined,
                        label: 'Place',
                        value: place_.isNotEmpty ? place_ : '—',
                      ),
                      _buildInfoTile(
                        icon: Icons.markunread_mailbox_outlined,
                        label: 'Pin code',
                        value: pin_.isNotEmpty ? pin_ : '—',
                      ),
                    ]),
                    _buildGrid([
                      _buildInfoTile(
                        icon: Icons.local_post_office_outlined,
                        label: 'Post',
                        value: post_.isNotEmpty ? post_ : '—',
                      ),
                      _buildInfoTile(
                        icon: Icons.map_outlined,
                        label: 'District',
                        value: district_.isNotEmpty ? district_ : '—',
                      ),
                    ]),
                    _buildGrid([
                      _buildInfoTile(
                        icon: Icons.terrain_outlined,
                        label: 'State',
                        value: state_.isNotEmpty ? state_ : '—',
                      ),
                      _buildInfoTile(
                        icon: Icons.public_outlined,
                        label: 'Country',
                        value: country_.isNotEmpty ? country_ : '—',
                      ),
                    ]),
                    const SizedBox(height: 8),
                    _buildEditButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    final imageUrl = photo_.startsWith('http') ? photo_ : photo_;
    return Container(
      width: double.infinity,
      color: richBrown,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: saffron, width: 2),
              color: surfaceBrown,
            ),
            child: ClipOval(
              child: imageUrl.isNotEmpty
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.person_outline_rounded,
                  color: dimBrown,
                  size: 40,
                ),
              )
                  : const Icon(
                Icons.person_outline_rounded,
                color: dimBrown,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name_.isNotEmpty ? name_ : 'Your Name',
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: gold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email_.isNotEmpty ? email_ : '',
            style: const TextStyle(
              fontSize: 12,
              color: dimBrown,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (gender_.isNotEmpty) _buildBadge(Icons.wc_outlined, gender_),
              if (gender_.isNotEmpty && birthStar_.isNotEmpty)
                const SizedBox(width: 8),
              if (birthStar_.isNotEmpty)
                _buildBadge(Icons.auto_awesome_outlined, birthStar_),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: mutedGold, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: mutedGold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrnamentDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        children: [
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.4))),
          const SizedBox(width: 8),
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
          ),
          const SizedBox(width: 8),
          const Text(
            'PERSONAL DETAILS',
            style: TextStyle(
              fontSize: 10,
              color: dimBrown,
              letterSpacing: 2,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: saffron),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 0.5, color: border.withOpacity(0.4))),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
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
              color: border.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withOpacity(0.4), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: dimBrown, size: 17),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 9,
                  color: border,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 13, color: gold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: children[0]),
          const SizedBox(width: 8),
          Expanded(child: children.length > 1 ? children[1] : const SizedBox()),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: surfaceBrown,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withOpacity(0.4), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: dimBrown, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9,
                    color: border,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 12, color: gold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditProfile(title: 'Edit Profile'),
            ),
          );
        },
        icon: const Icon(Icons.edit_outlined, size: 17),
        label: const Text(
          'Edit Profile',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: deepBrown,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}