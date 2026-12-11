
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skill_loop/pages/create_course_page.dart';
import 'package:skill_loop/pages/course_page.dart';
import 'package:skill_loop/pages/layout.dart';

//import 'package:firebase_core/firebase_core.dart';
//import 'firebase_options.dart'; 

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  // init database
  await Hive.initFlutter();
  await Hive.openBox('mybox');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // VARIABLES

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SkillLoopLayout(), //set the landing page as the layout page
      theme: ThemeData(primarySwatch: Colors.pink ),
      routes: {
        '/coursepage' : (context) => CoursePage(),
        '/newcourse': (context) => CreateCoursePage(),
       
      },

    );
  }
}
