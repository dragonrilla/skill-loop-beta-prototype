import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/data/skill_loop_database.dart';
import 'package:skill_loop/pages/course_material_uploader.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skill_loop/util/audio_technique.dart';
import 'package:skill_loop/util/filter_tags.dart';
import 'package:skill_loop/util/stepper.dart';
import 'package:skill_loop/util/visual_technique.dart';

class CreateCoursePage extends StatefulWidget {
  const CreateCoursePage({super.key});	

  @override
  State<CreateCoursePage> createState() => _CreateCoursePageState();
}

class _CreateCoursePageState extends State<CreateCoursePage> {
  int currentStep = 0;
  SkillLoopDatabase db = SkillLoopDatabase();

  // Audio Technique
  final AudioTechnique _audioTechnique = AudioTechnique();
  
  final List<PlatformFile> _pickedFiles = [];
  final Map<String, int> fileSize = {};

  final TextEditingController titleInput =TextEditingController();
  final TextEditingController descInput =TextEditingController();
  final TextEditingController pathInput =TextEditingController();
  final TextEditingController diffInput =TextEditingController(text: 'None');
  final TextEditingController tagsInput =TextEditingController();

  // Available tags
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

  String _fileKey(PlatformFile file) => '${file.path ?? ''}_${file.name}';

  // Clear form for next use
  void resetForm() {
    titleInput.clear();
    descInput.clear();
    pathInput.clear();
    diffInput.clear();
    tagsInput.clear();
    _selectedTags.clear(); 
    _pickedFiles.clear();
    fileSize.clear();
    currentStep = 0;
  }

  @override
  void dispose(){
    _audioTechnique.dispose();
    titleInput.dispose();
    descInput.dispose();
    pathInput.dispose();
    diffInput.dispose();
    tagsInput.dispose();
    super.dispose();
  }

  // save new course files permanently to database
  Future<String?> _saveFilePermanently(PlatformFile file) async {
    if (file.path == null || file.path!.isEmpty) return null;

    final appStorage = await getApplicationDocumentsDirectory();
    final newFile = File('${appStorage.path}/${file.name}');
    final copied = await File(file.path!).copy(newFile.path);
    return copied.path;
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

  // pick file
  Future<void> _pickCourseMaterial() async {
    try{
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'docx', 'pdf', 'mp4', 'pptx'],
        allowMultiple: true,
        withData: kIsWeb,
      );

      if (result == null || result.files.isEmpty) return;
      
      final List<PlatformFile> files = result.files;
      final Map<String, int> fetchedSizes = {};

      for (final file in files) {
        fetchedSizes[_fileKey(file)] = file.bytes?.length ?? file.size;
      }

      String? savedImagePath;
      if (!kIsWeb) {
        final imageFiles = files.where ((f) {
          final fileExtension = (f.extension ?? '').toLowerCase();
          return fileExtension == 'png' || fileExtension == 'jpg' || fileExtension == 'jpeg';
      });
        final fileToSave = imageFiles.isNotEmpty ? imageFiles.first : files.first;
        savedImagePath = await _saveFilePermanently(fileToSave);
      }

      if (!mounted) return;
        setState(() {
          _pickedFiles.addAll(files);
          fileSize.addAll(fetchedSizes);
          if (savedImagePath != null && pathInput.text.isEmpty) {
            pathInput.text = savedImagePath;
          }
        }
      );
    }
    catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load file: $e')),
      );
    }
  }

  // remove picked files
  void _removePickedFile(PlatformFile file) {
    setState(() {
      _pickedFiles.remove(file);
      if (pathInput.text == file.path) {
        pathInput.clear();
      }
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

  // Saving new course to database
  Future<void> saveNewCourse() async {

    if (!validateCourseTitle()) return;
      
    db.loadData();

    final formattedTags =
      _selectedTags.isEmpty ? 'None' : _selectedTags.join(', ');

    final newCourse = [
      titleInput.text.trim(),
      descInput.text.trim(),
      pathInput.text.trim().isEmpty ? 'lib/assets/images/placeholder.jpg' : pathInput.text.trim(),
      diffInput.text.trim().isEmpty ? 'None' : diffInput.text.trim(),
      formattedTags,
    ];
    
    db.courseList.add(newCourse);
    db.updateDatabase();

    // -- Audio Technique --
    // Play the audio ding using native platform Audio API
    await _audioTechnique.playPublishDing();

    if (!mounted) return;
    
    await PublishedSuccessDialog.show(context);
    
    resetForm();
    Navigator.of(context).pop(true);
  }

  void _nextStep() {
    if (currentStep == 0 && !validateCourseTitle()) return;

    if (currentStep < 2) {
      setState(() => currentStep++);
    } else {
      saveNewCourse();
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

        case 2:
        
        default:
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Course Material',
              style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.black87,
              ),
            ),

            const SizedBox(height: 8),

            const Text('Upload documents, images, videos, or presentation slides to show to the class.',
              style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.3,
              ),
            ),

            const SizedBox(height: 16),

            CourseMaterialUploader(
              pickedFiles: _pickedFiles,
              fileSizes: fileSize,
              onPickFile: _pickCourseMaterial,
              onRemoveFile: _removePickedFile,
            ),
          ],
        );
      
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastStep = currentStep == 2;
      
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xffffecc0),
        foregroundColor: const Color(0xFF292d32),
        
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        
        title: Text('Create new course',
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
                              totalSteps: 3,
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
                        isLastStep ? 'Publish Course' : 'Next',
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