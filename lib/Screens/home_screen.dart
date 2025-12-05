import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'addBudget_screen.dart';
import 'personal_information_screen.dart';
import 'my_daily_expenses_screen.dart'; // 👈 تمت الإضافة هنا

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const _HomeSoftGreenBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _HomeLogoMark(),
                      const SizedBox(width: 10),
                      Text(
                        'Mali',
                        style: text.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withOpacity(.95),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.notifications_none_rounded),
                        onPressed: () {},
                        color: cs.onSurface.withOpacity(.8),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Hello!',
                    style: text.headlineSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withOpacity(.95),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total monthly income',
                    style: text.titleMedium!.copyWith(
                      color: cs.onSurface.withOpacity(.80),
                    ),
                  ),
                  const SizedBox(height: 6),

                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('profiles')
                        .doc('current')
                        .snapshots(),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return Text(
                          'Loading...',
                          style: text.headlineSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withOpacity(.9),
                          ),
                        );
                      }
                      if (!snap.hasData || !(snap.data?.exists ?? false)) {
                        return Text(
                          '0.00 SAR',
                          style: text.headlineSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withOpacity(.9),
                          ),
                        );
                      }
                      final data = snap.data!.data()!;
                      final num incomeNum = (data['income'] ?? 0);
                      final income = incomeNum is num
                          ? incomeNum.toStringAsFixed(2)
                          : '0.00';
                      return Text(
                        '$income SAR',
                        style: text.headlineSmall!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withOpacity(.9),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  _dynamicMonthlySummary(context),

                  const SizedBox(height: 28),

                  Text(
                    'My services',
                    style: text.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withOpacity(.95),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _ServiceTile(
                          title: 'Quick add',
                          icon: Icons.receipt_long_rounded,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ServiceTile(
                          title: 'My daily expenses',
                          icon: Icons.autorenew_rounded,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                const MyDailyExpensesScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ServiceTile(
                          title: 'Budgets',
                          icon: Icons.pie_chart_rounded,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const addBudget_screen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 66,
        color: Colors.white.withOpacity(.92),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavIcon(
              icon: Icons.home_rounded,
              selected: _currentIndex == 0,
              onTap: () => setState(() => _currentIndex = 0),
            ),
            const SizedBox(width: 56),
            _NavIcon(
              icon: Icons.person_rounded,
              selected: _currentIndex == 1,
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

  Widget _dynamicMonthlySummary(BuildContext context) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('commitments')
          .where('createdAt', isGreaterThanOrEqualTo: monthStart)
          .where('createdAt', isLessThan: monthEnd)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _ExpenseSummaryCard(
            items: [
              _SummaryItem(label: 'Basics', ratio: 0),
              _SummaryItem(label: 'Transport', ratio: 0),
              _SummaryItem(label: 'Savings', ratio: 0),
            ],
          );
        }

        final docs = snap.data?.docs ?? [];

        final sums = <String, double>{};
        for (final d in docs) {
          final data = d.data();
          final cat = (data['category'] ?? 'Other').toString();
          final amt = (data['amount'] ?? 0).toDouble();
          sums[cat] = (sums[cat] ?? 0) + amt;
        }

        final basics =
            (sums['Bills'] ?? 0) +
                (sums['Groceries'] ?? 0) +
                (sums['Rent'] ?? 0);
        final transport = (sums['Transport'] ?? 0);
        final savings = (sums['Savings'] ?? 0);

        final total = basics + transport + savings;

        final items = [
          _SummaryItem(label: 'Basics', ratio: total > 0 ? basics / total : 0),
          _SummaryItem(
            label: 'Transport',
            ratio: total > 0 ? transport / total : 0,
          ),
          _SummaryItem(
            label: 'Savings',
            ratio: total > 0 ? savings / total : 0,
          ),
        ];

        return _ExpenseSummaryCard(items: items);
      },
    );
  }
}

class _ExpenseSummaryCard extends StatelessWidget {
  final List<_SummaryItem> items;
  const _ExpenseSummaryCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expense summary (current month)',
            style: text.titleMedium!.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface.withOpacity(.95),
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((e) => _SummaryRow(item: e)).toList(),
        ],
      ),
    );
  }
}

class _SummaryItem {
  final String label;
  final double ratio;
  const _SummaryItem({required this.label, required this.ratio});
}

class _SummaryRow extends StatelessWidget {
  final _SummaryItem item;
  const _SummaryRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = GoogleFonts.ibmPlexSansArabicTextTheme(
      Theme.of(context).textTheme,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '${(item.ratio * 100).round()}%',
              style: text.labelLarge!.copyWith(
                color: cs.onSurface.withOpacity(.75),
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: item.ratio.clamp(0, 1),
                minHeight: 14,
                backgroundColor: const Color(0xFFE6ECE9),
                color: const Color(0xFF3E6E50),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Text(
              item.label,
              style: text.labelLarge!.copyWith(
                color: cs.onSurface.withOpacity(.90),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  const _ServiceTile({required this.title, required this.icon, this.onTap});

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
                height: 112,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.92),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(child: Icon(icon, size: 34, color: cs.primary)),
              ),
              Positioned(
                bottom: -14,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3E6E50),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: 110,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _NavIcon({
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

class _HomeSoftGreenBackground extends StatelessWidget {
  const _HomeSoftGreenBackground();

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
          _HomeBlob(
            top: -60,
            left: -40,
            size: 220,
            color: Color(0xFF3E6E50),
            opacity: .75,
          ),
          _HomeBlob(
            bottom: -40,
            right: -60,
            size: 280,
            color: Color(0xFF8FBEA2),
            opacity: .75,
          ),
          _HomeBlob(
            top: 220,
            left: -30,
            size: 180,
            color: Color(0xFFEFF5F0),
            opacity: .9,
          ),
          _HomeBlob(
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

class _HomeBlob extends StatelessWidget {
  final double? top, left, right, bottom, size, opacity;
  final Color color;
  const _HomeBlob({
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

class _HomeLogoMark extends StatelessWidget {
  const _HomeLogoMark();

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
      child: CustomPaint(painter: _HomeWavePainter(color)),
    );
  }
}

class _HomeWavePainter extends CustomPainter {
  final Color color;
  _HomeWavePainter(this.color);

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
