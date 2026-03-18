// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:organ_donation_app/viewProfile.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// class ProfileEditPage extends StatefulWidget {
//   final String userId;
//   final String name;
//   final String email;
//   final String phone;
//   final String place;
//   final String district;
//   final String area;
//   final String bloodGrp;
//   final String imageUrl;
//
//   const ProfileEditPage({
//     super.key,
//     required this.userId,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.place,
//     required this.district,
//     required this.area,
//     required this.bloodGrp,
//     required this.imageUrl,
//   });
//
//   @override
//   _ProfileEditPageState createState() => _ProfileEditPageState();
// }
//
// class _ProfileEditPageState extends State<ProfileEditPage> {
//   late TextEditingController nameController;
//   late TextEditingController emailController;
//   late TextEditingController phoneController;
//   late TextEditingController placeController;
//   late TextEditingController districtController;
//   late TextEditingController areaController;
//   late TextEditingController bloodGrpController;
//
//   File? selectedImage;
//   String imageUrl = "";
//   bool loading = false;
//   final ImagePicker _picker = ImagePicker();
//
//   @override
//   void initState() {
//     super.initState();
//     nameController = TextEditingController(text: widget.name);
//     emailController = TextEditingController(text: widget.email);
//     phoneController = TextEditingController(text: widget.phone);
//     placeController = TextEditingController(text: widget.place);
//     districtController = TextEditingController(text: widget.district);
//     areaController = TextEditingController(text: widget.area);
//     bloodGrpController = TextEditingController(text: widget.bloodGrp);
//     imageUrl = widget.imageUrl;
//   }
//
//   Future<void> pickImage() async {
//     final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
//     if (image != null) {
//       setState(() {
//         selectedImage = File(image.path);
//       });
//     }
//   }
//
//   Future<String> getBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? ip = prefs.getString("url");
//     return ip ?? "";
//   }
//
//   Future<void> updateProfile() async {
//     setState(() {
//       loading = true;
//     });
//
//     String baseUrl = await getBaseUrl();
//
//     var request = http.MultipartRequest(
//       'POST',
//       Uri.parse("$baseUrl/myapp/useredit_profile/"),
//     );
//
//     request.fields['user_id'] = widget.userId;
//     request.fields['name'] = nameController.text.trim();
//     request.fields['email'] = emailController.text.trim();
//     request.fields['phone'] = phoneController.text.trim();
//     request.fields['place'] = placeController.text.trim();
//     request.fields['district'] = districtController.text.trim();
//     request.fields['area'] = areaController.text.trim();
//     request.fields['blood_grp'] = bloodGrpController.text.trim();
//
//     if (selectedImage != null) {
//       request.files.add(await http.MultipartFile.fromPath(
//         'photo',
//         selectedImage!.path,
//       ));
//     }
//
//     var response = await request.send();
//
//     if (response.statusCode == 200) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Profile updated successfully")));
//       setState(() {
//         selectedImage = null;
//       });
//       Navigator.push(context, MaterialPageRoute(builder: (builder)=>ProfileViewPage()));
//
//     } else {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Profile update failed")));
//     }
//
//     setState(() {
//       loading = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Edit Profile"),
//         backgroundColor: Colors.red,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             GestureDetector(
//               onTap: pickImage,
//               child: CircleAvatar(
//                 radius: 60,
//                 backgroundImage: selectedImage != null
//                     ? FileImage(selectedImage!)
//                     : (imageUrl.isNotEmpty
//                     ? NetworkImage(imageUrl) as ImageProvider
//                     : null),
//                 child: selectedImage == null && imageUrl.isEmpty
//                     ? Icon(Icons.person, size: 60)
//                     : null,
//               ),
//             ),
//             SizedBox(height: 15),
//             buildTextField("Name", nameController),
//             SizedBox(height: 15),
//             buildTextField("Email", emailController),
//             SizedBox(height: 15),
//             buildTextField("Phone", phoneController),
//             SizedBox(height: 15),
//             buildTextField("Place", placeController),
//             SizedBox(height: 15),
//             buildTextField("District", districtController),
//             SizedBox(height: 15),
//             buildTextField("Area", areaController),
//             SizedBox(height: 15),
//             buildTextField("Blood Group", bloodGrpController),
//             SizedBox(height: 25),
//             loading
//                 ? CircularProgressIndicator()
//                 : ElevatedButton(
//               onPressed: updateProfile,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
//               ),
//               child: Text("Save Changes"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildTextField(String label, TextEditingController controller) {
//     return TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(),
//       ),
//     );
//   }
// }




