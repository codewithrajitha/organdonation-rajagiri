import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyOwnBloodDonationDetails extends StatefulWidget {
  const MyOwnBloodDonationDetails({super.key});

  @override
  State<MyOwnBloodDonationDetails> createState() => _MyOwnBloodDonationDetailsState();
}

class _MyOwnBloodDonationDetailsState extends State<MyOwnBloodDonationDetails> {
  List<dynamic> bloodRecords = [];
  bool isLoading = true;
  String? baseUrl;
  String? userId;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url")?.trim();
    userId = prefs.getString("lid")?.trim();

    if (baseUrl == null || baseUrl!.isEmpty || userId == null || userId!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Session or server configuration missing. Please login again."),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    _loadBloodRecords();
  }

  Future<void> _loadBloodRecords() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/user_view_blood_from_blockchain/"),
        body: {"lid": userId ?? ""},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["status"] == "ok" && mounted) {
          setState(() {
            bloodRecords = data["data"] ?? [];
          });
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data["message"] ?? "Failed to load blockchain records"),
            ),
          );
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

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey.shade600;

    switch (status.toLowerCase()) {
      case "donated":
      case "approved":
      case "completed":
        return Colors.green.shade700;
      case "pending":
      case "processing":
        return Colors.orange.shade700;
      case "rejected":
      case "cancelled":
        return Colors.red.shade700;
      case "verified":
        return Colors.blue.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Blood Donation Records"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh Records",
            onPressed: _loadBloodRecords,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBloodRecords,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : bloodRecords.isEmpty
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
              const Text(
                "No blockchain blood records found",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                "Your donations will appear here once recorded",
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text("Refresh"),
                onPressed: _loadBloodRecords,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade700),
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bloodRecords.length,
          itemBuilder: (context, index) {
            final record = bloodRecords[index];

            final group = record['blood_group'] ?? "—";
            final qty = record['quantity']?.toString() ?? "—";
            final status = record['status'] ?? "unknown";
            // final blockchainId = record['blockchain_id'] ?? "—";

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
                    group,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade800,
                    ),
                  ),
                ),
                title: Text(
                  "Blood Group: $group",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Quantity: $qty units",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Text("Status: "),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Uncomment if you want to show blockchain ID
                      // const SizedBox(height: 4),
                      // Text("Blockchain ID: $blockchainId",
                      //     style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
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