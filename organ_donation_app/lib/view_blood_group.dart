// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// class BloodGroupListPage extends StatefulWidget {
//   final String bankId;
//   final String bankName;
//
//   const BloodGroupListPage({
//     super.key,
//     required this.bankId,
//     required this.bankName,
//   });
//
//   @override
//   _BloodGroupListPageState createState() => _BloodGroupListPageState();
// }
//
// class _BloodGroupListPageState extends State<BloodGroupListPage> {
//   List bloodGroups = [];
//   bool loading = true;
//   String? ip;
//
//   // Get backend base URL
//   Future<String> getBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     ip = prefs.getString("url");
//     return ip ?? "";
//   }
//
//   // Load blood groups for this bank
//   Future<void> loadBloodGroups() async {
//     String baseUrl = await getBaseUrl();
//     var response = await http.get(
//         Uri.parse("$baseUrl/myapp/user_view_blood_groups/${widget.bankId}/"));
//
//     var data = json.decode(response.body);
//     if (data['status'] == "ok") {
//       setState(() {
//         bloodGroups = data['blood_groups'];
//         loading = false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loadBloodGroups();
//   }
//
//   // Function to open blood request dialog
//   void openRequestDialog(int index) {
//     TextEditingController nameController = TextEditingController();
//     TextEditingController emailController = TextEditingController();
//     TextEditingController phoneController = TextEditingController();
//     TextEditingController requestController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text("Send Blood Request"),
//           content: SingleChildScrollView(
//             child: Column(
//               children: [
//                 TextField(
//                   controller: nameController,
//                   decoration: InputDecoration(labelText: "Name"),
//                 ),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(labelText: "Email"),
//                 ),
//                 TextField(
//                   controller: phoneController,
//                   decoration: InputDecoration(labelText: "Phone"),
//                 ),
//                 TextField(
//                   controller: requestController,
//                   decoration: InputDecoration(labelText: "Request Note"),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () async {
//                 SharedPreferences prefs =
//                 await SharedPreferences.getInstance();
//                 String? ip = prefs.getString("url");
//
//                 var response = await http.post(
//                   Uri.parse("$ip/myapp/user_request_blood/"),
//                   body: {
//                     "user_id": prefs.getString("lid")!, // your user id
//                     "blood_group_id":
//                     bloodGroups[index]['id'].toString(), // blood group
//                     "name": nameController.text.trim(),
//                     "email": emailController.text.trim(),
//                     "phone": phoneController.text.trim(),
//                     "request": requestController.text.trim(),
//                   },
//                 );
//
//                 var data = json.decode(response.body);
//                 if (data['status'] == "ok") {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text("Request sent successfully")),
//                   );
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text("Failed to send request")),
//                   );
//                 }
//               },
//               child: Text("Send"),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: Text("Cancel"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Blood Groups - ${widget.bankName}"),
//         backgroundColor: Colors.red,
//       ),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : bloodGroups.isEmpty
//           ? Center(child: Text("No blood groups found"))
//           : ListView.builder(
//         itemCount: bloodGroups.length,
//         itemBuilder: (context, index) {
//           var group = bloodGroups[index];
//           return Card(
//             margin: EdgeInsets.all(10),
//             child: ListTile(
//               title: Text("${group['blood_grp']}"),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("Quantity: ${group['quantity']}"),
//                   Text("Status: ${group['status']}"),
//                 ],
//               ),
//               trailing: ElevatedButton(
//                 onPressed: () => openRequestDialog(index),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   padding: EdgeInsets.symmetric(
//                       horizontal: 10, vertical: 8),
//                 ),
//                 child: Text(
//                   "Request",
//                   style: TextStyle(fontSize: 12),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BloodGroupListPage extends StatefulWidget {
  final String bankId;
  final String bankName;

  const BloodGroupListPage({
    super.key,
    required this.bankId,
    required this.bankName,
  });

  @override
  State<BloodGroupListPage> createState() => _BloodGroupListPageState();
}

class _BloodGroupListPageState extends State<BloodGroupListPage> {
  List<dynamic> bloodGroups = [];
  bool isLoading = true;
  String? baseUrl;

  Future<void> _loadBloodGroups() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url") ?? "";

    if (baseUrl!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Server URL not configured")),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/myapp/user_view_blood_groups/${widget.bankId}/"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "ok" && mounted) {
          setState(() {
            bloodGroups = data['blood_groups'] ?? [];
          });
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Connection failed: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadBloodGroups();
  }

  void _openRequestDialog(int index) {
    final group = bloodGroups[index];
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.bloodtype, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Request ${group['blood_grp']}",
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: "Your Name",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => v?.trim().isEmpty ?? true ? "Required" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return "Invalid email";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      if (v.trim().length < 10) return "Too short";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: noteCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Request Note / Urgency",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Current stock: ${group['quantity']} units",
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.send, size: 18),
              label: const Text("Send Request"),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final prefs = await SharedPreferences.getInstance();
                final userId = prefs.getString("lid") ?? "";
                final base = prefs.getString("url") ?? "";

                if (userId.isEmpty || base.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Session error. Please login again.")),
                  );
                  return;
                }

                try {
                  final response = await http.post(
                    Uri.parse("$base/myapp/user_request_blood/"),
                    body: {
                      "user_id": userId,
                      "blood_group_id": group['id'].toString(),
                      "name": nameCtrl.text.trim(),
                      "email": emailCtrl.text.trim(),
                      "phone": phoneCtrl.text.trim(),
                      "request": noteCtrl.text.trim(),
                    },
                  );

                  final data = json.decode(response.body);

                  if (!mounted) return;

                  if (data['status'] == "ok") {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Blood request sent successfully"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(data['message'] ?? "Failed to send request"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Network error: $e")),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Blood Groups - ${widget.bankName}"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadBloodGroups,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : bloodGroups.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bloodtype_outlined,
                  size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text("No blood groups available"),
              const SizedBox(height: 8),
              Text("Try again later", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bloodGroups.length,
          itemBuilder: (context, index) {
            final group = bloodGroups[index];
            final bg = group['blood_grp'] ?? "Unknown";
            final qty = group['quantity']?.toString() ?? "0";
            final status = group['status'] ?? "—";

            final isLow = int.tryParse(qty) != null && int.parse(qty) <= 5;

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    bg,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade800,
                    ),
                  ),
                ),
                title: Text(
                  bg,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Quantity: $qty units",
                          style: TextStyle(
                            color: isLow ? Colors.red.shade700 : null,
                            fontWeight: isLow ? FontWeight.w600 : null,
                          )),
                      const SizedBox(height: 2),
                      Text("Status: $status",
                          style: TextStyle(color: Colors.grey.shade700)),
                    ],
                  ),
                ),
                trailing: SizedBox(
                  width: 110, // ← Prevents layout crash
                  child: ElevatedButton(
                    onPressed: () => _openRequestDialog(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text("Request", style: TextStyle(fontSize: 13)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}