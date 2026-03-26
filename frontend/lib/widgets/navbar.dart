import 'package:flutter/material.dart';
import 'package:project/screens/chat.dart';
import 'package:project/screens/home.dart';
import 'package:project/screens/profile.dart';
import 'package:project/screens/publication.dart';
import 'package:project/screens/wishlist.dart';
import 'package:tabler_icons/tabler_icons.dart';
import '../src/generated/l10n/app_localizations.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final BuildContext context;
  final int? userId; // Now accepts userId from parent
  
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.context,
    this.userId, // Made optional with default handling
  });

  void _onItemTapped(int index) {
    // If tapping the same tab, do nothing
    if (index == currentIndex) return;

    switch (index) {
      case 0: // Home
        if (currentIndex != 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(),
            ),
          );
        }
        break;
        
      case 1: // Wishlist
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WishlistPage(),
          ),
        );
        break;
        
      case 2: // Add/Publication
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PublishItemPage(),
          ),
        );
        break;
        
      case 3: // Messages/Chat
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MessagesPage(),
          ),
        );
        break;
        
      case 4: // Profile
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfilePage(),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFFFC107),
          unselectedItemColor: Colors.grey,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(TablerIcons.home),
              label: loc.navHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(TablerIcons.heart_plus),
              label: loc.navWishlist,
            ),
            BottomNavigationBarItem(
              icon: const Icon(
                TablerIcons.circle_plus,
                size: 40,
                color: Color(0xFFFFC107),
              ),
              label: loc.navAdd,
            ),
            BottomNavigationBarItem(
              icon: const Icon(TablerIcons.message_chatbot),
              label: loc.navMessages,
            ),
            BottomNavigationBarItem(
              icon: const Icon(TablerIcons.user),
              label: loc.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}

