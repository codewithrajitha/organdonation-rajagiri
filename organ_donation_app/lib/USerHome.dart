// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:organ_donation_app/send_complaints.dart';
// import 'package:organ_donation_app/send_feeedback.dart';
// import 'package:organ_donation_app/viewProfile.dart';
// import 'package:organ_donation_app/view_hospitals.dart';
// import 'package:organ_donation_app/view_my_blood_requests.dart';
// import 'package:organ_donation_app/view_my_donations.dart';
// import 'package:organ_donation_app/view_my_organ_donations.dart';
// import 'package:organ_donation_app/view_my_own_blood_donation%20details.dart';
//
// import 'change_password.dart';
//
// class UserHome extends StatefulWidget {
//   const UserHome({super.key});
//
//   @override
//   State<UserHome> createState() => _UserHomeState();
// }
//
// class _UserHomeState extends State<UserHome> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('User Home Page'),
//       ),
//       body: Column(
//         children: [
//           Text('Welcome..............'),
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>ProfileViewPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View Profile"),
//           ),
//
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>HospitalListPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View Hospital"),
//           ),SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>MyBloodRequestsPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View My Blood Requests"),
//           ),SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>ChangePasswordPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("Change Password"),
//           ),
//
//
//
//
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>ComplaintPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("Send Complaints"),
//           ),
//
//
//
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>SendFeedbackPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("Send Feedback"),
//           ),
//
//
//
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>MyDonationsPage()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View My Donations"),
//           ),
//
//
//
//
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>MyOwnBloodDonationDetails()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View My Blood Donations"),
//           ),   SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>MyOwnOrganDonationDetails()));
//
//             },
//
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               padding:
//               EdgeInsets.symmetric(horizontal: 40, vertical: 12),
//             ),
//             child: Text("View My Organ Donations"),
//           ),
//         ],
//       ),
//     );
//   }
// }












