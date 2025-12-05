import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_screen.dart';
import 'personal_information_screen.dart';

class addBudget_screen extends StatefulWidget {
  const addBudget_screen({super.key});
  @override
  State<addBudget_screen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends State<addBudget_screen> {
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _selectedCategory;

  //Firestore
  final _commitmentsCol = FirebaseFirestore.instance.collection('commitments');
  final _profileDoc = FirebaseFirestore.instance
      .collection('profiles')
      .doc('current');

  final List<String> _categories = const [
    'More',
    'Bills',
    'Groceries',
    'Transport',
    'Rent',
    'Savings',
  ];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final batch = FirebaseFirestore.instance.batch();

    final newDoc = _commitmentsCol.doc();
    batch.set(newDoc, {
      'category': _selectedCategory ?? 'Other',
      'amount': amount,
      'notes': _notesCtrl.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(_profileDoc, {
      'income': FieldValue.increment(-amount),
    }, SetOptions(merge: true));

    await batch.commit();

    _amountCtrl.clear();
    _notesCtrl.clear();
    setState(() => _selectedCategory = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added and total income updated ✅')),
    );
  }

  IconData _categoryIcon(String c) {
    switch (c) {
      case 'Bills':
        return Icons.receipt_long_rounded;
      case 'Groceries':
        return Icons.shopping_basket_rounded;
      case 'Transport':
        return Icons.directions_bus_rounded;
      case 'Rent':
        return Icons.home_work_rounded;
      case 'Savings':
        return Icons.savings_rounded;
      default:
        return Icons.add_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(.92),
        elevation: 0,
        foregroundColor: cs.onSurface,
        title: Text(
          'My commitments',
          style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          const _SoftGreenBackgroundAB(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _RoundedFieldAB(
                    label: 'Amount',
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _RoundedFieldAB(label: 'Notes', controller: _notesCtrl),

                  const SizedBox(height: 12),
                  Text(
                    'Categories',
                    style: text.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withOpacity(.95),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // شبكة الفئات
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.92),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        const double tileW = 78;
                        const double spacing = 10;
                        final int perRow =
                        ((c.maxWidth + spacing) / (tileW + spacing))
                            .floor()
                            .clamp(2, 4);
                        final double calcSpacing = perRow > 1
                            ? (c.maxWidth - perRow * tileW) / (perRow - 1)
                            : 0;

                        return Wrap(
                          spacing: calcSpacing,
                          runSpacing: 14,
                          children: _categories.map((name) {
                            final selected = _selectedCategory == name;
                            return SizedBox(
                              width: tileW,
                              child: _CategoryTile(
                                title: name,
                                icon: _categoryIcon(name),
                                selected: selected,
                                onTap: () => setState(
                                      () => _selectedCategory = name == 'More'
                                      ? null
                                      : name,
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Icon(
                        Icons.list_alt_rounded,
                        color: cs.onSurface.withOpacity(.85),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Commitments list',
                        style: text.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  //Firestore
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.92),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _commitmentsCol
                          .orderBy('createdAt', descending: true)
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (snap.hasError) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text('Error: ${snap.error}'),
                          );
                        }
                        final docs = snap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'No commitments yet. Add your first above.',
                              style: text.bodyMedium!.copyWith(
                                color: cs.onSurface.withOpacity(.6),
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (int i = 0; i < docs.length; i++) ...[
                              _CommitmentRow(
                                item: _Commitment(
                                  id: docs[i].id,
                                  category:
                                  docs[i].data()['category'] ?? 'Other',
                                  amount: (docs[i].data()['amount'] ?? 0)
                                      .toDouble(),
                                  notes: docs[i].data()['notes'] ?? '',
                                ),
                                onRemove: () async {
                                  final amount = (docs[i].data()['amount'] ?? 0)
                                      .toDouble();
                                  final batch = FirebaseFirestore.instance
                                      .batch();
                                  batch.delete(_commitmentsCol.doc(docs[i].id));
                                  batch.set(_profileDoc, {
                                    'income': FieldValue.increment(amount),
                                  }, SetOptions(merge: true));
                                  await batch.commit();
                                },
                              ),
                              if (i != docs.length - 1)
                                Divider(
                                  height: 1,
                                  color: Colors.black.withOpacity(.08),
                                ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.check_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 66,
        color: Colors.white.withOpacity(.92),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavIconAB(
              icon: Icons.home_rounded,
              selected: false,
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                );
              },
            ),
            const SizedBox(width: 56),
            _NavIconAB(
              icon: Icons.person_rounded,
              selected: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PersonalInformationScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/* ===== Models , UI helpers ===== */
class _Commitment {
  final String id;
  final String category;
  final double amount;
  final String notes;
  _Commitment({
    required this.id,
    required this.category,
    required this.amount,
    required this.notes,
  });
}

class _CommitmentRow extends StatelessWidget {
  final _Commitment item;
  final VoidCallback onRemove;
  const _CommitmentRow({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: Colors.redAccent.withOpacity(.85),
            onPressed: onRemove,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.category,
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      item.amount.toStringAsFixed(2),
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withOpacity(.9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: cs.onSurface.withOpacity(.15),
                        width: 1.2,
                      ),
                    ),
                  ),
                  child: Text(
                    item.notes.isEmpty ? 'No notes' : item.notes,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: cs.onSurface.withOpacity(.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundedFieldAB extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  const _RoundedFieldAB({
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: GoogleFonts.ibmPlexSansArabic(fontSize: 15.5),
      decoration: InputDecoration(
        hintText: label,
        filled: true,
        fillColor: const Color(0xFFF2F5F7),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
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
          borderSide: BorderSide(
            color: cs.primary.withOpacity(.40),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 78,
                height: 66,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? cs.primary
                        : Colors.black.withOpacity(.06),
                    width: selected ? 1.3 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 22,
                    color: title == 'More'
                        ? cs.primary
                        : (selected
                        ? cs.primary
                        : cs.onSurface.withOpacity(.75)),
                  ),
                ),
              ),
              Positioned(
                bottom: -10,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3E6E50),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 78,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: text.labelSmall!.copyWith(
              height: 1.2,
              color: cs.onSurface.withOpacity(.9),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavIconAB extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _NavIconAB({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      iconSize: 28,
      onPressed: onTap,
      icon: Icon(
        icon,
        color: selected ? cs.primary : cs.onSurface.withOpacity(.55),
      ),
    );
  }
}

class _SoftGreenBackgroundAB extends StatelessWidget {
  const _SoftGreenBackgroundAB();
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
          _BlobAB(
            top: -60,
            left: -40,
            size: 220,
            color: Color(0xFF3E6E50),
            opacity: .75,
          ),
          _BlobAB(
            bottom: -40,
            right: -60,
            size: 280,
            color: Color(0xFF8FBEA2),
            opacity: .75,
          ),
          _BlobAB(
            top: 220,
            left: -30,
            size: 180,
            color: Color(0xFFEFF5F0),
            opacity: .9,
          ),
          _BlobAB(
            bottom: 160,
            right: 10,
            size: 160,
            color: Color(0xFFEFF5F0),
            opacity: .9,
          ),
        ],
      ),
    );
  }
}

class _BlobAB extends StatelessWidget {
  final double? top, left, right, bottom, size, opacity;
  final Color color;
  const _BlobAB({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.size,
    required this.color,
    this.opacity = .8,
  });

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
        decoration: BoxDecoration(
          color: color.withOpacity(opacity ?? .8),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
