import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/screens/admin/enrollment.dart';
import 'package:khursus_online/screens/admin/manage_courses.dart';
import 'package:khursus_online/screens/profile.dart'; // Pastikan ini mengarah ke file profile yang benar

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  // Warna Utama
  final Color primaryColor = const Color(0xFF484B9F);
  final Color scaffoldColor = const Color(0xFFF5F6F9);

  // Daftar Halaman Admin (Sekarang ada 4)
  final List<Widget> _pages = [
    // Index 0: CRUD Course
    const ManageCoursesScreen(),

    // Index 1: Enrolled Course
    const AdminEnrollmentScreen(),

    // Index 2: Reviews (BARU)
    const Center(child: Text("Halaman User Reviews")),

    // Index 3: Profile Admin
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldColor,

      // AppBar Dinamis (Hilang saat di halaman Profile / Index 3)
      appBar: _selectedIndex == 3
          ? null
          : AppBar(
              title: Text(
                _getTitle(_selectedIndex),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: primaryColor,
              elevation: 0,
              centerTitle: true,
              automaticallyImplyLeading: false,
            ),

      body: _pages[_selectedIndex],

      // === CUSTOM NAVBAR MELENGKUNG (ADMIN VERSION) ===
      bottomNavigationBar: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 5,
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Menu 1: Courses
            _buildNavItem(0, Icons.library_books_rounded, "Courses"),

            // Menu 2: Students
            _buildNavItem(1, Icons.people_alt_rounded, "Students"),

            // Menu 3: Reviews (BARU)
            _buildNavItem(2, Icons.reviews_rounded, "Reviews"),

            // Menu 4: Profile
            _buildNavItem(3, Icons.person_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

  // Widget Item Navigasi (Kapsul)
  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,

        width: isSelected ? 105 : 55,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12, // Font diperkecil sedikit agar muat
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getTitle(int index) {
    switch (index) {
      case 0:
        return 'Manage Courses';
      case 1:
        return 'All Enrolled Students';
      case 2:
        return 'Course Reviews'; // Judul Baru
      case 3:
        return 'Admin Profile';
      default:
        return 'Admin Dashboard';
    }
  }
}
