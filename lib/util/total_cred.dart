import 'package:material_ui/material_ui.dart';

class CreditBadge extends StatelessWidget {
  final int credits;
  final String gemImagePath;
  final VoidCallback? onTap;
  
  const CreditBadge({
    super.key,
    required this.credits,
    this.gemImagePath = 'lib/assets/images/credits.png',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black54, width: 0.5),
        ),
        
        // Seperate Credits + ActionButton
        child: IntrinsicHeight(
        child: Row (
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: const Color(0xFFE5E5EA),
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1A279),
                      shape: BoxShape.circle,
                    ),
                    
                    child: Image.asset(
                      gemImagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.diamond,
                        size: 16,
                        color: Colors.lightBlueAccent,
                      ),
                    ),
                  ),

                  SizedBox(width: 8),

                  Text(
                    //'$credits',
                    "150",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            Container (width: 1, color: Colors.black54),  //divider

            Material(
              color: const Color(0xFFFDF3EA),
              child: InkWell(
                onTap: onTap,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  
                  child: Center(
                    child: Icon(
                      Icons.add_circle_outline,
                      size: 24,
                      color: Colors.black87,
                    ),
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