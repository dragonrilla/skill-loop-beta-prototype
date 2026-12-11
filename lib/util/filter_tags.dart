import 'package:material_ui/material_ui.dart';

class TagSelector extends StatelessWidget {
  final List<String> tags;
  final Set<String> selectedTags;
  final ValueChanged<String> onToggle;

  const TagSelector({
    super.key,
    required this.tags,
    required this.selectedTags,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Move tags to most top
    final sortedTags = [
      ...selectedTags,
      ...tags.where((tag) => !selectedTags.contains(tag)),
    ];

    return Wrap(
      spacing: 8, // horizontal gap between tags
      runSpacing: 8, // vertical gap between rows
      children: sortedTags.map((tag) {
        final isSelected = selectedTags.contains(tag);

        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onToggle(tag),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE3D5EC) // Soft lavender from mockup
                  : Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.close,
                    size: 14,
                    color: Colors.black87,
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}