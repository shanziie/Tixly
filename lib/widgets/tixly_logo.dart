import 'dart:math' as math;
import 'package:flutter/material.dart';

class TixlyLogo extends StatelessWidget {
  final double fontSize;
  final Color? color;

  const TixlyLogo({
    super.key,
    required this.fontSize,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? const Color(0xFF2563EB); // Royal Blue
    // Sizing ratio: Width is roughly 4.2x scale, height is roughly 1.8x scale
    final double scale = fontSize / 40.0;
    final double width = 260.0 * scale;
    final double height = 80.0 * scale;

    return Center(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          size: Size(width, height),
          painter: TixlyNewLogoPainter(color: logoColor, baseFontSize: fontSize),
        ),
      ),
    );
  }
}

// ==========================================
// Tixly Brand Vector Logo Painter
// ==========================================
class TixlyNewLogoPainter extends CustomPainter {
  final Color color;
  final double baseFontSize;

  TixlyNewLogoPainter({required this.color, required this.baseFontSize});

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = baseFontSize / 40.0;

    final paintStroke = Paint()
      ..color = color
      ..strokeWidth = 1.2 * scale
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final paintWhiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // ==========================================
    // 1. Letter 'T' (Serif Text)
    // ==========================================
    final textPainterT = TextPainter(
      text: TextSpan(
        text: 'T',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: 50 * scale,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainterT.paint(canvas, Offset(0, -6 * scale));

    // ==========================================
    // 2. Letter 'i' (Headphone + 1 + Globe)
    // ==========================================
    final double iCenterX = 76 * scale;
    final double iCenterY = 32 * scale;

    // A. Draw Globe (Dot of the 'i')
    final double globeY = 12 * scale;
    canvas.drawCircle(Offset(iCenterX, globeY), 7 * scale, paintStroke);
    // Latitudes & Longitudes lines on the globe
    canvas.drawLine(Offset(iCenterX - 7 * scale, globeY), Offset(iCenterX + 7 * scale, globeY), paintStroke);
    canvas.drawLine(Offset(iCenterX, globeY - 7 * scale), Offset(iCenterX, globeY + 7 * scale), paintStroke);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(iCenterX, globeY), width: 4 * scale, height: 14 * scale),
      paintStroke,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(iCenterX, globeY), width: 14 * scale, height: 4 * scale),
      paintStroke,
    );

    // B. Draw body '1'
    final textPainter1 = TextPainter(
      text: TextSpan(
        text: '1',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: 32 * scale,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter1.paint(canvas, Offset(iCenterX - textPainter1.width / 2, 20 * scale));

    // C. Draw Headband Arches
    // Outer headband arc
    canvas.drawArc(
      Rect.fromCenter(center: Offset(iCenterX, iCenterY), width: 34 * scale, height: 32 * scale),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = color
        ..strokeWidth = 2.0 * scale
        ..style = PaintingStyle.stroke,
    );
    // Inner headband arc
    canvas.drawArc(
      Rect.fromCenter(center: Offset(iCenterX, iCenterY), width: 28 * scale, height: 28 * scale),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = color
        ..strokeWidth = 1.0 * scale
        ..style = PaintingStyle.stroke,
    );

    // D. Left & Right Ear Cushions (Tilted ovals with wireframe grids)
    canvas.save();
    canvas.translate(iCenterX - 18 * scale, iCenterY + 4 * scale);
    canvas.rotate(0.12);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 8 * scale, height: 16 * scale), paintFill);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 8 * scale, height: 16 * scale), Paint()..color = Colors.white..strokeWidth = 0.5..style = PaintingStyle.stroke);
    canvas.restore();

    canvas.save();
    canvas.translate(iCenterX + 18 * scale, iCenterY + 4 * scale);
    canvas.rotate(-0.12);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 8 * scale, height: 16 * scale), paintFill);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 8 * scale, height: 16 * scale), Paint()..color = Colors.white..strokeWidth = 0.5..style = PaintingStyle.stroke);
    canvas.restore();

    // E. Microphone arm extending down to mouth/chin
    final micPath = Path()
      ..moveTo(iCenterX - 16 * scale, iCenterY + 10 * scale)
      ..quadraticBezierTo(iCenterX - 10 * scale, iCenterY + 22 * scale, iCenterX - 2 * scale, iCenterY + 22 * scale);
    canvas.drawPath(micPath, Paint()..color = color..strokeWidth = 1.5 * scale..style = PaintingStyle.stroke);
    canvas.drawCircle(Offset(iCenterX - 2 * scale, iCenterY + 22 * scale), 2.5 * scale, paintFill);

    // ==========================================
    // 3. Letter 'x' (Crossing stubs with gear inserts)
    // ==========================================
    final double xCenterX = 136 * scale;
    final double xCenterY = 32 * scale;

    canvas.save();
    canvas.translate(xCenterX, xCenterY);
    
    // Draw cross lobes (overlapping diagonal rounded rectangles)
    canvas.save();
    canvas.rotate(math.pi / 4);
    final lobe1 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 14 * scale, height: 38 * scale),
      Radius.circular(6 * scale),
    );
    canvas.drawRRect(lobe1, paintFill);
    canvas.restore();

    canvas.save();
    canvas.rotate(-math.pi / 4);
    final lobe2 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 14 * scale, height: 38 * scale),
      Radius.circular(6 * scale),
    );
    canvas.drawRRect(lobe2, paintFill);
    canvas.restore();

    // Draw main center gear wheel in white
    final double centerGearRad = 4.0 * scale;
    canvas.drawCircle(Offset.zero, centerGearRad, paintWhiteFill);
    
    // Draw gear teeth ticks
    final gearTeethPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.2 * scale
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 8; i++) {
      final double angle = (i * math.pi) / 4;
      canvas.drawLine(
        Offset(math.cos(angle) * centerGearRad, math.sin(angle) * centerGearRad),
        Offset(math.cos(angle) * (centerGearRad + 2 * scale), math.sin(angle) * (centerGearRad + 2 * scale)),
        gearTeethPaint,
      );
    }
    // Draw center core gear hub hole in brown
    canvas.drawCircle(Offset.zero, 1.8 * scale, paintFill);

    // Draw smaller white gear wheels in the four quadrants of the X
    final List<Offset> quadOffsets = [
      Offset(-10 * scale, -10 * scale),
      Offset(10 * scale, -10 * scale),
      Offset(-10 * scale, 10 * scale),
      Offset(10 * scale, 10 * scale),
    ];

    for (final offset in quadOffsets) {
      canvas.drawCircle(offset, 2.5 * scale, paintWhiteFill);
      // Small gear core
      canvas.drawCircle(offset, 1.0 * scale, paintFill);
    }

    canvas.restore();

    // ==========================================
    // 4. Letter 'l' (Serif Text)
    // ==========================================
    final textPainterL = TextPainter(
      text: TextSpan(
        text: 'l',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: 50 * scale,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainterL.paint(canvas, Offset(172 * scale, -6 * scale));

    // ==========================================
    // 5. Letter 'y' (Serif Text with loop tail)
    // ==========================================
    final textPainterY = TextPainter(
      text: TextSpan(
        text: 'y',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: 50 * scale,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainterY.paint(canvas, Offset(190 * scale, -4 * scale));

    // ==========================================
    // 6. Registered Trademark ® Symbol
    // ==========================================
    final textPainterTM = TextPainter(
      text: TextSpan(
        text: '®',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: 14 * scale,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainterTM.paint(canvas, Offset(228 * scale, -4 * scale));

    // ==========================================
    // 7. Slogan "RELIABLE IT SOLUTIONS" (Sans-serif)
    // ==========================================
    final textPainterSlogan = TextPainter(
      text: TextSpan(
        text: 'RELIABLE IT SOLUTIONS',
        style: TextStyle(
          fontFamily: 'sans-serif',
          fontSize: 10 * scale,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8 * scale,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainterSlogan.layout();
    // Center slogan below Tixly letters
    final double sloganX = (240 * scale - textPainterSlogan.width) / 2;
    textPainterSlogan.paint(canvas, Offset(sloganX + 10 * scale, 58 * scale));
  }

  @override
  bool shouldRepaint(covariant TixlyNewLogoPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.baseFontSize != baseFontSize;
}
