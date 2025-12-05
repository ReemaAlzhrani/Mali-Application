import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'addBudget_screen.dart';

class MyDailyExpensesScreen extends StatefulWidget {
  const MyDailyExpensesScreen({super.key});

  @override
  State<MyDailyExpensesScreen> createState() => _MyDailyExpensesScreenState();
}

class _MyDailyExpensesScreenState extends State<MyDailyExpensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchCategory = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: cs.onSurface,
        title: Text(
          'My daily expenses',
          style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          const _SoftGreenBackgroundDE(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('commitments')
                    .where('createdAt', isGreaterThanOrEqualTo: dayStart)
                    .where('createdAt', isLessThan: dayEnd)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    final textTheme =
                    GoogleFonts.ibmPlexSansArabicTextTheme(
                        Theme.of(context).textTheme);
                    return Center(
                      child: Text(
                        'Error loading expenses',
                        style: textTheme.bodyMedium!.copyWith(
                          color: cs.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  final docs = snap.data?.docs ?? [];

                  // فلترة بحسب الكاتيجوري
                  final lowerQuery = _searchCategory.toLowerCase();
                  final filteredDocs = lowerQuery.isEmpty
                      ? docs
                      : docs.where((d) {
                    final data = d.data();
                    final cat =
                    (data['category'] ?? '').toString().toLowerCase();
                    return cat.contains(lowerQuery);
                  }).toList();

                  double total = 0;
                  for (final d in filteredDocs) {
                    final data = d.data();
                    final dynamic amountRaw = data['amount'] ?? 0;
                    if (amountRaw is num) {
                      total += amountRaw.toDouble();
                    }
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔍 شريط البحث
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() => _searchCategory = value.trim());
                        },
                        style: text.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Search by category',
                          hintStyle: text.bodyMedium!.copyWith(
                            color: cs.onSurface.withOpacity(.5),
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: cs.onSurface.withOpacity(.6),
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(.9),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Today',
                        style: text.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withOpacity(.95),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total spent today: ${total.toStringAsFixed(2)} SAR',
                        style: text.bodyMedium!.copyWith(
                          color: cs.onSurface.withOpacity(.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),

                      if (filteredDocs.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              docs.isEmpty
                                  ? 'No expenses for today yet.\nTap + to add one.'
                                  : 'No expenses match this category.',
                              textAlign: TextAlign.center,
                              style: text.bodyMedium!.copyWith(
                                color: cs.onSurface.withOpacity(.7),
                              ),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredDocs.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final doc = filteredDocs[index];
                              final data = doc.data();

                              final String category =
                              (data['category'] ?? 'Other').toString();
                              final String notes =
                              (data['notes'] ?? '').toString().trim();
                              final dynamic amountRaw = data['amount'] ?? 0;
                              final double amount = amountRaw is num
                                  ? amountRaw.toDouble()
                                  : 0.0;

                              final createdAt = data['createdAt'];
                              DateTime? createdAtDate;
                              if (createdAt is Timestamp) {
                                createdAtDate = createdAt.toDate();
                              }

                              return _ExpenseTile(
                                category: category,
                                notes: notes.isEmpty ? null : notes,
                                amount: amount,
                                dateTime: createdAtDate,
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const addBudget_screen()),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final String category;
  final String? notes;
  final double amount;
  final DateTime? dateTime;

  const _ExpenseTile({
    required this.category,
    required this.notes,
    required this.amount,
    required this.dateTime,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(.88),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _categoryIcon(category),
              color: cs.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withOpacity(.95),
                  ),
                ),
                if (notes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall!.copyWith(
                      color: cs.onSurface.withOpacity(.7),
                    ),
                  ),
                ],
                if (dateTime != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(dateTime!),
                    style: text.bodySmall!.copyWith(
                      color: cs.onSurface.withOpacity(.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '-${amount.toStringAsFixed(2)}',
            style: text.titleMedium!.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.error,
            ),
          ),
        ],
      ),
    );
  }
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
      return Icons.home_rounded;
    case 'Savings':
      return Icons.savings_rounded;
    default:
      return Icons.more_horiz_rounded;
  }
}

String _formatDate(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${d.day}/${d.month}/${d.year}  $h:$m';
}

class _SoftGreenBackgroundDE extends StatelessWidget {
  const _SoftGreenBackgroundDE();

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
          _BlobDE(
            top: -60,
            left: -40,
            size: 220,
            color: Color(0xFF3E6E50),
            opacity: .75,
          ),
          _BlobDE(
            bottom: -40,
            right: -60,
            size: 280,
            color: Color(0xFF8FBEA2),
            opacity: .75,
          ),
          _BlobDE(
            top: 220,
            left: -30,
            size: 180,
            color: Color(0xFFEFF5F0),
            opacity: .9,
          ),
          _BlobDE(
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

class _BlobDE extends StatelessWidget {
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double size;
  final Color color;
  final double? opacity;

  const _BlobDE({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.size,
    required this.color,
    this.opacity,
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

