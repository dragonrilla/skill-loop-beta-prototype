
import 'package:material_ui/material_ui.dart';

class MyBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const MyBottomNavBar({
    super.key, 
    required this.currentIndex,
    this.onTap,
  });

Widget _activeBackgroundColor(IconData iconData) {
    return Container(
      margin: const EdgeInsets.all(0),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      decoration: BoxDecoration(
        color: Color(0xffffe2e2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconData,
        color: Colors.black,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Material(
      child: BottomNavigationBar(
        backgroundColor: Color(0xffb95e82),
        
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
	      onTap: onTap,
        unselectedItemColor: Color(0xffffced8),
        selectedItemColor: Color(0xfff6f6f6),
        
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home), 
            label: 'Home',
            activeIcon: _activeBackgroundColor(Icons.home),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.explore), 
            label: 'Explore',
            activeIcon: _activeBackgroundColor(Icons.explore),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'My Courses',
            activeIcon: _activeBackgroundColor(Icons.menu_book),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person), 
            label: 'Profile',
            activeIcon: _activeBackgroundColor(Icons.person),
          ),
        ],
      ),
    );
  }
}
