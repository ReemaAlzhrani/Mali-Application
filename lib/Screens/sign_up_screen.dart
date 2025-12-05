import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'personal_information_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(Theme.of(context).textTheme);

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: cs.onSurface,
        title: Text('Create account', style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: Stack(
        children: [
          const _SoftGreenBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome to Mali!', style: text.headlineSmall!.copyWith(
                          fontWeight: FontWeight.w700, color: cs.onSurface.withOpacity(.95),
                        )),
                        const SizedBox(height: 6),
                        Text('Sign up to continue', style: text.titleMedium!.copyWith(
                          color: cs.onSurface.withOpacity(.80),
                        )),
                        const SizedBox(height: 18),

                        _RoundedField(
                          label: 'Full name',
                          controller: _name,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 12),

                        _RoundedField(
                          label: 'Email',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if ((v ?? '').isEmpty) return 'Enter your email';
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v!)) return 'Invalid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        _RoundedField(
                          label: 'Password',
                          controller: _password,
                          obscureText: _obscure1,
                          suffix: IconButton(
                            onPressed: () => setState(() => _obscure1 = !_obscure1),
                            icon: Icon(_obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                size: 20, color: cs.primary),
                          ),
                          validator: (v) {
                            if ((v ?? '').isEmpty) return 'Enter a password';
                            if (v!.length < 6) return 'At least 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        _RoundedField(
                          label: 'Confirm password',
                          controller: _confirm,
                          obscureText: _obscure2,
                          suffix: IconButton(
                            onPressed: () => setState(() => _obscure2 = !_obscure2),
                            icon: Icon(_obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                size: 20, color: cs.primary),
                          ),
                          validator: (v) {
                            if ((v ?? '').isEmpty) return 'Re-enter your password';
                            if (v != _password.text) return 'Passwords do not match';
                            return null;
                          },
                        ),

                        const SizedBox(height: 22),

                        SizedBox(
                          width: double.infinity, height: 56,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF3E6E50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                              elevation: 0,
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                // بعد إنشاء الحساب → افتح صفحة البيانات الشخصية
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PersonalInformationScreen(
                                      prefilledName: _name.text.trim(),
                                      prefilledEmail: _email.text.trim(),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text('Create account',
                              style: GoogleFonts.ibmPlexSansArabic(
                                fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white,
                              ),
                            ),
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

/* ---------- shared pieces for this file ---------- */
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        suffixIcon: suffix,
        hintStyle: GoogleFonts.ibmPlexSansArabic(color: cs.onSurface.withOpacity(.55), fontSize: 14.5),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.black.withOpacity(.05))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.primary.withOpacity(.40), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.redAccent)),
      ),
    );
  }
}

// نفس الخلفية الخضراء
class _SoftGreenBackground extends StatelessWidget {
  const _SoftGreenBackground();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
          colors: [ Color(0xFF6DAA85), Color(0xFFEFF5F0), Color(0xFF9FC3AE) ], stops: [0.0, .5, 1.0]),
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
  const _Blob({this.top, this.left, this.right, this.bottom, required this.size, required this.color, this.opacity=.8});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(width: size, height: size, decoration: BoxDecoration(color: color.withOpacity(opacity ?? .8), shape: BoxShape.circle)),
    );
  }
}
