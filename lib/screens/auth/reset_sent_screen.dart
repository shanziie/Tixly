import 'package:flutter/material.dart';
import '../../core/router.dart';

class ResetSentScreen extends StatelessWidget {
  const ResetSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Match design beige
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Customized Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacementNamed(AppRoutes.login),
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_back_ios, color: Color(0xFF3B7A9E), size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Back',
                          style: TextStyle(
                            color: Color(0xFF3B7A9E),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Reset Instructions Sent',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF332014),
                      ),
                    ),
                  ),
                  // empty block to balance header layout
                  const SizedBox(width: 60),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 2. Winged Envelope Custom painted Mascot Illustration
                    Center(
                      child: SizedBox(
                        width: 250,
                        height: 200,
                        child: CustomPaint(
                          painter: WingedEnvelopePainter(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 3. Headline & Description text
                    const Text(
                      'Check your Inbox!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF332014),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'We\'ve sent a password reset link to the\nemail associated with your Tixly account.\nPlease check your spam folder if you don\'t\nsee it in a few minutes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // 4. Return to Login Button (Blue-Teal Pill)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4DA0B8), // Soft Blue-Teal
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26.0),
                          ),
                        ),
                        child: const Text(
                          'Return to Login',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 5. Customized Light Blue Footer Block
            Container(
              color: const Color(0xFFE5F0F5),
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B7A9E).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.confirmation_num_outlined,
                          size: 16,
                          color: Color(0xFF3B7A9E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Tixly',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF3B7A9E),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Support section clicked.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      'Need help? Contact Support',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// Winged Flying Envelope custom painter
// ==========================================
class WingedEnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 + 10);

    // 1. Draw light green/teal background circle
    final bgPaint = Paint()
      ..color = const Color(0xFFE8ECEF) // soft grey-teal
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w / 2, h / 2 - 10), 65, bgPaint);

    // Draw secondary soft circle outline
    final outlinePaint = Paint()
      ..color = const Color(0xFF4DA0B8).withValues(alpha: 0.1)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(w / 2, h / 2 - 10), 75, outlinePaint);

    // 2. Draw flying angel wings
    final wingPaint = Paint()
      ..color = const Color(0xFF4DA0B8).withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    final wingOutline = Paint()
      ..color = const Color(0xFF3B7A9E)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Left wing
    final leftWingPath = Path()
      ..moveTo(center.dx - 30, center.dy - 10)
      ..cubicTo(center.dx - 70, center.dy - 50, center.dx - 90, center.dy - 20, center.dx - 75, center.dy + 10)
      ..cubicTo(center.dx - 65, center.dy + 20, center.dx - 45, center.dy + 15, center.dx - 30, center.dy + 5)
      ..close();
    canvas.drawPath(leftWingPath, wingPaint);
    canvas.drawPath(leftWingPath, wingOutline);

    // Right wing
    final rightWingPath = Path()
      ..moveTo(center.dx + 30, center.dy - 10)
      ..cubicTo(center.dx + 70, center.dy - 50, center.dx + 90, center.dy - 20, center.dx + 75, center.dy + 10)
      ..cubicTo(center.dx + 65, center.dy + 20, center.dx + 45, center.dy + 15, center.dx + 30, center.dy + 5)
      ..close();
    canvas.drawPath(rightWingPath, wingPaint);
    canvas.drawPath(rightWingPath, wingOutline);

    // 3. Draw Envelope Mascot Body (White Rect with face)
    final envWidth = 80.0;
    final envHeight = 54.0;
    final envLeft = center.dx - envWidth / 2;
    final envTop = center.dy - envHeight / 2;

    final paintEnvBody = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final paintStroke = Paint()
      ..color = const Color(0xFF332014)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final envRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(envLeft, envTop, envWidth, envHeight),
      const Radius.circular(8.0),
    );
    
    // Draw envelope base
    canvas.drawRRect(envRect, paintEnvBody);
    canvas.drawRRect(envRect, paintStroke);

    // Envelope back flap triangle lines
    canvas.drawLine(Offset(envLeft, envTop), Offset(center.dx, center.dy + 8), paintStroke);
    canvas.drawLine(Offset(envLeft + envWidth, envTop), Offset(center.dx, center.dy + 8), paintStroke);
    canvas.drawLine(Offset(envLeft, envTop + envHeight), Offset(center.dx, center.dy + 8), paintStroke);
    canvas.drawLine(Offset(envLeft + envWidth, envTop + envHeight), Offset(center.dx, center.dy + 8), paintStroke);

    // Draw little pink heart sealing flap
    final heartPaint = Paint()
      ..color = const Color(0xFFF1948A)
      ..style = PaintingStyle.fill;
    final heartPath = Path();
    final hx = center.dx;
    final hy = center.dy + 8;
    heartPath.moveTo(hx, hy - 4);
    heartPath.cubicTo(hx - 5, hy - 9, hx - 10, hy - 4, hx, hy + 4);
    heartPath.cubicTo(hx + 10, hy - 4, hx + 5, hy - 9, hx, hy - 4);
    canvas.drawPath(heartPath, heartPaint);
    canvas.drawPath(heartPath, paintStroke);

    // 4. Mascot face (Happy closed eyes and smile)
    // Left eye (smiling curve)
    final eyePathL = Path()
      ..moveTo(center.dx - 22, center.dy - 12)
      ..quadraticBezierTo(center.dx - 18, center.dy - 16, center.dx - 14, center.dy - 12);
    canvas.drawPath(eyePathL, paintStroke);

    // Right eye
    final eyePathR = Path()
      ..moveTo(center.dx + 14, center.dy - 12)
      ..quadraticBezierTo(center.dx + 18, center.dy - 16, center.dx + 22, center.dy - 12);
    canvas.drawPath(eyePathR, paintStroke);

    // Smile
    final smilePath = Path()
      ..moveTo(center.dx - 5, center.dy - 4)
      ..quadraticBezierTo(center.dx, center.dy - 1, center.dx + 5, center.dy - 4);
    canvas.drawPath(smilePath, paintStroke);

    // Cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFF1948A).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - 25, center.dy - 8), 4, cheekPaint);
    canvas.drawCircle(Offset(center.dx + 25, center.dy - 8), 4, cheekPaint);

    // 5. Floating Red Heart (Top Right)
    final fHeartPaint = Paint()
      ..color = const Color(0xFFE74C3C)
      ..style = PaintingStyle.fill;
    final fHeartPath = Path();
    final fhx = center.dx - 35;
    final fhy = center.dy - 65;
    fHeartPath.moveTo(fhx, fhy - 5);
    fHeartPath.cubicTo(fhx - 6, fhy - 11, fhx - 12, fhy - 5, fhx, fhy + 6);
    fHeartPath.cubicTo(fhx + 12, fhy - 5, fhx + 6, fhy - 11, fhx, fhy - 5);
    canvas.drawPath(fHeartPath, fHeartPaint);
    canvas.drawPath(fHeartPath, paintStroke);

    // 6. Flying Paper Airplane (Top Right)
    final px = center.dx + 50;
    final py = center.dy - 60;
    final planePaint = Paint()
      ..color = const Color(0xFFE8ECEF)
      ..style = PaintingStyle.fill;

    final planePath = Path()
      ..moveTo(px, py)
      ..lineTo(px - 22, py - 6)
      ..lineTo(px - 14, py + 12)
      ..close();
    canvas.drawPath(planePath, planePaint);
    canvas.drawPath(planePath, paintStroke);

    // Under-wing fold
    final planeFold = Path()
      ..moveTo(px - 14, py + 12)
      ..lineTo(px - 10, py + 2)
      ..lineTo(px, py)
      ..close();
    canvas.drawPath(planeFold, paintStroke);

    // Trailing dotted pathway loop
    final trailPaint = Paint()
      ..color = const Color(0xFF3B7A9E).withValues(alpha: 0.5)
      ..strokeWidth = 1.0;
    
    // Draw trail dashes
    canvas.drawLine(Offset(px - 25, py - 4), Offset(px - 32, py - 2), trailPaint);
    canvas.drawLine(Offset(px - 36, py - 1), Offset(px - 44, py + 1), trailPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