import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:organ_donation_app/viewProfile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ProfileEditPage extends StatefulWidget {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String place;
  final String district;
  final String area;
  final String bloodGrp;
  final String imageUrl;

  const ProfileEditPage({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.place,
    required this.district,
    required this.area,
    required this.bloodGrp,
    required this.imageUrl,
  });

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController placeController;
  late TextEditingController districtController;
  late TextEditingController areaController;
  late TextEditingController bloodGrpController;

  final _formKey = GlobalKey<FormState>();

  File? selectedImage;
  String imageUrl = "";
  bool isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    phoneController = TextEditingController(text: widget.phone);
    placeController = TextEditingController(text: widget.place);
    districtController = TextEditingController(text: widget.district);
    areaController = TextEditingController(text: widget.area);
    bloodGrpController = TextEditingController(text: widget.bloodGrp);
    imageUrl = widget.imageUrl;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    placeController.dispose();
    districtController.dispose();
    areaController.dispose();
    bloodGrpController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("url")?.trim() ?? "";
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final baseUrl = await _getBaseUrl();
      if (baseUrl.isEmpty) throw Exception("Server URL not configured");

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/myapp/useredit_profile/"),
      );

      request.fields.addAll({
        'user_id': widget.userId,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'place': placeController.text.trim(),
        'district': districtController.text.trim(),
        'area': areaController.text.trim(),
        'blood_grp': bloodGrpController.text.trim().toUpperCase(),
      });

      if (selectedImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'photo',
          selectedImage!.path,
        ));
      }

      final response = await request.send();

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated successfully"),
            backgroundColor: Colors.green,
          ),
        );

        // Clear selected image preview after success
        setState(() => selectedImage = null);

        // Go back to profile view and trigger refresh
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProfileViewPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Update failed: ${response.reasonPhrase}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString().split('\n').first}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return "Email is required";
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return "Enter a valid email";
    }
    return null;
  }
  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Remove everything except digits and +
    var cleaned = value.trim().replaceAll(RegExp(r'[^\d+]'), '');

    // Handle common Indian prefixes
    if (cleaned.startsWith('+91')) {
      cleaned = cleaned.substring(3);
    } else if (cleaned.startsWith('91')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('0')) {
      cleaned = cleaned.substring(1); // optional: remove leading 0
    }

    // Final check: exactly 10 digits
    if (cleaned.length != 10) {
      return 'Mobile number must be 10 digits (after country code)';
    }

    // Must start with 6–9
    if (!RegExp(r'^[6789]').hasMatch(cleaned)) {
      return 'Mobile number must start with 6, 7, 8 or 9';
    }

    return null;
  }

  String? _validateBloodGroup(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final upper = value.trim().toUpperCase();
    final validGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];
    if (!validGroups.contains(upper)) return "Invalid blood group (e.g., A+, O-, AB+)";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // Profile Picture
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 70,
                          backgroundColor: Colors.red.shade50,
                        backgroundImage: selectedImage != null
                            ? FileImage(selectedImage!)
                            : (imageUrl.isNotEmpty
                            ? NetworkImage(imageUrl) as ImageProvider<Object>
                            : null),
                          child: selectedImage == null && imageUrl.isEmpty
                              ? Icon(Icons.person, size: 80, color: Colors.red.shade300)
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade700,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Form Fields
                  _buildTextField("Full Name", nameController, validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Name is required";
                    return null;
                  }),
                  const SizedBox(height: 16),
                  _buildTextField("Email", emailController, keyboardType: TextInputType.emailAddress, validator: _validateEmail),
                  const SizedBox(height: 16),
                  _buildTextField("Phone Number", phoneController, keyboardType: TextInputType.phone, validator: _validatePhone),
                  const SizedBox(height: 16),
                  _buildTextField("Place", placeController),
                  const SizedBox(height: 16),
                  _buildTextField("District", districtController),
                  const SizedBox(height: 16),
                  _buildTextField("Area / Locality", areaController),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Blood Group (e.g., A+)",
                    bloodGrpController,
                    textCapitalization: TextCapitalization.characters,
                    validator: _validateBloodGroup,
                  ),

                  const SizedBox(height: 40),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Save Changes", style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                      onPressed: isLoading ? null : _updateProfile,
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator(color: Colors.red)),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
        TextCapitalization textCapitalization = TextCapitalization.none,
      }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade50,
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
      validator: validator,
    );
  }
}