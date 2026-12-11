import 'package:hive_flutter/hive_flutter.dart';

class SkillLoopDatabase {
  List courseList = [];
  List allCourseList = [];

  final _mybox = Hive.box('mybox');

  // create demo data on first app launch
  void createInitialData() {
    courseList = [
      ["How to crotchet Plagg from Miraculous", 
      "This is how to crochet the kwami plagg from miraculous ladybug. The material you need is: ...", 
      "lib/assets/images/placeholder.jpg",
      "1",
      "Arts"],

      ["Python 101", 
      "This course has all basic python lessons", 
      "lib/assets/images/placeholder.jpg",
      "1",
      "Technology"],
    ];
    updateDatabase();
  }

  void loadData() {
    final saved = _mybox.get("COURSELIST");
    if (saved is List) {
      courseList = List.from(saved);
    }
  }

  void updateDatabase() {
    _mybox.put("COURSELIST", courseList);
  }
}