import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JeevanDaan - Donate Life',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red.shade700,
          primary: Colors.red.shade700,
          secondary: Colors.red.shade300,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
      home: const RegistrationPage(),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _placeController = TextEditingController();
  final _districtController = TextEditingController();
  final _areaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedBloodGroup;
  File? _selectedImage;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _imageError = false; // To show error for image

  final ImagePicker _picker = ImagePicker();

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-',
  ];

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() {
          _selectedImage = File(image.path);
          _imageError = false; // Clear error when image is picked
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to pick image: $e")),
        );
      }
    }
  }

  Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("url") ?? "";
  }

  Future<void> _submitRegistration() async {
    setState(() => _imageError = false);

    if (!_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        setState(() => _imageError = true);
      }
      return;
    }

    if (_selectedImage == null) {
      setState(() => _imageError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please upload a profile photo")),
      );
      return;
    }

    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select your blood group")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final baseUrl = await _getBaseUrl();
    if (baseUrl.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please configure server address first")),
        );
      }
      setState(() => _isLoading = false);
      return;
    }

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/myapp/userregister/"),
      );

      request.fields.addAll({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'place': _placeController.text.trim(),
        'district': _districtController.text.trim(),
        'area': _areaController.text.trim(),
        'blood_grp': _selectedBloodGroup!,
        'username': _usernameController.text.trim(),
        'password': _passwordController.text.trim(),
      });

      request.files.add(await http.MultipartFile.fromPath(
        'photo',
        _selectedImage!.path,
      ));

      final response = await request.send();

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Registration successful! Welcome to the family of life savers."),
            backgroundColor: Colors.green,
          ),
        );

        // Clear form
        _formKey.currentState?.reset();
        setState(() {
          _selectedImage = null;
          _selectedBloodGroup = null;
          _imageError = false;
          _nameController.clear();
          _emailController.clear();
          _phoneController.clear();
          _placeController.clear();
          _districtController.clear();
          _areaController.clear();
          _usernameController.clear();
          _passwordController.clear();
        });
      } else {
        final resp = await response.stream.bytesToString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration failed: ${response.statusCode}\n$resp")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Become a Life Saver"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),

                    // Profile photo with validation
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _imageError
                                      ? Colors.red
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 60,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: _selectedImage != null
                                    ? FileImage(_selectedImage!)
                                    : null,
                                child: _selectedImage == null
                                    ? const Icon(Icons.person, size: 60, color: Colors.grey)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Profile Photo (required)",
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          if (_imageError)
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text(
                                "Please select a profile photo",
                                style: TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (v) => (v?.trim().isEmpty ?? true) ? "Name is required" : null,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Email is required";
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                          return "Enter a valid email";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        prefixIcon: Icon(Icons.phone),
                        helperText: "6 to 9 digits (without country code)",
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Phone is required";
                        final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                        if (digits.length < 6 || digits.length > 9) {
                          return "Phone number must be 6–9 digits";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Blood Group Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedBloodGroup,
                      decoration: InputDecoration(
                        labelText: "Blood Group",
                        prefixIcon: const Icon(Icons.bloodtype),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      hint: const Text("Select your blood group"),
                      items: _bloodGroups.map((group) {
                        return DropdownMenuItem<String>(
                          value: group,
                          child: Text(group),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedBloodGroup = value);
                      },
                      validator: (value) =>
                      value == null ? "Blood group is required" : null,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _placeController,
                      decoration: const InputDecoration(
                        labelText: "Place / City",
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (v) => (v?.trim().isEmpty ?? true) ? "Place is required" : null,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _districtController,
                      decoration: const InputDecoration(
                        labelText: "District",
                        prefixIcon: Icon(Icons.map),
                      ),
                      validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? "District is required" : null,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _areaController,
                      decoration: const InputDecoration(
                        labelText: "Area / Locality",
                        prefixIcon: Icon(Icons.home),
                      ),
                      validator: (v) => (v?.trim().isEmpty ?? true) ? "Area is required" : null,
                    ),

                    const SizedBox(height: 28),

                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? "Username is required" : null,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Password is required";
                        if (v.length < 6) return "Password must be at least 6 characters";
                        return null;
                      },
                    ),

                    const SizedBox(height: 40),

                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _submitRegistration,
                      icon: _isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                          : const Icon(Icons.how_to_reg),
                      label: Text(_isLoading ? "Registering..." : "Register & Save Lives"),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      "Your registration can help save someone's life through blood or organ donation.",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _placeController.dispose();
    _districtController.dispose();
    _areaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}