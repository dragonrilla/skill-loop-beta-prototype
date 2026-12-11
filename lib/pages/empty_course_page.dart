import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/pages/create_course_page.dart';

class EmptyCoursePage extends StatelessWidget {
  final VoidCallback onCreateCourse;
  
  const EmptyCoursePage({
    super.key,
    required this.onCreateCourse,
    });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'lib/assets/images/skill-gif.gif',
              height: 140,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.lightbulb_outline,
                size: 110,
                color: Color(0xFFF7B500),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'No created courses yet!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF80426E),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Create a course and share\nyour knowledge with others!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Color(0xFF80426E),
                height: 1.35,
              ),
            ),

            const SizedBox(height: 28),

            // "Create new class" button matching mockup
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: onCreateCourse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF80426E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Create new class',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}