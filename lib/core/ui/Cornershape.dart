import 'package:flutter/material.dart';

/// A card-like widget clipped with a bottom-left concave (wave) cut.
/// It also draws a shadow + border matching the shape.
class WaveClippedCard extends StatelessWidget {
  final double waveDepth;
  final double waveWidth;
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;

  const WaveClippedCard({
    super.key,
    this.waveDepth = 30,
    this.waveWidth = 70,
    this.fillColor = const Color(0xFF2B2E3D),
    this.borderColor = const Color(0xFFF0EDE2),
    this.borderWidth = 4,
  });

  @override
  Widget build(BuildContext context) {
    final clipper =
        BottomLeftWaveClipper(waveDepth: waveDepth, waveWidth: waveWidth);

    return Stack(
      children: [
        // shadow + border drawn by painter
        CustomPaint(
          size: Size.infinite,
          painter: _ClipPathPainter(
            clipper: clipper,
            fillColor: fillColor,
            borderColor: borderColor,
            borderWidth: borderWidth,
          ),
        ),

        // clipped content
        ClipPath(
          clipper: clipper,
          child: Container(
            color: fillColor,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    'Hello',
                    style: TextStyle(color: Colors.white70, fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Wave clipped\nbottom-left corner',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Clipper that cuts a concave/wave shape from the bottom-left corner.
/// waveDepth: how "deep" the concave cut goes up from the bottom edge (px).
/// waveWidth: how far the cut extends from the left along the bottom (px).
class BottomLeftWaveClipper extends CustomClipper<Path> {
  final double waveDepth;
  final double waveWidth;

  BottomLeftWaveClipper({
    this.waveDepth = 30,
    this.waveWidth = 70,
  });

  @override
  Path getClip(Size size) {
    final path = Path();

    // Start from top-left
    path.moveTo(0, 0);

    // Top edge to top-right
    path.lineTo(size.width, 0);

    // Right edge down to bottom-right
    path.lineTo(size.width, size.height);

    // Bottom edge towards left, but stop where wave begins
    final startX = waveWidth;
    path.lineTo(startX, size.height);

    // Draw a smooth concave curve (quadratic) from (startX, bottom)
    // to (0, size.height - waveDepth), with control point to make it smooth.
    // Adjust control multiplier to change curvature.
    final cpX = startX * 0.4; // control point x
    final cpY =
        size.height - waveDepth * 1.4; // control point y (pulls curve up)
    path.quadraticBezierTo(cpX, cpY, 0, size.height - waveDepth);

    // Left edge up to top-left
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant BottomLeftWaveClipper oldClipper) {
    return oldClipper.waveDepth != waveDepth ||
        oldClipper.waveWidth != waveWidth;
  }
}

/// Painter that draws the same path (shadow + border) so the clipped card has a border and shadow.
/// It calls the clipper.getClip to get the exact same path.
class _ClipPathPainter extends CustomPainter {
  final BottomLeftWaveClipper clipper;
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;

  _ClipPathPainter({
    required this.clipper,
    required this.fillColor,
    required this.borderColor,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // get the path matching the clipper for this size
    final path = clipper.getClip(size);

    // draw a subtle shadow
    canvas.drawShadow(path, Colors.black.withOpacity(0.35), 6.0, true);

    // fill
    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fill);

    // border stroke
    final stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
