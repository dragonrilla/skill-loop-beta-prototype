import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/util/bottom_nav_bar.dart';

class EditCoursePage extends StatefulWidget {
  final int courseIndex; 

  const EditCoursePage({
    super.key,
    required this.courseIndex,
  });

  @override
  State<EditCoursePage> createState() => _EditCoursePageState();
}

class _EditCoursePageState extends State<EditCoursePage> {
  final SkillLoopDatabase db = SkillLoopDatabase();

  void _deleteCourse() {
    db.loadData();

    if (widget.courseIndex >= 0 && widget.courseIndex < db.courseList.length) {
      db.courseList.removeAt(widget.courseIndex);
      db.updateDatabase();
    }

    // Return true so CoursePage knows to refresh the list
    Navigator.of(context).pop("deleted");
  }

  // Reusable Container
  Widget _buildOptionTile({
    required String title,
    IconData? leadingIcon,
    bool showTrailingArrow = true,
    VoidCallback? onTap,
  }) 
    {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EFF6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black26, width: 0.8),
      ),

      child: ListTile(
        onTap: onTap ?? () {},
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: leadingIcon != null
            ? Icon(leadingIcon, color: Colors.black87, size: 22)
            : null,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),

        trailing: showTrailingArrow
            ? const Icon(Icons.chevron_right, color: Colors.black54, size: 22)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xffffecc0),
        foregroundColor: const Color(0xFF292d32),

        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context, false);
            }
          },
        ),

        title: const Text(
          'Edit course',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      backgroundColor: const Color(0xffedbeca),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            children: [
              _buildOptionTile(
                title: 'Course Details',
                showTrailingArrow: true,
              ),
              _buildOptionTile(
                title: 'Course Material #1',
                showTrailingArrow: true,
              ),
              _buildOptionTile(
                title: 'Add New Material',
                leadingIcon: Icons.add_circle_outline,
                showTrailingArrow: false,
              ),

              const Spacer(),

              // Delete Course button 
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _deleteCourse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF80426E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  child: const Text(
                    'Delete Course',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: MyBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          Navigator.of(context).pop(index);
        },
      ),
    );
  }
}
