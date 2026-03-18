// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class OrganListPage extends StatefulWidget {
//   final String hospitalId;
//   final String hospitalName;
//
//   const OrganListPage({super.key, required this.hospitalId, required this.hospitalName});
//
//   @override
//   State<OrganListPage> createState() => _OrganListPageState();
// }
//
// class _OrganListPageState extends State<OrganListPage> {
//
//   List organs = [];
//   String url = "";
//   bool loading = true;
//
//   Future loadData() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     url = prefs.getString("url") ?? "";
//
//     var res = await http.get(Uri.parse("$url/myapp/user_view_organs/${widget.hospitalId}"));
//     var jsonData = json.decode(res.body);
//
//     if(jsonData["status"]=="ok"){
//       setState(() {
//         organs = jsonData["organs"];
//         loading=false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loadData();
//   }
//
//   void sendRequest(String organId) async{
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String userId = prefs.getString("lid") ?? "";
//
//     await http.get(Uri.parse(
//         "$url/myapp/send_organ_request/?organ_id=$organId&user_id=$userId&request=Need urgently"));
//
//     ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Request Sent"))
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(widget.hospitalName)),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : ListView.builder(
//         itemCount: organs.length,
//         itemBuilder: (_,i){
//           var o = organs[i];
//           return Card(
//             margin: EdgeInsets.all(10),
//             child: ListTile(
//               title: Text(o["organ_name"]),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(o["details"]),
//                   Text("Date: ${o["date"]}")
//                 ],
//               ),
//               trailing: ElevatedButton(
//                 onPressed: ()=>sendRequest(o["id"].toString()),
//                 child: Text("Request"),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class OrganListPage extends StatefulWidget {
  final String hospitalId;
  final String hospitalName;

  const OrganListPage({
    super.key,
    required this.hospitalId,
    required this.hospitalName,
  });

  @override
  State<OrganListPage> createState() => _OrganListPageState();
}

class _OrganListPageState extends State<OrganListPage> {
  List<dynamic> organs = [];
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

    _loadOrgans();
  }

  Future<void> _loadOrgans() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/myapp/user_view_organs/${widget.hospitalId}"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "ok" && mounted) {
          setState(() {
            organs = data["organs"] ?? [];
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

  Future<void> _sendRequest(String organId, String organName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Request"),
        content: Text(
          "Are you sure you want to request **$organName**?\n\n"
              "This action will notify the hospital.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Request", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final uri = Uri.parse(
        "$baseUrl/myapp/send_organ_request/?organ_id=$organId&user_id=$userId&request=Need urgently",
      );

      final response = await http.get(uri);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "ok") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Request sent successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data["message"] ?? "Request failed"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send request: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.hospitalName} - Organs"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrgans,
        color: Colors.red.shade700,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : organs.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sentiment_dissatisfied_outlined,
                  size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text("No organs listed at this time"),
              const SizedBox(height: 8),
              Text("Pull down to refresh", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: organs.length,
          itemBuilder: (context, index) {
            final organ = organs[index];
            final name = organ["organ_name"] ?? "Unknown Organ";
            final details = organ["details"] ?? "No details available";
            final date = organ["date"] ?? "—";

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
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red.shade700,
                    size: 32,
                  ),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(details, style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 4),
                      Text("Added: $date", style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                trailing: SizedBox(
                  width: 110, // ← Prevents "trailing consumes entire width" crash
                  child: ElevatedButton(
                    onPressed: () => _sendRequest(
                      organ["id"].toString(),
                      name,
                    ),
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