import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_card.dart';

class CustomErrorWidget extends StatelessWidget {
  final FlutterErrorDetails errorDetails;

  const CustomErrorWidget({super.key, required this.errorDetails});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Compact mode for small areas (like buttons, list items)
        if (constraints.maxHeight < 100 || constraints.maxWidth < 200) {
          return Material(
            color: Colors.transparent,
            child: Tooltip(
              message: 'Error: ${errorDetails.summary}',
              child: Center(
                child: Icon(
                  Icons.error_outline,
                  color: Colors.redAccent,
                  size: constraints.smallest.shortestSide * 0.6,
                ),
              ),
            ),
          );
        }

        // Full mode for larger areas (pages, sidebars)
        return Material(
          color: Colors.black87,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AppCard(
                  padding: const EdgeInsets.all(24),
                  backgroundColor: const Color(0xFF1E1E1E),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Something went wrong',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'A critical error occurred while rendering this component.',
                        style: GoogleFonts.inter(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          errorDetails.exception.toString(),
                          style: GoogleFonts.robotoMono(
                            color: Colors.red[200],
                            fontSize: 10,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
