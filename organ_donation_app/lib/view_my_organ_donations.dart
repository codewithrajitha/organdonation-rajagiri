import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyOwnOrganDonationDetails extends StatefulWidget {
  const MyOwnOrganDonationDetails({super.key});

  @override
  State<MyOwnOrganDonationDetails> createState() => _MyOwnOrganDonationDetailsState();
}

class _MyOwnOrganDonationDetailsState extends State<MyOwnOrganDonationDetails> {
  List<dynamic> organRecords = [];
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

    _loadOrganRecords();
  }

  Future<void> _loadOrganRecords() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/user_view_organ_from_blockchain/"),
        body: {"lid": userId ?? ""},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["status"] == "ok" && mounted) {
          setState(() {
            organRecords = data["data"] ?? [];
          });
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data["message"] ?? "Failed to load organ records"),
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
      case "registered":
      case "approved":
      case "donated":
      case "completed":
      case "matched":
        return Colors.green.shade700;
      case "pending":
      case "under review":
      case "waiting":
        return Colors.orange.shade700;
      case "rejected":
      case "cancelled":
      case "expired":
        return Colors.red.shade700;
      case "verified":
      case "confirmed":
        return Colors.blue.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Organ Donation Records"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh Records",
            onPressed: _loadOrganRecords,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrganRecords,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : organRecords.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite_border_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              const Text(
                "No organ donation records found",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                "Your registered donations will appear here",
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text("Refresh"),
                onPressed: _loadOrganRecords,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green.shade700,
                  side: BorderSide(color: Colors.green.shade700),
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: organRecords.length,
          itemBuilder: (context, index) {
            final record = organRecords[index];

            final organName = record['organ_name'] ?? "Unknown Organ";
            final requestDetail = record['request_detail'] ?? "No details";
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
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red.shade700,
                    size: 32,
                  ),
                ),
                title: Text(
                  "Organ: $organName",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Request Detail: $requestDetail",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Text("Status: "),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status),
                              borderRadius: BorderRadius.circular(16),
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
                      // const SizedBox(height: 6),
                      // Text(
                      //   "Blockchain ID: $blockchainId",
                      //   style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      // ),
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