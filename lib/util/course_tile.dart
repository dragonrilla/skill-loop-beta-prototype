
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class CourseTile extends StatelessWidget {
  final String courseName;
  final String courseDesc;
  final String materialPath;
  final String difficulty;
  final String tags;
  final VoidCallback? onEdit;
  

  const CourseTile({
    super.key,
    required this.courseName,
    required this.courseDesc,
    required this.materialPath,
    required this.difficulty,
    required this.tags,
    this.onEdit,
  });

  // Colours for tags
  Color _getTagColor(String tag) {
    switch (tag.toLowerCase()) {
      case 'gaming':
        return const Color(0xFFDCD3EE); 
      case 'technology':
        return const Color(0xFFE7CEEB); 
      case 'cultural':
        return const Color(0xFFF6C6A5); 
      case 'other / misc':
        return const Color(0xFFC5E8D5); 
      case 'physics':
        // return const Color(0xFFD3E4F6); 
      case 'business':
        return const Color(0xFFD3E4F6); 
      case 'cooking':
        // return const Color(0xFFD3E4F6); 
      case 'arts':
        return const Color(0xFFF9E2AE); 
      default:
        return const Color(0xFFE3D5EC);
    }
  }

  // set Course Thumbnail
  Widget _buildThumbnail() {
    final isAsset = materialPath.startsWith('lib/') ||
        materialPath.startsWith('assets/');

    if (!isAsset && !kIsWeb && File(materialPath).existsSync()) {
      return Image.file(
        File(materialPath),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackThumbnail(),  
        // error builder is to determine + call the fallback method,, so that it doesnt end up with the red error screen 
        // if error cannot make thumbnail, will use the placeholder img
        // the brackets is to put parameter kinda thing, but we use placeholders (_)
        // so like all kinds of anything error will just terus call the fallback
      );
    }

    return Image.asset(
      materialPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _fallbackThumbnail(),
    );
  }

  // The fallback thumbnail builder
  // EDIT: can change to our own image
  Widget _fallbackThumbnail() {
    return Container(
      color: const Color(0xFFF3EFF6),
      alignment: Alignment.center,
      child: const Icon(
        Icons.school_outlined,
        size: 36,
        color: Color(0xFF80426E),
      ),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    final List<String> tagList = (tags.trim().isEmpty || tags == 'None')
        ? ['Other / Misc']
        : tags.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      clipBehavior: Clip.hardEdge,
      
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black26, width: 1),
      ),
      
      child: Row (
        crossAxisAlignment: CrossAxisAlignment.center,
        
        children: [
          // Course Image
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black12, width: 0.8),
            ),
            child: _buildThumbnail(),
          ),

          const SizedBox(width: 16),
          
          // Course Info
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  courseName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 20,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 8),
                
                // Course Tags
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: tagList.map((tag) {   
                    // .map = > Takes each String ('tag') and turns it into an object
                    // kinda like .toString is take int and turn into a String
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _getTagColor(tag),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Edit Button
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: onEdit ?? () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCB7087),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Edit",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
        ],
      ),
    );
  }
}