// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'editprofile.dart';
//
// class ProfileViewPage extends StatefulWidget {
//   const ProfileViewPage({super.key});
//
//   @override
//   _ProfileViewPageState createState() => _ProfileViewPageState();
// }
//
// class _ProfileViewPageState extends State<ProfileViewPage> {
//   String name = "";
//   String email = "";
//   String phone = "";
//   String place = "";
//   String district = "";
//   String area = "";
//   String bloodGrp = "";
//   String imageUrl = "";
//   String? userId;
//   bool loading = true;
//
//   // Get backend URL
//   Future<String> getBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? ip = prefs.getString("url");
//     return ip != null ? "$ip" : "";
//   }
//
//   Future<void> loadProfile() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//      userId = prefs.getString("lid");
//
//     if (userId == null) return;
//
//     String baseUrl = await getBaseUrl();
//     var response = await http.post(
//       Uri.parse("$baseUrl/myapp/userview_profile/"),
//       body: {"user_id": userId},
//     );
//
//     var data = json.decode(response.body);
//     if (data['status'] == "ok") {
//       setState(() {
//         name = data['name'] ?? "";
//         email = data['email'] ?? "";
//         phone = data['phone'] ?? "";
//         place = data['place'] ?? "";
//         district = data['district'] ?? "";
//         area = data['area'] ?? "";
//         bloodGrp = data['blood_grp'] ?? "";
//         imageUrl = data['photo'] ?? "";
//         loading = false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loadProfile();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("My Profile"),
//         backgroundColor: Colors.red,
//       ),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             CircleAvatar(
//               radius: 60,
//               backgroundImage:
//               imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
//               child:
//               imageUrl.isEmpty ? Icon(Icons.person, size: 60) : null,
//             ),
//             SizedBox(height: 20),
//             buildProfileRow("Name", name),
//             buildProfileRow("Email", email),
//             buildProfileRow("Phone", phone),
//             buildProfileRow("Place", place),
//             buildProfileRow("District", district),
//             buildProfileRow("Area", area),
//             buildProfileRow("Blood Group", bloodGrp),
//             SizedBox(height: 25),
//             ElevatedButton(
//               onPressed: () {
//                 // Navigate to Edit Profile page with current values
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => ProfileEditPage(
//                       userId: userId.toString(),
//                       name: name,
//                       email: email,
//                       phone: phone,
//                       place: place,
//                       district: district,
//                       area: area,
//                       bloodGrp: bloodGrp,
//                       imageUrl: imageUrl,
//                     ),
//                   ),
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 padding:
//                 EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//               ),
//               child: Text("Edit Profile"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildProfileRow(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Text(
//             "$label: ",
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(child: Text(value)),
//         ],
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:organ_donation_app/USerHome.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'editprofile.dart'; // your edit page

class ProfileViewPage extends StatefulWidget {
  const ProfileViewPage({super.key});

  @override
  State<ProfileViewPage> createState() => _ProfileViewPageState();
}

class _ProfileViewPageState extends State<ProfileViewPage> {
  String name = "";
  String email = "";
  String phone = "";
  String place = "";
  String district = "";
  String area = "";
  String bloodGrp = "";
  String imageUrl = "";
  String? userId;
  String? baseUrl;
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _initAndLoadProfile();
  }

  Future<void> _initAndLoadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url")?.trim();
    userId = prefs.getString("lid")?.trim();

    if (baseUrl == null || baseUrl!.isEmpty || userId == null || userId!.isEmpty) {
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Session expired or server not configured. Please login again."),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/userview_profile/"),
        body: {"user_id": userId},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == "ok" && mounted) {
          setState(() {
            name = data['name']?.trim() ?? "";
            email = data['email']?.trim() ?? "";
            phone = data['phone']?.trim() ?? "";
            place = data['place']?.trim() ?? "";
            district = data['district']?.trim() ?? "";
            area = data['area']?.trim() ?? "";
            bloodGrp = data['blood_grp']?.trim() ?? "";
            imageUrl = (data['photo']?.trim() ?? "");

            isLoading = false;
          });
        } else if (mounted) {
          setState(() {
            hasError = true;
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Failed to load profile")),
          );
        }
      } else if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Connection error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (builder)=>UserHome()));
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("My Profile"),
          centerTitle: true,
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: "Refresh Profile",
              onPressed: _loadProfile,
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _loadProfile,
          color: Colors.red.shade700,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : hasError
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 80, color: Colors.red.shade400),
                const SizedBox(height: 16),
                const Text(
                  "Failed to load profile",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  "Please check your connection or login status",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text("Try Again"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _loadProfile,
                ),
              ],
            ),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.red.shade50,
                  backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                  child: imageUrl.isEmpty
                      ? Icon(
                    Icons.person,
                    size: 80,
                    color: Colors.red.shade300,
                  )
                      : null,
                ),
                const SizedBox(height: 24),
                _buildInfoCard(),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.edit, size: 20),
                    label: const Text("Edit Profile", style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileEditPage(
                            userId: userId ?? "",
                            name: name,
                            email: email,
                            phone: phone,
                            place: place,
                            district: district,
                            area: area,
                            bloodGrp: bloodGrp,
                            imageUrl: imageUrl,
                          ),
                        ),
                      ).then((_) {
                        // Refresh profile when returning from edit
                        _loadProfile();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRow("Full Name", name),
            _buildDivider(),
            _buildRow("Email", email),
            _buildDivider(),
            _buildRow("Phone", phone),
            _buildDivider(),
            _buildRow("Place", place),
            _buildDivider(),
            _buildRow("District", district),
            _buildDivider(),
            _buildRow("Area", area),
            _buildDivider(),
            _buildRow("Blood Group", bloodGrp.isEmpty ? "Not set" : bloodGrp),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              "$label:",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "— Not set —" : value,
              style: TextStyle(
                color: value.isEmpty ? Colors.grey.shade600 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 16, color: Colors.grey.shade300);
  }
}