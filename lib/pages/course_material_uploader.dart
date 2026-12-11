import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

class CourseMaterialUploader extends StatelessWidget {
  final List<PlatformFile> pickedFiles;
  final Map<String, int> fileSizes;
  final VoidCallback onPickFile;
  Function (PlatformFile file)? onRemoveFile;

  CourseMaterialUploader({
    super.key,
    required this.pickedFiles,
    this.fileSizes = const {},
    required this.onPickFile, 
    this.onRemoveFile,
  });

  // to display file size
  String _formatSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Color _badgeColor(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return const Color.fromARGB(255, 255, 98, 96);
      case 'mp4':
        return Colors.blue.shade600;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.pink.shade600;
      case 'pptx':
      case 'docx':
        return Colors.deepPurple.shade500;
      default:
        return Colors.amber.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Supported Files: PNG, JPG, JPEG, DOCX, PDF, MP4, PPTX',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        
        const SizedBox(height: 12),
        
        ElevatedButton.icon(
            onPressed : onPickFile,
            icon: Icon(Icons.upload_file),
            label: Text("Pick File"),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink[400],
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ),

        const SizedBox(height: 16),

        if (pickedFiles.isEmpty) 
          Text(
            "No files uploaded yet.",
            style: TextStyle(fontSize: 14, color: Color(0xff80426e)),
          )
        else ...[
          const Text(
            "Uploaded successfully: ",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
        
          const SizedBox(height: 8),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: pickedFiles.map((file) {
              final extension = file.extension ?? 'none';
              final badgeColor = _badgeColor(extension);

              return SizedBox(
                width: 132,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 76,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          
                          child: Text(
                            extension.startsWith('.') ? extension: '.$extension',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        
                        if (onRemoveFile != null)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => onRemoveFile!(file),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _formatSize(file.size),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}