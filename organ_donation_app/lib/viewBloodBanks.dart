// import 'package:flutter/material.dart';
// import 'package:organ_donation_app/view_blood_group.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// class BloodBankListPage extends StatefulWidget {
//   final String hospitalId;
//   final String hospitalName;
//
//   const BloodBankListPage({
//     super.key,
//     required this.hospitalId,
//     required this.hospitalName,
//   });
//
//   @override
//   _BloodBankListPageState createState() => _BloodBankListPageState();
// }
//
// class _BloodBankListPageState extends State<BloodBankListPage> {
//   List bloodbanks = [];
//   bool loading = true;
//   String? ip;
//
//   // Get backend URL
//   Future<String> getBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     ip = prefs.getString("url"); // backend base URL
//     return ip ?? "";
//   }
//
//   // Load blood banks for the hospital
//   Future<void> loadBloodBanks() async {
//     String baseUrl = await getBaseUrl();
//     var response = await http.post(
//       Uri.parse("$baseUrl/myapp/user_view_bloodbanks/"),
//       body: {"hospital_id": widget.hospitalId},
//     );
//
//     var data = json.decode(response.body);
//     if (data['status'] == "ok") {
//       setState(() {
//         bloodbanks = data['bloodbanks'];
//         loading = false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loadBloodBanks();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Blood Banks of ${widget.hospitalName}"),
//         backgroundColor: Colors.red,
//       ),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : ListView.builder(
//         itemCount: bloodbanks.length,
//         itemBuilder: (context, index) {
//           var bank = bloodbanks[index];
//           return Card(
//             margin: EdgeInsets.all(10),
//             child: ListTile(
//               leading: Icon(Icons.local_hospital, size: 50, color: Colors.red),
//               title: Text(bank['name'] ?? ""),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("Phone: ${bank['phone'] ?? ""}"),
//                   Text("Email: ${bank['email'] ?? ""}"),
//                 ],
//               ),
//               trailing: ElevatedButton(
//                 onPressed: () {
//                   // Navigate to BloodGroupListPage
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => BloodGroupListPage(
//                         bankId: bank['id'].toString(),
//                         bankName: bank['name'] ?? "",
//                       ),
//                     ),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                 ),
//                 child: Text("View Blood Groups", style: TextStyle(fontSize: 12)),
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

import 'package:organ_donation_app/view_blood_group.dart'; // your blood group page

class BloodBankListPage extends StatefulWidget {
  final String hospitalId;
  final String hospitalName;

  const BloodBankListPage({
    super.key,
    required this.hospitalId,
    required this.hospitalName,
  });

  @override
  State<BloodBankListPage> createState() => _BloodBankListPageState();
}

class _BloodBankListPageState extends State<BloodBankListPage> {
  List<dynamic> bloodbanks = [];
  bool isLoading = true;
  String? baseUrl;

  Future<void> _loadBloodBanks() async {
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
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/user_view_bloodbanks/"),
        body: {"hospital_id": widget.hospitalId},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "ok" && mounted) {
          setState(() {
            bloodbanks = data['bloodbanks'] ?? [];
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
    _loadBloodBanks();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Blood Banks - ${widget.hospitalName}"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadBloodBanks,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : bloodbanks.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bloodtype_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                "No blood banks found",
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                "Please check again later",
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bloodbanks.length,
          itemBuilder: (context, index) {
            final bank = bloodbanks[index];

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_hospital,
                    size: 32,
                    color: Colors.red,
                  ),
                ),
                title: Text(
                  bank['name'] ?? "Unnamed Blood Bank",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Phone: ${bank['phone'] ?? '—'}",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Email: ${bank['email'] ?? '—'}",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
                trailing: SizedBox(
                  width: 140, // ← Prevents "trailing consumes entire width" crash
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BloodGroupListPage(
                            bankId: bank['id'].toString(),
                            bankName: bank['name'] ?? "Blood Bank",
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text(
                      "View Blood Groups",
                      style: TextStyle(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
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