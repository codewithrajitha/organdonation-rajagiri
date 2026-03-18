// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:razorpay_flutter/razorpay_flutter.dart';
//
// class CharityListPage extends StatefulWidget {
//   final String hospitalId;
//   final String hospitalName;
//
//   const CharityListPage({
//     super.key,
//     required this.hospitalId,
//     required this.hospitalName,
//   });
//
//   @override
//   _CharityListPageState createState() => _CharityListPageState();
// }
//
// class _CharityListPageState extends State<CharityListPage> {
//   List charities = [];
//   bool loading = true;
//   String? ip;
//
//   late Razorpay _razorpay;
//
//   String selectedAmount = "";
//   String selectedCharityId = "";
//
//   // ---------------- GET BASE URL ----------------
//   Future<String> getBaseUrl() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     ip = prefs.getString("url");
//     return ip ?? "";
//   }
//
//   // ---------------- LOAD CHARITIES ----------------
//   Future<void> loadCharities() async {
//     String baseUrl = await getBaseUrl();
//
//     var response = await http.post(
//       Uri.parse("$baseUrl/myapp/user_view_charities/"),
//       body: {"hospital_id": widget.hospitalId},
//     );
//
//     var data = json.decode(response.body);
//
//     if (data['status'] == "ok") {
//       setState(() {
//         charities = data['charities'];
//         loading = false;
//       });
//     }
//   }
//
//   // ---------------- INIT ----------------
//   @override
//   void initState() {
//     super.initState();
//     loadCharities();
//
//     _razorpay = Razorpay();
//     _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
//     _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
//     _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleWallet);
//   }
//
//   // ---------------- DISPOSE ----------------
//   @override
//   void dispose() {
//     _razorpay.clear();
//     super.dispose();
//   }
//
//   // ---------------- START PAYMENT ----------------
//   void startPayment(String amount, String charityId) {
//     selectedAmount = amount;
//     selectedCharityId = charityId;
//
//     var options = {
//       'key': 'rzp_test_HKCAwYtLt0rwQe', // replace with your key
//       'amount': int.parse(amount) * 100,
//       'name': 'Charity Donation',
//       'description': 'Donate',
//       'prefill': {
//         'contact': '9999999999',
//         'email': 'test@mail.com'
//       }
//     };
//
//     _razorpay.open(options);
//   }
//
//   // ---------------- SUCCESS ----------------
//   void _handleSuccess(PaymentSuccessResponse response) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String baseUrl = prefs.getString("url")!;
//     String userId = prefs.getString("lid")!;
//
//     await http.post(
//       Uri.parse("$baseUrl/myapp/save_donation/"),
//       body: {
//         "user_id": userId,
//         "charity_id": selectedCharityId,
//         "amount": selectedAmount,
//       },
//     );
//
//     showMsg("Donation Successful");
//   }
//
//   // ---------------- ERROR ----------------
//   void _handleError(PaymentFailureResponse response) {
//     showMsg("Payment Failed");
//   }
//
//   // ---------------- WALLET ----------------
//   void _handleWallet(ExternalWalletResponse response) {}
//
//   // ---------------- MESSAGE ----------------
//   void showMsg(String msg) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(msg)));
//   }
//
//   // ---------------- AMOUNT INPUT DIALOG ----------------
//   void showAmountDialog(String maxAmount, String charityId) {
//     TextEditingController amountController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text("Enter Donation Amount"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text("Maximum allowed: ₹$maxAmount"),
//               SizedBox(height: 10),
//               TextField(
//                 controller: amountController,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   border: OutlineInputBorder(),
//                   hintText: "Enter amount",
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               child: Text("Cancel"),
//               onPressed: () => Navigator.pop(context),
//             ),
//             ElevatedButton(
//               child: Text("Pay"),
//               onPressed: () {
//                 String entered = amountController.text.trim();
//
//                 if (entered.isEmpty) {
//                   showMsg("Enter amount");
//                   return;
//                 }
//
//                 int enteredAmount = int.parse(entered);
//                 int max = int.parse(maxAmount);
//
//                 if (enteredAmount <= 0) {
//                   showMsg("Invalid amount");
//                   return;
//                 }
//
//                 if (enteredAmount > max) {
//                   showMsg("Amount exceeds allowed limit");
//                   return;
//                 }
//
//                 Navigator.pop(context);
//                 startPayment(entered, charityId);
//               },
//             )
//           ],
//         );
//       },
//     );
//   }
//
//   // ---------------- UI ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Charities - ${widget.hospitalName}"),
//         backgroundColor: Colors.red,
//       ),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : charities.isEmpty
//           ? Center(child: Text("No charities found"))
//           : ListView.builder(
//         itemCount: charities.length,
//         itemBuilder: (context, index) {
//           var charity = charities[index];
//
//           return Card(
//             margin: EdgeInsets.all(10),
//             child: ListTile(
//               leading: charity['photo'] != null &&
//                   charity['photo'] != ""
//                   ? Image.network(
//                 '$ip${charity['photo']}',
//                 width: 50,
//                 height: 50,
//                 fit: BoxFit.cover,
//               )
//                   : Icon(Icons.volunteer_activism,
//                   size: 50, color: Colors.red),
//               title: Text(charity['name'] ?? ""),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("Email: ${charity['email']}"),
//                   Text("Phone: ${charity['phone']}"),
//                   Text("Date: ${charity['date']}"),
//                   Text("Target Amount: ₹${charity['amount']}"),
//                 ],
//               ),
//               trailing: ElevatedButton(
//                 onPressed: () {
//                   showAmountDialog(
//                     charity['amount'].toString(),
//                     charity['id'].toString(),
//                   );
//                 },
//                 child: Text("Donate"),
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
import 'package:razorpay_flutter/razorpay_flutter.dart';

