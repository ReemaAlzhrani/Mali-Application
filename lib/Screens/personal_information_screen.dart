import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_screen.dart';

class PersonalInformationScreen extends StatefulWidget {
  final String? prefilledName;
  final String? prefilledEmail;

  final bool isNewUser;

  const PersonalInformationScreen({
    super.key,
    this.prefilledName,
    this.prefilledEmail,
    this.isNewUser = false,
  });

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _income = TextEditingController();

  String? _ageRange;
  String _status = 'Student';
  final _ageOptions = const ['18-25', '26-35', '36-45', '46+'];

  bool _loading = true;

  @override
  void initState() {
    super.initState();

    if (!widget.isNewUser) {
      if (widget.prefilledName != null) _name.text = widget.prefilledName!;
      if (widget.prefilledEmail != null) _email.text = widget.prefilledEmail!;
      _loadProfile();
    } else {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _income.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc('current')
          .get();

      if (doc.exists) {
        final d = doc.data()!;
        _name.text = (d['name'] ?? _name.text).toString();
        _email.text = (d['email'] ?? _email.text).toString();
        _phone.text = (d['phone'] ?? '').toString();
        final num incomeNum = (d['income'] ?? 0);
        _income.text = incomeNum is num ? incomeNum.toString() : '';
        _ageRange = d['ageRange'] as String?;
        _status = (d['status'] as String?) ?? _status;
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    final incomeValue = double.tryParse(_income.text.trim()) ?? 0.0;

    await FirebaseFirestore.instance.collection('profiles').doc('current').set({
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.replaceAll(RegExp(r'\D'), ''),
      'ageRange': _ageRange,
      'status': _status,
      'income': incomeValue,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text =
    GoogleFonts.ibmPlexSansArabicTextTheme(Theme.of(context).textTheme);

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: cs.onSurface,
        title: Text('Personal information',
            style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: Stack(
        children: [
          const _SoftGreenBackground(),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Complete your profile to start with Mali',
                              style: text.titleLarge!.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface.withOpacity(.95),
                              )),
                          const SizedBox(height: 14),

                          _RoundedTextField(
                            label: 'Full name',
                            controller: _name,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                          ),
                          const SizedBox(height: 12),

                          _RoundedTextField(
                            label: 'Email',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if ((v ?? '').isEmpty) {
                                return 'Enter your email';
                              }
                              final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                  .hasMatch(v!.trim());
                              return ok ? null : 'Enter a valid email';
                            },
                          ),
                          const SizedBox(height: 12),

                          _RoundedTextField(
                            label: 'Phone number',
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            prefixText: '+966 ',
                            validator: (v) {
                              final raw =
                              (v ?? '').replaceAll(RegExp(r'\D'), '');
                              if (raw.isEmpty) return 'Enter phone number';
                              if (!raw.startsWith('5')) {
                                return 'Phone must start with 5';
                              }
                              if (raw.length != 9) {
                                return 'Phone must be 9 digits';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          _RoundedTextField(
                            label: 'Monthly income (SAR)',
                            controller: _income,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                            validator: (v) {
                              if ((v ?? '').trim().isEmpty) {
                                return 'Enter income amount';
                              }
                              final x = double.tryParse(v!.trim());
                              if (x == null) return 'Enter a valid number';
                              if (x < 0) return 'Income cannot be negative';
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          _RoundedDropdown<String>(
                            label: 'Age range',
                            value: _ageRange,
                            items: _ageOptions,
                            onChanged: (v) => setState(() => _ageRange = v),
                            validator: (v) =>
                            (v == null) ? 'Select your age' : null,
                          ),

                          const SizedBox(height: 16),

                          Text('Status',
                              style: text.titleMedium!.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface.withOpacity(.95))),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final s in [
                                'Student',
                                'Employee',
                                'Unemployed',
                                'Other'
                              ])
                                ChoiceChip(
                                  label: Text(s),
                                  selected: _status == s,
                                  onSelected: (_) =>
                                      setState(() => _status = s),
                                  selectedColor: cs.primary.withOpacity(.12),
                                  labelStyle: GoogleFonts.ibmPlexSansArabic(
                                    fontWeight: FontWeight.w600,
                                    color: _status == s
                                        ? cs.primary
                                        : cs.onSurface.withOpacity(.8),
                                  ),
                                ),
                            ],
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
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  await _saveProfile();
                                  if (!mounted) return;
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const HomeScreen()),
                                        (route) => false,
                                  );
                                }
                              },
                              child: Text(
                                'Save',
                                style: GoogleFonts.ibmPlexSansArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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

/* ---------- shared pieces ---------- */
class _RoundedTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? prefixText;
  final String? Function(String?)? validator;

  const _RoundedTextField({
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.prefixText,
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
        prefixText: prefixText,
        filled: true,
        fillColor: const Color(0xFFF2F5F7),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        hintStyle: GoogleFonts.ibmPlexSansArabic(
            color: cs.onSurface.withOpacity(.55), fontSize: 14.5),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withOpacity(.05))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: cs.primary.withOpacity(.40), width: 1.5)),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    );
  }
}

class _RoundedDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;

  const _RoundedDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textStyle = GoogleFonts.ibmPlexSansArabic(fontSize: 15.5);

    return DropdownButtonFormField<T>(
      value: value,
      items: items
          .map((e) =>
          DropdownMenuItem(value: e, child: Text('$e', style: textStyle)))
          .toList(),
      onChanged: onChanged,
      validator: validator,
      icon: Icon(Icons.expand_more_rounded, color: cs.primary),
      decoration: InputDecoration(
        hintText: label,
        filled: true,
        fillColor: const Color(0xFFF2F5F7),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        hintStyle: GoogleFonts.ibmPlexSansArabic(
            color: cs.onSurface.withOpacity(.55), fontSize: 14.5),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withOpacity(.05))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: cs.primary.withOpacity(.40), width: 1.5)),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    );
  }
}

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
          stops: [0.0, .5, 1.0],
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

