import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SavingGoalsScreen extends StatefulWidget {
  const SavingGoalsScreen({super.key});

  @override
  State<SavingGoalsScreen> createState() => _SavingGoalsScreenState();
}

class _SavingGoalsScreenState extends State<SavingGoalsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _savedController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  Future<void> _addGoal(
    String name,
    double targetAmount,
    double savedAmount,
  ) async {
    await FirebaseFirestore.instance.collection('saving_goals').add({
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': savedAmount.clamp(0, targetAmount),
      'createdAt': Timestamp.now(),
    });

    _nameController.clear();
    _targetController.clear();
    _savedController.clear();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _updateGoalSavedAmount(
    String docId,
    double targetAmount,
    double currentAmount,
  ) async {
    _savedController.text = currentAmount.toStringAsFixed(2);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Update saved amount'),
          content: TextField(
            controller: _savedController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Saved so far (SAR)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newSaved =
                    double.tryParse(_savedController.text.trim()) ?? 0;
                await FirebaseFirestore.instance
                    .collection('saving_goals')
                    .doc(docId)
                    .update({'currentAmount': newSaved.clamp(0, targetAmount)});
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteGoal(String docId, String name) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete goal'),
          content: Text('Are you sure you want to delete "$name"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('saving_goals')
                    .doc(docId)
                    .delete();
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showAddGoalDialog() {
    _nameController.clear();
    _targetController.clear();
    _savedController.clear();

    showDialog(
      context: context,
      builder: (context) {
        // متغيرات الأخطاء (تظهر باللون الأحمر)
        String? nameError;
        String? targetError;
        String? savedError;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Add saving goal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'What do you want to buy?',
                        hintText: 'e.g. Gold bracelet, luxury watch',
                        border: const OutlineInputBorder(),
                        errorText: nameError, // <-- هنا يظهر الخطأ بالأحمر
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Total price (SAR)',
                        border: const OutlineInputBorder(),
                        errorText: targetError,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _savedController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Saved so far (SAR)',
                        hintText: 'You can put 0 now',
                        border: const OutlineInputBorder(),
                        errorText: savedError,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // نعيد تعيين الأخطاء
                    nameError = null;
                    targetError = null;
                    savedError = null;

                    final name = _nameController.text.trim();
                    final targetText = _targetController.text.trim();
                    final savedText = _savedController.text.trim();

                    final targetAmount = double.tryParse(targetText);
                    double savedAmount =
                        savedText.isEmpty ? 0 : (double.tryParse(savedText) ?? -1);

                    // تحقق الاسم
                    if (name.isEmpty) {
                      nameError = 'Please enter a goal name';
                    }

                    // تحقق من المبلغ الكلي
                    if (targetAmount == null || targetAmount <= 0) {
                      targetError = 'Total price must be a positive number';
                    }

                    // نتحقق من saved فقط لو target صحيح
                    if (targetAmount != null && targetAmount > 0) {
                      if (savedAmount < 0) {
                        savedError = 'Saved amount cannot be negative';
                      } else if (savedAmount > targetAmount) {
                        savedError =
                            'Saved amount cannot be more than total price';
                      }
                    }

                    // نحدّث الـ UI في الدialog
                    setStateDialog(() {});

                    // لو في أي خطأ ما نرسل على فايربيس
                    if (nameError != null ||
                        targetError != null ||
                        savedError != null) {
                      return;
                    }

                    // هنا كل شيء صحيح، نضيف الهدف
                    savedAmount = savedAmount.clamp(0, targetAmount!);
                    _addGoal(name, targetAmount, savedAmount);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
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
        title: const Text('Saving goals'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: cs.onSurface,
      ),
      body: Stack(
        children: [
          const _SoftGreenBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('saving_goals')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No saving goals yet.\nTap + to add something you want to buy.',
                        textAlign: TextAlign.center,
                        style: text.titleMedium!.copyWith(
                          color: cs.onSurface.withOpacity(.75),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();
                      final name = (data['name'] ?? '').toString();
                      final target = (data['targetAmount'] ?? 0).toDouble();
                      final current = (data['currentAmount'] ?? 0).toDouble();

                      final progress = target > 0
                          ? (current / target).clamp(0.0, 1.0)
                          : 0.0;
                      final remaining =
                          (target - current).clamp(0.0, double.infinity);
                      final isCompleted = progress >= 1.0 || remaining == 0.0;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.92),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: text.titleMedium!.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface.withOpacity(.95),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                  ),
                                  onPressed: () => _updateGoalSavedAmount(
                                    doc.id,
                                    target,
                                    current,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteGoal(doc.id, name),
                                ),
                              ],
                            ),
                            if (isCompleted) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.celebration_rounded,
                                    size: 18,
                                    color: Color(0xFF2E7D32),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Goal completed! Great job 🎉',
                                    style: text.bodySmall!.copyWith(
                                      color: const Color(0xFF2E7D32),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ] else
                              const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: cs.primary.withOpacity(.15),
                              color: const Color(0xFF3E6E50),
                              minHeight: 8,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Progress: ${(progress * 100).toStringAsFixed(0)}%',
                              style: text.bodyMedium!.copyWith(
                                color: cs.onSurface.withOpacity(.75),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${current.toStringAsFixed(2)} / ${target.toStringAsFixed(2)} SAR',
                              style: text.bodySmall!.copyWith(
                                color: cs.onSurface.withOpacity(.65),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Remaining: ${remaining.toStringAsFixed(2)} SAR',
                              style: text.bodySmall!.copyWith(
                                color: cs.onSurface.withOpacity(.65),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Use the edit icon to update saved amount',
                              style: text.bodySmall!.copyWith(
                                color: cs.onSurface.withOpacity(.5),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGoalDialog,
        child: const Icon(Icons.add_rounded),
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
          stops: [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

