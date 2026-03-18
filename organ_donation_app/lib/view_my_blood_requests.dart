import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyBloodRequestsPage extends StatefulWidget {
  const MyBloodRequestsPage({super.key});

  @override
  State<MyBloodRequestsPage> createState() => _MyBloodRequestsPageState();
}

class _MyBloodRequestsPageState extends State<MyBloodRequestsPage> {
  List<dynamic> requests = [];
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
            content: Text("Please login again to view your requests"),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/user_view_my_blood_requests/"),
        body: {"user_id": userId ?? ""},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "ok" && mounted) {
          setState(() {
            requests = data['requests'] ?? [];
          });
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Failed to load requests")),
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
    switch (status?.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "approved":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Blood Requests"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRequests,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : requests.isEmpty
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
                "No blood requests found",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                "Pull down or tap refresh to check again",
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            final bg = req['blood_group'] ?? "—";
            final qty = req['quantity'] ?? "—";
            final date = req['date'] ?? "—";
            final note = req['request_note'] ?? "No note";
            final name = req['name'] ?? "—";
            final email = req['email'] ?? "—";
            final phone = req['phone'] ?? "—";
            final status = req['status'] ?? "unknown";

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
                  "$bg (${qty} units)",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Date: $date", style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 4),
                      Text("Note: $note", style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 4),
                      Text("Name: $name", style: TextStyle(color: Colors.grey.shade700)),
                      Text("Email: $email", style: TextStyle(color: Colors.grey.shade700)),
                      Text("Phone: $phone", style: TextStyle(color: Colors.grey.shade700)),
                    ],
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(20),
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
              ),
            );
          },
        ),
      ),
    );
  }
}