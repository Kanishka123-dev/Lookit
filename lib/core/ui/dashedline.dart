import 'package:flutter/material.dart';

class DashedLinePainter extends CustomPainter {
  final bool isVertical;
  final double dashLength;
  final double dashGap;
  final Color color;
  final double strokeWidth;

  DashedLinePainter({
    this.isVertical = false,
    this.dashLength = 8,
    this.dashGap = 6,
    this.color = Colors.black,
    this.strokeWidth = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;

    double start = 0;

    if (isVertical) {
      /// Vertical dotted line
      while (start < size.height) {
        canvas.drawLine(
          Offset(size.width / 2, start),
          Offset(size.width / 2, start + dashLength),
          paint,
        );
        start += dashLength + dashGap;
      }
    } else {
      /// Horizontal dotted line
      while (start < size.width) {
        canvas.drawLine(
          Offset(start, size.height / 2),
          Offset(start + dashLength, size.height / 2),
          paint,
        );
        start += dashLength + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
