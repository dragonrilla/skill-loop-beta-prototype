import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/util/audio_technique.dart';
import 'package:skill_loop/util/filter_tags.dart';
import 'package:skill_loop/util/stepper.dart';

class EditCourseDetailsPage extends StatefulWidget {
  final int courseIndex;

  const EditCourseDetailsPage({
    super.key,
    required this.courseIndex,
  });	

  @override
  State<EditCourseDetailsPage> createState() => _EditCourseDetailsPageState();
}

class _EditCourseDetailsPageState extends State<EditCourseDetailsPage> {
  int currentStep = 0;
  SkillLoopDatabase db = SkillLoopDatabase();
  final AudioTechnique _audioTechnique = AudioTechnique();
  
  final Map<String, int> fileSize = {};

  final TextEditingController titleInput =TextEditingController();
  final TextEditingController descInput =TextEditingController();
  final TextEditingController diffInput =TextEditingController(text: 'None');
  final TextEditingController tagsInput =TextEditingController();
  String _existingMaterialPath = 'lib/assets/images/placeholder.jpg';

  final List<String> _availableTags = const [
    'Physics',
    'Technology',
    'Gaming',
    'Feng Shui',
    'Cooking',
    'Cultural',
    'Geography',
    'Arts',
    'Graphic Design',
    'Business',
    'Architecture',
    'Literature',
    'Other / Misc'
  ];
  final Set<String> _selectedTags = {};
  final List<String> _difficultyOptions = const ['None', '1', '2', '3'];

  @override
  void initState() {
    super.initState();
    _loadExistingCourse();
  }

  void _loadExistingCourse() {
    db.loadData();
    if (widget.courseIndex >= 0 && widget.courseIndex < db.courseList.length) {
      final course = db.courseList[widget.courseIndex];
      titleInput.text = course.isNotEmpty ? course[0].toString() : '';
      descInput.text = course.length > 1 ? course[1].toString() : '';
      _existingMaterialPath = course.length > 2
          ? course[2].toString()
          : 'lib/assets/images/placeholder.jpg';

      // Load saved difficulty cleanly
      final savedDiff = course.length > 3 ? course[3].toString().trim() : 'None';
      diffInput.text =
          _difficultyOptions.contains(savedDiff) ? savedDiff : 'None';

      // Load saved tags cleanly into _selectedTags
      _selectedTags.clear();
      final rawTags = course.length > 4 ? course[4].toString() : 'None';
      if (rawTags.isNotEmpty && rawTags != 'None') {
        final parsed = rawTags
            .split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty);
        _selectedTags.addAll(parsed);
      }
    }
  }

  @override
  void dispose(){
    _audioTechnique.dispose();
    titleInput.dispose();
    descInput.dispose();
    diffInput.dispose();
    tagsInput.dispose();
    super.dispose();
  }

  // pick tags
  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
      // Keep tagsInput synced if anything else reads it
      tagsInput.text = _selectedTags.join(', ');
    });
  }

  bool validateCourseTitle() {
    if (titleInput.text.trim().isEmpty) {
      setState(() {
        currentStep = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a course title.')),
      );
      return false;
    }
    return true;
  }

  // Override existing course 
  Future<void> _saveChanges() async {

    if (!validateCourseTitle()) return;
      
    db.loadData();

    final formattedTags =
      _selectedTags.isEmpty ? 'None' : _selectedTags.join(', ');
    
    final formattedDiff =
      diffInput.text.trim().isEmpty ? 'None' : diffInput.text.trim();

    if (widget.courseIndex >= 0 && widget.courseIndex < db.courseList.length) {
      db.courseList[widget.courseIndex] = [
        titleInput.text.trim(),
        descInput.text.trim(),
        _existingMaterialPath,
        formattedDiff,
        formattedTags,
      ];
      db.updateDatabase();
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _nextStep() {
    if (currentStep == 0 && !validateCourseTitle()) return;

    if (currentStep < 1) {
      setState(() => currentStep++);
    } else {
      _saveChanges();
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
    } else {
      Navigator.of(context).pop(false);
    }
  }

  

  Widget _buildStepContent() {
    switch (currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text ("Enter a course title:",
              style: TextStyle(
                fontSize: 17,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 10),

            TextFormField(
              controller: titleInput,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black54),
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black54),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Describe your course:',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 250,
              child: TextFormField(
                controller: descInput,
                minLines: null,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.black38),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.black38),
                  ),
                ),
              ),
            ),
          ],
        );

      case 1:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Difficulty:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(width: 16),
                
                SizedBox(
                  width: 170,
                  child: DropdownButtonFormField<String>(
                    value: diffInput.text.isEmpty ? 'None' : diffInput.text,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.black38),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.black38),
                      ),
                    ),

                    items: const ['None', '1', '2', '3']
                      .map((level) => DropdownMenuItem(
                        value: level,
                        child: Text(level),
                      )).toList(),
                      
                    onChanged: (value) {
                      setState(() {
                        diffInput.text = value ?? 'None';
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text('Tags:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 12),

            TagSelector(
              tags: _availableTags,
              selectedTags: _selectedTags,
              onToggle: _toggleTag,
            ),
          ],
        );
    }
  }  


  @override
  Widget build(BuildContext context) {
    final bool isLastStep = currentStep == 1;
      
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xffffecc0),
        foregroundColor: const Color(0xFF292d32),
        
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        
        title: Text('Edit course details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      backgroundColor: const Color(0xffEDBECA),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Step ${currentStep + 1}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Top area: Vertical progress bar + Step content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, right: 16),
                            child: VerticalStepProgress(
                              currentStep: currentStep,
                              totalSteps: 2,
                              height: 360,
                            ),
                          ),
                        
                          // Displays Step 0, 1, or 2 inputs
                          Expanded(
                            child: _buildStepContent(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stacked full-width buttons matching mockup
              if (currentStep > 0) ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: _previousStep,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3EFF6),
                      foregroundColor: Colors.black87,
                      side: const BorderSide(color: Colors.black87, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Back to Previous',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC56B84),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLastStep ? 'Save Changes' : 'Next',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 17,
                        ),
                      ),
                      if (!isLastStep) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}