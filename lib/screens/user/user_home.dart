import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/screens/profile.dart';
import 'package:khursus_online/screens/user/course_list_screen.dart';
import 'package:khursus_online/screens/user/my_learning_screen.dart';
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _selectedIndex = 0;
  
  final Color primaryColor = const Color(0xFF484B9F); 
  final Color scaffoldColor = const Color(0xFFF5F6F9);
  static final List<Widget> _pages = <Widget>[
   
    const CourseListScreen(), 
    const MyLearningScreen(),
    const Scaffold(
      body: Center(
        child: Text("Pilih kursus di Home untuk melihat Review"),
      ),
    ),

    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  String _getTitle(int index) {
    switch (index) {
      case 0: return 'Discover';
      case 1: return 'My Learning';
      case 2: return 'Reviews Info';
      case 3: return 'Profile';
      default: return 'Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldColor,
    
      appBar: _selectedIndex == 3 
          ? null 
          : AppBar(
              title: Text(
                _getTitle(_selectedIndex), 
                style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold)
              ),
              backgroundColor: scaffoldColor,
              elevation: 0,
              centerTitle: true, 
              automaticallyImplyLeading: false,
            ),
            
      body: _pages[_selectedIndex],
      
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
            _buildNavItem(0, Icons.home_rounded, "Home"),
            _buildNavItem(1, Icons.book_rounded, "Learning"),
            _buildNavItem(2, Icons.reviews_rounded, "Reviews"),
            _buildNavItem(3, Icons.person_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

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
                  ) 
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
                    fontSize: 12, 
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}