class CharityListPage extends StatefulWidget {
  final String hospitalId;
  final String hospitalName;

  const CharityListPage({
    super.key,
    required this.hospitalId,
    required this.hospitalName,
  });

  @override
  State<CharityListPage> createState() => _CharityListPageState();
}

class _CharityListPageState extends State<CharityListPage> {
  List<dynamic> charities = [];
  bool isLoading = true;
  String? baseUrl;

  late Razorpay _razorpay;

  String? selectedAmount;
  String? selectedCharityId;

  @override
  void initState() {
    super.initState();
    _loadCharities();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _loadCharities() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url") ?? "";

    if (baseUrl!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Server address not configured")),
        );
      }
      setState(() => isLoading = false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/user_view_charities/"),
        body: {"hospital_id": widget.hospitalId},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "ok" && mounted) {
          setState(() {
            charities = data['charities'] ?? [];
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
          SnackBar(content: Text("Connection error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _openDonationDialog(String maxAmount, String charityId, String charityName) {
    final amountCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.favorite, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Support $charityName",
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Target: ₹$maxAmount",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Your Donation Amount (₹)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixText: "₹ ",
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Enter amount";
                    final amt = int.tryParse(value);
                    if (amt == null || amt <= 0) return "Invalid amount";
                    if (amt > int.parse(maxAmount)) return "Exceeds target amount";
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  "Every rupee brings hope and healing.",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext);
                  final amount = amountCtrl.text.trim();
                  setState(() {
                    selectedAmount = amount;
                    selectedCharityId = charityId;
                  });
                  _openRazorpay(amount, charityName);
                }
              },
              icon: const Icon(Icons.payment, size: 18),
              label: const Text("Donate Now"),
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

  void _openRazorpay(String amount, String charityName) {
    var options = {
      'key': 'rzp_test_HKCAwYtLt0rwQe', // ← Replace with your LIVE key in production!
      'amount': (int.parse(amount) * 100).toString(),
      'name': 'JeevanDaan - Donate Life',
      'description': 'Donation to $charityName',
      'prefill': {
        'contact': '9999999999',
        'email': 'donor@example.com'
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
      showMsg("Something went wrong. Please try again.");
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;

    showMsg("Thank you! Donation successful.", Colors.green);

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("lid") ?? "";

    if (userId.isEmpty || selectedCharityId == null || selectedAmount == null) return;

    try {
      final saveRes = await http.post(
        Uri.parse("$baseUrl/myapp/save_donation/"),
        body: {
          "user_id": userId,
          "charity_id": selectedCharityId!,
          "amount": selectedAmount!,
          "payment_id": response.paymentId ?? "",
        },
      );

      if (saveRes.statusCode != 200) {
        showMsg("Payment recorded, but save failed. Contact support.");
      }
    } catch (e) {
      showMsg("Payment successful, but network issue while saving.");
    }

    setState(() {
      selectedAmount = null;
      selectedCharityId = null;
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    showMsg("Payment failed: ${response.message ?? "Unknown error"}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    showMsg("External wallet selected: ${response.walletName}");
  }

  void showMsg(String message, [Color? bgColor]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor ?? Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Charities at ${widget.hospitalName}"),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _loadCharities,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : charities.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.volunteer_activism_outlined,
                  size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text("No charities found", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              const Text("Check back later", style: TextStyle(color: Colors.grey)),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: charities.length,
          itemBuilder: (context, index) {
            final c = charities[index];
            final photoPath = c['photo']?.toString() ?? '';
            final photoUrl = photoPath.isNotEmpty ? "$baseUrl$photoPath" : null;

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: photoUrl != null
                      ? Image.network(
                    photoUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(),
                    loadingBuilder: (_, child, progress) =>
                    progress == null ? child : _placeholder(),
                  )
                      : _placeholder(),
                ),
                title: Text(
                  c['name'] ?? "Unnamed Charity",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text("Email: ${c['email'] ?? '—'}"),
                    Text("Phone: ${c['phone'] ?? '—'}"),
                    Text("Date: ${c['date'] ?? '—'}"),
                    Text(
                      "Target: ₹${c['amount'] ?? '0'}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                trailing: SizedBox(
                  width: 100,  // ← This fixes the crash
                  child: ElevatedButton(
                    onPressed: () => _openDonationDialog(
                      c['amount']?.toString() ?? "0",
                      c['id'].toString(),
                      c['name'] ?? "this cause",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      minimumSize: const Size(double.infinity, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Donate", style: TextStyle(fontSize: 14)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.red.shade50,
      child: const Icon(Icons.volunteer_activism, color: Colors.red, size: 30),
    );
  }
}