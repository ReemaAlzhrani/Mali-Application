import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class splash_screen extends StatefulWidget {
  const splash_screen({super.key});

  @override
  State<splash_screen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<splash_screen> {
  @override
  void initState() {
    super.initState();
    // مدة العرض (تقدر تغيّرها)
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Scaffold(
      body: Stack(
        children: [
          // خلفية مالي (تدرّج + توهج خفيف)
          const _SplashBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 40,
                bottom: 120,
              ), // 👈 يرجع النص لليسار وتحت شوي
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // 👈 محاذاة لليسار
                  children: [
                    Text(
                      'Mali',
                      style: textTheme.displaySmall!.copyWith(
                        color: Colors.white, // أبيض نقي 100%
                        fontWeight: FontWeight.w800,
                        fontSize: 44,
                        height: 1,
                        letterSpacing: 0.5,
                        shadows: const [
                          Shadow(
                            blurRadius: 4,
                            color: Colors.black26,
                            offset: Offset(1, 1),
                          ),
                        ], // 👈 ظل خفيف لتحسين التباين
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your smart financial assistant',
                      style: textTheme.titleLarge!.copyWith(
                        color: Colors.white, // أبيض صافي بدون شفافية
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                        shadows: const [
                          Shadow(
                            blurRadius: 4,
                            color: Colors.black26,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _WaveMark(color: Colors.white, size: 46),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackground extends StatelessWidget {
  const _SplashBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // تدرّج الخلفية
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF6DAA85), Color(0xFF6DAA85)],
            ),
          ),
        ),
        // توهج/blur وسط الشاشة (RadialGradient بديل سريع)
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, 0.05),
              radius: 0.65,
              colors: [
                Color.fromARGB(180, 255, 255, 255),
                Color.fromARGB(0, 255, 255, 255),
              ],
              stops: [0.0, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _WaveMark extends StatelessWidget {
  final Color color;
  final double size;
  const _WaveMark({required this.color, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          _wave(line: 0, color: color.withOpacity(.95)),
          _wave(line: 1, color: color.withOpacity(.8)),
          _wave(line: 2, color: color.withOpacity(.65)),
        ],
      ),
    );
  }

  Widget _wave({required int line, required Color color}) {
    return Positioned.fill(
      left: line.toDouble(),
      child: CustomPaint(painter: _WavePainter(color)),
    );
  }
}

class _WavePainter extends CustomPainter {
  final Color color;
  _WavePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(1, size.height * .15)
      ..cubicTo(
        size.width * .25,
        size.height * .05,
        size.width * .45,
        size.height * .35,
        size.width * .70,
        size.height * .25,
      )
      ..cubicTo(
        size.width * .90,
        size.height * .18,
        size.width * 1.00,
        size.height * .55,
        size.width * 1.20,
        size.height * .50,
      );

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
