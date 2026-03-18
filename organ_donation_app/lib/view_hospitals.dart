import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'viewBloodBanks.dart';     // BloodBankListPage
import 'viewCharity.dart';        // CharityListPage
import 'view_organ_details.dart'; // OrganListPage

class HospitalListPage extends StatefulWidget {
  const HospitalListPage({super.key});

  @override
  State<HospitalListPage> createState() => _HospitalListPageState();
}

class _HospitalListPageState extends State<HospitalListPage> {
  List<dynamic> hospitals = [];
  bool isLoading = true;
  String? baseUrl;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url") ?? "";

    if (baseUrl!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please configure server address first")),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/myapp/user_view_all_hospitals/"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "ok") {
          setState(() {
            hospitals = data['hospitals'] ?? [];
          });
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server responded with ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Network error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hospitals & Transplant Centers"),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _loadHospitals,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : hospitals.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_hospital_outlined,
                  size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text("No hospitals available",
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text("Check connection or try again later",
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: hospitals.length,
          itemBuilder: (context, index) {
            final h = hospitals[index];
            final photoPath = h['photo']?.toString() ?? '';
            final photoUrl = photoPath.isNotEmpty ? "$baseUrl$photoPath" : null;

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: photoUrl != null
                          ? Image.network(
                        photoUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholderIcon(),
                        loadingBuilder: (_, child, progress) =>
                        progress == null ? child : _placeholderIcon(),
                      )
                          : _placeholderIcon(),
                    ),
                    const SizedBox(width: 16),

                    // Details + Buttons
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h['name'] ?? "Unnamed Hospital",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _infoLine(Icons.phone, h['phone'] ?? "—"),
                          _infoLine(Icons.location_city, h['place'] ?? "—"),
                          _infoLine(Icons.map, h['district'] ?? "—"),
                          _infoLine(Icons.home, h['area'] ?? "—"),
                          const SizedBox(height: 12),

                          // Buttons – wrapped so they don't overflow
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _actionButton(
                                label: "Charities",
                                color: Colors.red,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CharityListPage(
                                      hospitalId: h['id'].toString(),
                                      hospitalName: h['name'] ?? "",
                                    ),
                                  ),
                                ),
                              ),
                              _actionButton(
                                label: "Blood Banks",
                                color: Colors.green,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BloodBankListPage(
                                      hospitalId: h['id'].toString(),
                                      hospitalName: h['name'] ?? "",
                                    ),
                                  ),
                                ),
                              ),
                              _actionButton(
                                label: "Organs",
                                color: theme.colorScheme.primary,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrganListPage(
                                      hospitalId: h['id'].toString(),
                                      hospitalName: h['name'] ?? "",
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.red.shade50,
      child: const Icon(Icons.local_hospital, size: 40, color: Colors.red),
    );
  }

  Widget _infoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade700),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: const Size(0, 36), // prevents huge height
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}