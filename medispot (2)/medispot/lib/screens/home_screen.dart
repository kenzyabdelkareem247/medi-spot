// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'medications_screen.dart';
// import 'pharmacies_screen.dart';
// import 'hotlines_screen.dart';
// import 'search_screen.dart'; // Import Search Screen
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// class HomeScreen extends StatefulWidget {
//   final List<String> medications;
//   final List<String> pharmacies;

//   HomeScreen({required this.medications, required this.pharmacies});

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           tr('app_name'),
//           style: TextStyle(
//               color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Color(0xFF9575CD),
//         elevation: 5,
//         centerTitle: true,
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFE1BEE7), Color(0xFF9575CD)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Column(
//           children: [
//             SizedBox(height: 30),

//             /// Search bar that navigates to the search screen
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20.0),
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => SearchScreen(),
//                     ),
//                   );
//                 },
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(30),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         blurRadius: 10,
//                       ),
//                     ],
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.all(15),
//                     child: Row(
//                       children: [
//                         Icon(Icons.search, color: Color(0xFF9575CD)),
//                         SizedBox(width: 10),
//                         Text(
//                           tr("search_medications"),
//                           style: TextStyle(fontSize: 16, color: Colors.black54),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             SizedBox(height: 30),

//             /// Navigation buttons (Medications, Pharmacies, & Hotlines)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20.0),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       _buildNavItem(
//                         FontAwesomeIcons.pills,
//                         tr("medications"),
//                         Color(0xFF9575CD),
//                         MedicationsScreen(),
//                       ),
//                       _buildNavItem(
//                         FontAwesomeIcons.clinicMedical,
//                         tr("pharmacies"),
//                         Color(0xFF7E57C2),
//                         PharmaciesScreen(),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       _buildNavItem(
//                         FontAwesomeIcons.phoneAlt,
//                         tr("hotlines"),
//                         Color(0xFF9575CD),
//                         HotlinesScreen(),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Helper widget to create navigation items
//   Widget _buildNavItem(
//       IconData icon, String label, Color color, Widget screen) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => screen),
//         );
//       },
//       child: Column(
//         children: [
//           CircleAvatar(
//             radius: 40,
//             backgroundColor: color,
//             child: Icon(
//               icon,
//               size: 30,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: 10),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 18,
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'medications_screen.dart';
import 'pharmacies_screen.dart';
import 'hotlines_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  final bool isAdmin;
  final List<String> pharmacies;
  final List<String> medications;

  const HomeScreen({
    Key? key,
    required this.isAdmin,
    required this.pharmacies,
    required this.medications,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: size.height * 0.25,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                tr('app_name'),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  shadows: [
                    const Shadow(
                      blurRadius: 6.0,
                      color: Colors.black45,
                      offset: Offset(1.0, 1.0),
                    ),
                  ],
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF6A1B9A),
                      Color(0xFF9C27B0),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      bottom: -30,
                      child: Opacity(
                        opacity: 0.1,
                        child: Icon(
                          FontAwesomeIcons.medkit,
                          size: 150,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('welcome'),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tr('home_description'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: const Color(0xFF6A1B9A),
            actions: [
              if (isAdmin)
                IconButton(
                  icon: const Icon(Icons.admin_panel_settings,
                      color: Colors.white, size: 24),
                  onPressed: () {
                    // TODO: Add admin functionality here
                  },
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // Search bar
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SearchScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search,
                              color: Colors.grey, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            tr('search_medication_or_pharmacy'),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Main Cards
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    children: [
                      _buildHomeCard(
                        context,
                        icon: FontAwesomeIcons.pills,
                        title: tr('medications'),
                        color: Colors.purple,
                        iconSize: 36,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MedicationsScreen(
                                medications: medications,
                                isAdmin: isAdmin,
                              ),
                            ),
                          );
                        },
                      ),
                      _buildHomeCard(
                        context,
                        icon: FontAwesomeIcons.store,
                        title: tr('pharmacies'),
                        color: Colors.deepPurple,
                        iconSize: 36,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PharmaciesScreen(),
                            ),
                          );
                        },
                      ),
                      _buildHomeCard(
                        context,
                        icon: FontAwesomeIcons.phoneVolume,
                        title: tr('hotlines'),
                        color: Colors.indigo,
                        iconSize: 36,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HotlinesScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: iconSize, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
