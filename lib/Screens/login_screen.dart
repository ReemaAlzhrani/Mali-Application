import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'sign_up_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          const _SoftGreenBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const _LogoMark(),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mali',
                                    style: GoogleFonts.ibmPlexSansArabic(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface.withOpacity(.95),
                                    )),
                                Text('your financial manager',
                                    style: GoogleFonts.ibmPlexSansArabic(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: cs.onSurface.withOpacity(.8),
                                    )),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: w < 380 ? 28 : 40),

                        Text('Welcome back',
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              color: cs.onSurface.withOpacity(.95),
                            )),
                        const SizedBox(height: 20),

                        _RoundedField(
                          label: 'Email',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if ((v ?? '').isEmpty) return 'Enter your email';
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v!)) {
                              return 'Invalid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        _RoundedField(
                          label: 'Password',
                          controller: _password,
                          obscureText: _obscure,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: cs.primary.withOpacity(.9),
                            ),
                            splashRadius: 18,
                          ),
                          validator: (v) {
                            if ((v ?? '').isEmpty) return 'Enter your password';
                            if (v!.length < 6) return 'At least 6 characters';
                            return null;
                          },
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF3E6E50),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28)),
                              elevation: 0,
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const HomeScreen()),
                                );
                              }
                            },
                            child: Text('Log in',
                                style: GoogleFonts.ibmPlexSansArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                )),
                          ),
                        ),
                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF4C7F60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const SignUpScreen()),
                              );
                            },
                            child: Text('New account',
                                style: GoogleFonts.ibmPlexSansArabic(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ====== UI helpers ====== */
class _SoftGreenBackground extends StatelessWidget {
  const _SoftGreenBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF6DAA85), Color(0xFFEFF5F0), Color(0xFF9FC3AE)],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: const [
          _Blob(top: -60, left: -40, size: 220, color: Color(0xFF3E6E50), opacity: .75),
          _Blob(bottom: -40, right: -60, size: 280, color: Color(0xFF8FBEA2), opacity: .75),
          _Blob(top: 220, left: -30, size: 180, color: Color(0xFFEFF5F0), opacity: .9),
          _Blob(bottom: 160, right: 10, size: 160, color: Color(0xFFEFF5F0), opacity: .9),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double? top, left, right, bottom, size, opacity;
  final Color color;
  const _Blob(
      {this.top,
        this.left,
        this.right,
        this.bottom,
        required this.size,
        required this.color,
        this.opacity = .8});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration:
        BoxDecoration(color: color.withOpacity(opacity ?? .8), shape: BoxShape.circle),
      ),
    );
  }
}

class _RoundedField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _RoundedField({
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.validator,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.ibmPlexSansArabic(fontSize: 15.5),
      decoration: InputDecoration(
        hintText: label,
        filled: true,
        fillColor: const Color(0xFFF2F5F7),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        suffixIcon: suffix,
        hintStyle: GoogleFonts.ibmPlexSansArabic(
          color: cs.onSurface.withOpacity(.55),
          fontSize: 14.5,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withOpacity(.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          BorderSide(color: cs.primary.withOpacity(.40), width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          _wave(line: 0, color: Colors.white.withOpacity(.85)),
          _wave(line: 1, color: Colors.white.withOpacity(.75)),
          _wave(line: 2, color: Colors.white.withOpacity(.6)),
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
      ..cubicTo(size.width * .25, size.height * .05, size.width * .45,
          size.height * .35, size.width * .70, size.height * .25)
      ..cubicTo(size.width * .90, size.height * .18, size.width * 1.00,
          size.height * .55, size.width * 1.20, size.height * .50);

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

