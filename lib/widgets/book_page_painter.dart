import 'package:flutter/material.dart';

class BookPagePainter extends CustomPainter {
  final String text;
  final double fontSize;
  final bool isDarkMode;

  BookPagePainter({
    required this.text,
    required this.fontSize,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF121212) : const Color(0xFFFFFBF0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(12),
      ),
      bgPaint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          height: 1.5,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      textAlign: TextAlign.justify,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(maxWidth: size.width - 24);
    textPainter.paint(canvas, const Offset(12, 12));
  }

  @override
  bool shouldRepaint(covariant BookPagePainter oldDelegate) =>
      oldDelegate.text != text ||
      oldDelegate.fontSize != fontSize ||
      oldDelegate.isDarkMode != isDarkMode;
}
