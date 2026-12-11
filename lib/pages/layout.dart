import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/pages/course_page.dart';
import 'package:skill_loop/util/bottom_nav_bar.dart';
import 'package:skill_loop/util/total_cred.dart';


// this is the layout page of elements that will not change when switching between screens
// Ex: App Bar, Bottom Nav Bar

class SkillLoopLayout extends StatefulWidget {
  const SkillLoopLayout({super.key});

  @override
  State<SkillLoopLayout> createState() => _SkillLoopLayoutState();
}


class _SkillLoopLayoutState extends State<SkillLoopLayout> {
  
  // track current displayed page
  int _selectedIndex = 0;

  static const List<String> _pageTitles =[
    'Home',
    'Explore',
    'My Courses',
    'Profile',
  ];

  late final List<Widget> _pages = [
    Center (child:Text('Home Page')),
    Center (child:Text('Explore Page')),
    CoursePage(onSwitchTab: _navigationBottomBar),
    Center (child:Text('Profile Page')),
  ];

  // update selectedIndex
  void _navigationBottomBar (int index) {
    setState((){
      _selectedIndex = index;
    });
  }

  // reference Hive db box
  final _mybox = Hive.box('mybox');
  SkillLoopDatabase db = SkillLoopDatabase();

  @override
  void initState() {
    super.initState();

    // on first app launch, display demo data
    if (_mybox.get("COURSELIST") == null){
      db.createInitialData();
    } 
    else {
      db.loadData();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffffecc0),
        foregroundColor: Color(0xFF292d32),

        toolbarHeight: 72,

        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent, // stops flutter from overlapping over the appbar with shadow
        shape: const Border(
          bottom: BorderSide(
            color: Colors.black12,
            width: 1,
          ),
        ),

        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _pageTitles[_selectedIndex],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

            const SizedBox(height: 2),

            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.help_outline,
                  size: 16,
                  color: Colors.black87,
                ),

                SizedBox(width: 4),

                Text('Help',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),

        
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: CreditBadge(
                credits: 150,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        
                        appBar: AppBar(
                          backgroundColor: const Color(0xffffecc0),
                          foregroundColor: const Color(0xFF292d32),
                          title: const Text(
                            'Credits',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        
                        body: const Center(
                          child: Text('This page is unavailable'),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: MyBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _navigationBottomBar,
      ),

      backgroundColor: const Color(0xFFEDBECA),
    );
  }
}