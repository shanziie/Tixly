import 'package:flutter/material.dart';
import '../../core/router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              // 1. Header Title & Subtitle
              const Text(
                'Welcome to Tixly!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF332014),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your account has been created.\nYou\'re all set to start exploring!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const Spacer(),

              // 2. Custom ticket mascot illustration
              Center(
                child: SizedBox(
                  width: 250,
                  height: 250,
                  child: CustomPaint(
                    painter: TicketMascotPainter(),
                  ),
                ),
              ),
              
              const Spacer(),

              // 3. Go to Dashboard Button (Green Pill)
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8AB69B), // Soft Green
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.0),
                    ),
                  ),
                  child: const Text(
                    'Go to Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 4. Footer link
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
                  'Need help? Contact Support.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// Ticket Mascot & Confetti Painter
// ==========================================
class TicketMascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 + 10);

    // 1. Draw light green background circle
    final bgPaint = Paint()
      ..color = const Color(0xFFE5F1E9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w / 2, h / 2 + 15), 80, bgPaint);

    // 2. Draw mascot shadow (subtle grey ellipse)
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, center.dy + 82), width: 100, height: 12),
      shadowPaint,
    );

    // 3. Draw Ticket Mascot Body (Blue Ticket)
    final ticketPaint = Paint()
      ..color = const Color(0xFF8DC5FA)
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final double tx = center.dx - 45;
    final double ty = center.dy - 65;
    final double tw = 90;
    final double th = 130;

    // Draw ticket outline with notches on left and right borders
    path.moveTo(tx + 12, ty);
    path.lineTo(tx + tw - 12, ty);
    path.quadraticBezierTo(tx + tw, ty, tx + tw, ty + 12);
    
    // Right cutout
    path.lineTo(tx + tw, ty + th * 0.4);
    path.arcToPoint(
      Offset(tx + tw, ty + th * 0.6),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.lineTo(tx + tw, ty + th - 12);
    path.quadraticBezierTo(tx + tw, ty + th, tx + tw - 12, ty + th);
    
    path.lineTo(tx + 12, ty + th);
    path.quadraticBezierTo(tx, ty + th, tx, ty + th - 12);
    
    // Left cutout
    path.lineTo(tx, ty + th * 0.6);
    path.arcToPoint(
      Offset(tx, ty + th * 0.4),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.lineTo(tx, ty + 12);
    path.quadraticBezierTo(tx, ty, tx + 12, ty);
    path.close();

    canvas.drawPath(path, ticketPaint);

    // Draw dark blue borders/outlines for the ticket body
    final outlinePaint = Paint()
      ..color = const Color(0xFF4C7AA8)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, outlinePaint);

    // 4. Mascot Green Cap (Cap dome + Visor)
    final capPaint = Paint()
      ..color = const Color(0xFF86B995)
      ..style = PaintingStyle.fill;
    final capOutline = Paint()
      ..color = const Color(0xFF426851)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Visor/Bill
    final visorPath = Path()
      ..moveTo(center.dx - 40, ty - 2)
      ..quadraticBezierTo(center.dx - 20, ty - 18, center.dx + 15, ty - 12)
      ..quadraticBezierTo(center.dx + 42, ty - 10, center.dx + 42, ty)
      ..quadraticBezierTo(center.dx + 15, ty - 4, center.dx - 40, ty - 2)
      ..close();
    canvas.drawPath(visorPath, capPaint);
    canvas.drawPath(visorPath, capOutline);

    // Cap Dome
    final domePath = Path()
      ..moveTo(center.dx - 30, ty - 2)
      ..cubicTo(center.dx - 30, ty - 32, center.dx + 15, ty - 32, center.dx + 15, ty - 2)
      ..close();
    canvas.drawPath(domePath, capPaint);
    canvas.drawPath(domePath, capOutline);

    // Cap little top button
    canvas.drawCircle(Offset(center.dx - 8, ty - 26), 4, capPaint);
    canvas.drawCircle(Offset(center.dx - 8, ty - 26), 4, capOutline);

    // 5. Facial features (Happy Eyes, Mouth, Cheeks)
    final eyePaint = Paint()
      ..color = const Color(0xFF2C3E50)
      ..style = PaintingStyle.fill;
    final whitePaint = Paint()
      ..color = Colors.white;

    // Eye Left
    canvas.drawCircle(Offset(center.dx - 18, center.dy - 12), 6.5, eyePaint);
    canvas.drawCircle(Offset(center.dx - 20, center.dy - 14), 2.0, whitePaint);

    // Eye Right
    canvas.drawCircle(Offset(center.dx + 18, center.dy - 12), 6.5, eyePaint);
    canvas.drawCircle(Offset(center.dx + 16, center.dy - 14), 2.0, whitePaint);

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFF1948A).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - 28, center.dy - 6), 6, cheekPaint);
    canvas.drawCircle(Offset(center.dx + 28, center.dy - 6), 6, cheekPaint);

    // Big happy mouth
    final mouthPaint = Paint()
      ..color = const Color(0xFF2C3E50)
      ..style = PaintingStyle.fill;
    final tonguePaint = Paint()
      ..color = const Color(0xFFE74C3C)
      ..style = PaintingStyle.fill;

    final mouthPath = Path()
      ..moveTo(center.dx - 12, center.dy + 4)
      ..quadraticBezierTo(center.dx, center.dy + 20, center.dx + 12, center.dy + 4)
      ..quadraticBezierTo(center.dx, center.dy + 6, center.dx - 12, center.dy + 4)
      ..close();
    
    // Clip tongue inside mouth
    canvas.save();
    final clipPath = Path()
      ..moveTo(center.dx - 12, center.dy + 4)
      ..quadraticBezierTo(center.dx, center.dy + 20, center.dx + 12, center.dy + 4)
      ..close();
    canvas.clipPath(clipPath);
    canvas.drawPath(mouthPath, mouthPaint);
    canvas.drawCircle(Offset(center.dx, center.dy + 14), 7, tonguePaint);
    canvas.restore();

    // Outlined mouth edge
    final mouthOutline = Paint()
      ..color = const Color(0xFF2C3E50)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(clipPath, mouthOutline);

    // 6. Mascot Arms and Legs
    final limbPaint = Paint()
      ..color = const Color(0xFF4C7AA8)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Left Arm raised
    final armLeft = Path()
      ..moveTo(tx + 2, center.dy + 15)
      ..quadraticBezierTo(tx - 26, center.dy - 4, tx - 18, center.dy - 32);
    canvas.drawPath(armLeft, limbPaint);

    // Right Arm holding mini ticket stubs
    final armRight = Path()
      ..moveTo(tx + tw - 2, center.dy + 15)
      ..quadraticBezierTo(tx + tw + 26, center.dy - 4, tx + tw + 18, center.dy - 32);
    canvas.drawPath(armRight, limbPaint);
    
    // Draw tiny ticket stub in right hand
    final miniTicketPaint = Paint()
      ..color = const Color(0xFFD47043)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(tx + tw + 18, center.dy - 36), width: 14, height: 20),
      miniTicketPaint,
    );

    // Left Leg
    final legLeft = Path()
      ..moveTo(center.dx - 22, ty + th - 2)
      ..lineTo(center.dx - 22, ty + th + 24)
      ..quadraticBezierTo(center.dx - 32, ty + th + 28, center.dx - 34, ty + th + 26);
    canvas.drawPath(legLeft, limbPaint);

    // Right Leg
    final legRight = Path()
      ..moveTo(center.dx + 22, ty + th - 2)
      ..lineTo(center.dx + 22, ty + th + 24)
      ..quadraticBezierTo(center.dx + 32, ty + th + 28, center.dx + 34, ty + th + 26);
    canvas.drawPath(legRight, limbPaint);

    // 7. Confetti particles (Green, Orange, Blue, Yellow shapes)
    final List<ConfettiParticle> confetti = [
      ConfettiParticle(Offset(center.dx - 75, center.dy - 55), const Color(0xFFD47043), 6, true),
      ConfettiParticle(Offset(center.dx - 85, center.dy + 10), const Color(0xFF5E8B75), 8, false),
      ConfettiParticle(Offset(center.dx - 55, center.dy + 65), const Color(0xFF3882E4), 6, true),
      ConfettiParticle(Offset(center.dx + 70, center.dy - 65), const Color(0xFFF1C40F), 8, false),
      ConfettiParticle(Offset(center.dx + 82, center.dy + 15), const Color(0xFFD47043), 7, true),
      ConfettiParticle(Offset(center.dx + 60, center.dy + 55), const Color(0xFF5E8B75), 6, false),
    ];

    for (final p in confetti) {
      final paintConfetti = Paint()
        ..color = p.color
        ..style = PaintingStyle.fill;

      if (p.isSquare) {
        canvas.save();
        canvas.translate(p.offset.dx, p.offset.dy);
        canvas.rotate(0.6); // tilt confetti
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 1.5), paintConfetti);
        canvas.restore();
      } else {
        canvas.drawCircle(p.offset, p.size / 2, paintConfetti);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ConfettiParticle {
  final Offset offset;
  final Color color;
  final double size;
  final bool isSquare;

  ConfettiParticle(this.offset, this.color, this.size, this.isSquare);
}