//
//
// import 'package:flutter/material.dart';
// import 'package:organ_donation_app/login.dart';
// import 'package:organ_donation_app/send_complaints.dart';
// import 'package:organ_donation_app/send_feeedback.dart';
// import 'package:organ_donation_app/viewProfile.dart';
// import 'package:organ_donation_app/view_hospitals.dart';
// import 'package:organ_donation_app/view_my_blood_requests.dart';
// import 'package:organ_donation_app/view_my_donations.dart';
// import 'package:organ_donation_app/view_my_organ_donations.dart';
// import 'package:organ_donation_app/view_my_own_blood_donation%20details.dart';
// import 'change_password.dart';
//
// class UserHome extends StatefulWidget {
//   const UserHome({super.key});
//
//   @override
//   State<UserHome> createState() => _UserHomeState();
// }
//
// class _UserHomeState extends State<UserHome> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
//
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeOut),
//     );
//
//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.15),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
//
//     _controller.forward();
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: ()async{
//         Navigator.push(context, MaterialPageRoute(builder: (builder)=>UserHome()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8F1F1),
//         body: Stack(
//           children: [
//             // Background gradient
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Colors.red.shade900.withOpacity(0.08),
//                     Colors.red.shade800.withOpacity(0.04),
//                     Colors.transparent,
//                   ],
//                 ),
//               ),
//             ),
//
//             SafeArea(
//               child: CustomScrollView(
//                 slivers: [
//                   // Header with welcome + clickable avatar
//                   SliverToBoxAdapter(
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               FadeTransition(
//                                 opacity: _fadeAnimation,
//                                 child: SlideTransition(
//                                   position: _slideAnimation,
//                                   child: const Text(
//                                     "JeevanDaan",
//                                     style: TextStyle(
//                                       fontSize: 32,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.redAccent,
//                                       letterSpacing: 0.5,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               FadeTransition(
//                                 opacity: _fadeAnimation,
//                                 child: const Text(
//                                   "Your Lifesaving Dashboard",
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     color: Colors.black54,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           // Clickable avatar → goes to ProfileViewPage
//                           GestureDetector(
//                             onTap: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(builder: (_) => const ProfileViewPage()),
//                               );
//                             },
//                             child: Hero(
//                               tag: "user-avatar",
//                               child: CircleAvatar(
//                                 radius: 32,
//                                 backgroundColor: Colors.red.shade100,
//                                 child: Icon(
//                                   Icons.person,
//                                   size: 36,
//                                   color: Colors.red.shade800,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//
//                   // Featured Action (big tile)
//                   SliverToBoxAdapter(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 24),
//                       child: FadeTransition(
//                         opacity: _fadeAnimation,
//                         child: _buildFeaturedCard(),
//                       ),
//                     ),
//                   ),
//
//                   // Grid of other actions
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(20, 32, 20, 80),
//                     sliver: SliverGrid.count(
//                       crossAxisCount: 2,
//                       mainAxisSpacing: 20,
//                       crossAxisSpacing: 20,
//                       childAspectRatio: 1.0,
//                       children: [
//                         // _buildGlassCard(
//                         //   icon: Icons.local_hospital,
//                         //   title: "Hospitals",
//                         //   page: const HospitalListPage(),
//                         // ),
//                         _buildGlassCard(
//                           icon: Icons.bloodtype,
//                           title: "Blood Requests",
//                           page: const MyBloodRequestsPage(),
//                         ),
//                         _buildGlassCard(
//                           icon: Icons.volunteer_activism,
//                           title: "My Donations",
//                           page: const MyDonationsPage(),
//                         ),
//                         _buildGlassCard(
//                           icon: Icons.favorite,
//                           title: "Organ Donations",
//                           page: const MyOwnOrganDonationDetails(),
//                         ),
//                         _buildGlassCard(
//                           icon: Icons.report,
//                           title: "Complaints",
//                           page: const ComplaintPage(),
//                         ),
//                         _buildGlassCard(
//                           icon: Icons.star_rate,
//                           title: "Feedback",
//                           page: const SendFeedbackPage(),
//                         ),
//                         _buildGlassCard(
//                           icon: Icons.lock,
//                           title: "Password",
//                           page: const ChangePasswordPage(),
//                         ),
//                         // _buildGlassCard(
//                         //   icon: Icons.person,
//                         //   title: "Profile",
//                         //   page: const ProfileViewPage(),
//                         // ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFeaturedCard() {
//     return GestureDetector(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(builder: (_) => const HospitalListPage()),
//       ),
//       child: Container(
//         height: 180,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(28),
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Colors.red.shade700,
//               Colors.red.shade900,
//             ],
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.red.withOpacity(0.35),
//               blurRadius: 20,
//               offset: const Offset(0, 10),
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             Positioned(
//               right: -20,
//               bottom: -30,
//               child: Opacity(
//                 opacity: 0.15,
//                 child: Icon(
//                   Icons.local_hospital,
//                   size: 180,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(28),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(
//                     Icons.search,
//                     color: Colors.white,
//                     size: 40,
//                   ),
//                   const SizedBox(height: 16),
//                   const Text(
//                     "Find Hospitals",
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "Search nearby blood banks & organ facilities",
//                     style: TextStyle(
//                       fontSize: 15,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildGlassCard({
//     required IconData icon,
//     required String title,
//     required Widget page,
//   }) {
//     return GestureDetector(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(builder: (_) => page),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.7),
//           borderRadius: BorderRadius.circular(24),
//           border: Border.all(color: Colors.white.withOpacity(0.5)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 15,
//               spreadRadius: 2,
//             ),
//           ],
//           backgroundBlendMode: BlendMode.overlay,
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(24),
//           child: BackdropFilter(
//             filter: const ColorFilter.mode(
//               Colors.white24,
//               BlendMode.srcOver,
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     icon,
//                     size: 38,
//                     color: Colors.red.shade700,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     title,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black87,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:organ_donation_app/login.dart'; // ← Import your Login page
import 'package:organ_donation_app/send_complaints.dart';
import 'package:organ_donation_app/send_feeedback.dart';
import 'package:organ_donation_app/viewProfile.dart';
import 'package:organ_donation_app/view_hospitals.dart';
import 'package:organ_donation_app/view_my_blood_requests.dart';
import 'package:organ_donation_app/view_my_donations.dart';
import 'package:organ_donation_app/view_my_organ_donations.dart';
import 'package:organ_donation_app/view_my_own_blood_donation%20details.dart';
import 'change_password.dart';

class UserHome extends StatefulWidget {
  const UserHome({super.key});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Clears all saved data (user id, url, etc.)

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) =>  LoginPage()), // ← Your login page
            (route) => false, // Removes all previous routes
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (builder)=>UserHome()));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F1F1),
        body: Stack(
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.red.shade900.withOpacity(0.08),
                    Colors.red.shade800.withOpacity(0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            SafeArea(
              child: CustomScrollView(
                slivers: [
                  // Header with welcome + clickable avatar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FadeTransition(
                                opacity: _fadeAnimation,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: const Text(
                                    "JeevanDaan",
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.redAccent,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FadeTransition(
                                opacity: _fadeAnimation,
                                child: const Text(
                                  "Your Lifesaving Dashboard",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Clickable avatar → goes to ProfileViewPage
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ProfileViewPage()),
                              );
                            },
                            child: Hero(
                              tag: "user-avatar",
                              child: CircleAvatar(
                                radius: 32,
                                backgroundColor: Colors.red.shade100,
                                child: Icon(
                                  Icons.person,
                                  size: 36,
                                  color: Colors.red.shade800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Featured Action (big tile)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildFeaturedCard(),
                      ),
                    ),
                  ),

                  // Grid of other actions
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 120), // extra bottom padding for FAB
                    sliver: SliverGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 1.0,
                      children: [
                        _buildGlassCard(
                          icon: Icons.local_hospital,
                          title: "Hospitals",
                          page: const HospitalListPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.bloodtype,
                          title: "Blood Requests",
                          page: const MyBloodRequestsPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.volunteer_activism,
                          title: "My Donations",
                          page: const MyDonationsPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.favorite,
                          title: "Organ Donations",
                          page: const MyOwnOrganDonationDetails(),
                        ),
                        _buildGlassCard(
                          icon: Icons.report,
                          title: "Complaints",
                          page: const ComplaintPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.star_rate,
                          title: "Feedback",
                          page: const SendFeedbackPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.lock,
                          title: "Password",
                          page: const ChangePasswordPage(),
                        ),
                        _buildGlassCard(
                          icon: Icons.person,
                          title: "Profile",
                          page: const ProfileViewPage(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Logout FAB (bottom-right)
        floatingActionButton: FloatingActionButton(
          onPressed: _logout,
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          tooltip: "Logout",
          child: const Icon(Icons.logout),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  // Future<void> _logout() async {
  //   final confirm = await showDialog<bool>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       title: const Text("Logout"),
  //       content: const Text("Are you sure you want to logout?"),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, false),
  //           child: const Text("Cancel"),
  //         ),
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, true),
  //           child: const Text("Logout", style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );
  //
  //   if (confirm == true && mounted) {
  //     final prefs = await SharedPreferences.getInstance();
  //     await prefs.clear(); // Removes user session data
  //
  //     Navigator.pushAndRemoveUntil(
  //       context,
  //       MaterialPageRoute(builder: (_) =>  LoginPage()), // Your login screen
  //           (route) => false, // Clear navigation stack
  //     );
  //   }
  // }

  Widget _buildFeaturedCard() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HospitalListPage()),
      ),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.red.shade700,
              Colors.red.shade900,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -30,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.local_hospital,
                  size: 180,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Find Hospitals",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Search nearby blood banks & organ facilities",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
          backgroundBlendMode: BlendMode.overlay,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: const ColorFilter.mode(
              Colors.white24,
              BlendMode.srcOver,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 38,
                    color: Colors.red.shade700,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}