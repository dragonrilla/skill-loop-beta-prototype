import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/pages/create_course_page.dart';
import 'package:skill_loop/pages/empty_course_page.dart';
import 'package:skill_loop/util/course_tile.dart';
import 'package:skill_loop/pages/edit_course.dart';

class CoursePage extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const CoursePage({
    super.key,
    this.onSwitchTab
  });

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  
  final SkillLoopDatabase db = SkillLoopDatabase();	

  @override
  void initState() {
    db.loadData();
    super.initState();
  }	

  Future<void> _viewMyCourse() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CreateCoursePage()),
    );

    if (created == true && mounted) { // mounted = boolean to check if required UI is still open
      setState(() {
        db.loadData();
      });
    }
  }

  Future<void> _editCourse(int originalIndex) async {
    
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => EditCoursePage(courseIndex: originalIndex),
      ),
    );

    if (!mounted) return;

    if (result == 'deleted' || result == 'updated') {
      db.loadData();
      setState(() {});
    } else if (result is int && result != 2) {
      widget.onSwitchTab?.call(result);
    }
  }
  
  @override
  Widget build(BuildContext context) {

    final courses = db.courseList.reversed.toList();    // Arrange courses by most recently created

    return Scaffold(
      backgroundColor: courses.isEmpty
          ? const Color(0xFFFBF9FA)
          : const Color(0xFFEDBECA),

      // Empty State Page + Non-Empty State Page
      body: courses.isEmpty
        ? EmptyCoursePage(onCreateCourse: _viewMyCourse)
        : ListView.builder(
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final courseitem = courses[index];
              final courseIndex = db.courseList.length - 1 - index;

              return CourseTile(
                courseName: courseitem[0].toString(),
                courseDesc: courseitem[1].toString(),
                materialPath: courseitem[2].toString(),
                difficulty: courseitem[3].toString(),
                tags: courseitem[4].toString(),
                onEdit: () => _editCourse(courseIndex),
                
              );
            },
          ),


      // Add Button
      floatingActionButton: courses.isEmpty
          ? null
          : SizedBox(
              width: 58,
              height: 58,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFF80426e),
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                onPressed: _viewMyCourse,
                child: const Icon(Icons.add, size: 30),
              ),
            ),
    );
  }
}