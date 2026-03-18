// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'login.dart';
//
// void main() {
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: IpConfigPage(),
//     );
//   }
// }
//
// class IpConfigPage extends StatefulWidget {
//   @override
//   _IpConfigPageState createState() => _IpConfigPageState();
// }
//
// class _IpConfigPageState extends State<IpConfigPage> {
//   TextEditingController ipController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     loadIp();
//   }
//
//   // Load saved IP
//   void loadIp() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedIp = prefs.getString("url");
//     if (savedIp != null) {
//       setState(() {
//         ipController.text = savedIp;
//       });
//     }
//   }
//
//   // Save IP
//   void saveIp() async {
//     String ip = ipController.text.trim();
//
//     if (ip.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please enter IP address")),
//       );
//       return;
//     }
//
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.setString("url", 'http://$ip:8000');
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("IP Address Saved Successfully")),
//     );
//     Navigator.push(context, MaterialPageRoute(builder: (builder)=>LoginPage()));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Backend IP Configuration"),
//         backgroundColor: Colors.red,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             TextField(
//               controller: ipController,
//               decoration: InputDecoration(
//                 labelText: "Enter Backend IP",
//                 hintText: "192.168.1.10:8000",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: saveIp,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//               ),
//               child: Text("Save IP"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }











import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart'; // ← your LoginPage

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Organ & Blood Donation',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red.shade700, // life / blood red
          primary: Colors.red.shade700,
          secondary: Colors.red.shade300,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
      home: const IpConfigPage(),
    );
  }
}

class IpConfigPage extends StatefulWidget {
  const IpConfigPage({super.key});

  @override
  State<IpConfigPage> createState() => _IpConfigPageState();
}

class _IpConfigPageState extends State<IpConfigPage> {
  final _ipController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedIp();
  }

  Future<void> _loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString("url");
    if (savedUrl != null && mounted) {
      // remove http:// and port if you want to show clean IP
      final clean = savedUrl.replaceAll('http://', '').replaceAll(':8000', '');
      _ipController.text = clean;
    }
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final ip = _ipController.text.trim();
      final fullUrl = 'http://$ip:8000';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("url", fullUrl);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Server address saved successfully ✓"),
          backgroundColor: Colors.green.shade700,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        return false;
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero icon + title
                    Icon(
                      Icons.favorite,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),

                    Text(
                      "Save Lives",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    Text(
                      "Organ & Blood Donation Network",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    Text(
                      "Backend Server Address",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _ipController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.go,
                      decoration: const InputDecoration(
                        labelText: "IP Address or Domain",
                        hintText: "192.168.1.100 or myserver.example.com",
                        prefixIcon: Icon(Icons.link),
                        helperText: "We'll add http:// and :8000 automatically",
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter server address";
                        }
                        // Very basic validation — you can make it stricter
                        if (value.contains("http") || value.contains(":")) {
                          return "Just enter IP or domain (no http:// or port)";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 40),

                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveAndContinue,
                      icon: _isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                          : const Icon(Icons.save),
                      label: Text(_isLoading ? "Saving..." : "Save & Continue"),
                    ),

                    const SizedBox(height: 24),


                    const SizedBox(height: 40),

                    Text(
                      "Every connection helps someone receive the gift of life.",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }
}