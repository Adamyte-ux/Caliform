import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data.dart';
import '../theme.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, required this.controller});

  final CaliformController controller;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedMuscle = 'الكل';

  List<String> get _muscleFilters => <String>[
    'الكل',
    ...{for (final exercise in exercises) ...exercise.muscles}.toList()..sort(),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = exercises.where((exercise) {
      final query = _query.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          exercise.nameAr.contains(query) ||
          exercise.nameEn.toLowerCase().contains(query) ||
          exercise.muscles.any((muscle) => muscle.contains(query));
      final matchesMuscle =
          _selectedMuscle == 'الكل' ||
          exercise.muscles.contains(_selectedMuscle);
      return matchesQuery && matchesMuscle;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(
          'تعلّم الحركة قبل ما تزيد الحمل',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        const Text(
          'تفاصيل عملية عن العضلات والمعدات والأخطاء الشائعة.',
          style: TextStyle(
            color: CaliformPalette.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'ابحث عن تمرين أو عضلة',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _muscleFilters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final muscle = _muscleFilters[index];
              final selected = muscle == _selectedMuscle;
              return ChoiceChip(
                label: Text(muscle),
                selected: selected,
                onSelected: (_) => setState(() => _selectedMuscle = muscle),
                selectedColor: CaliformPalette.bluePale,
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected ? CaliformPalette.blue : CaliformPalette.ink,
                ),
                side: BorderSide(
                  color: selected
                      ? CaliformPalette.blue.withValues(alpha: 0.35)
                      : CaliformPalette.line,
                ),
                visualDensity: VisualDensity.compact,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                '${filtered.length} تمارين',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(
              Icons.camera_alt_outlined,
              size: 15,
              color: CaliformPalette.cameraCyan,
            ),
            const SizedBox(width: 5),
            const Text(
              'دعم كاميرا تجريبي',
              style: TextStyle(
                color: CaliformPalette.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'ما لقينا تمارين مطابقة. جرّب كلمة ثانية.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CaliformPalette.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )
        else
          ...filtered.map(
            (exercise) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ExerciseLibraryCard(
                exercise: exercise,
                onTap: () => _showDetails(exercise),
              ),
            ),
          ),
        const SizedBox(height: 3),
        const Text(
          'علامة الكاميرا تعني أن التمرين مخطط لدعم فحص الوضعية لاحقاً، وليست دليلاً على وجود تحليل آلي حالياً.',
          style: TextStyle(
            color: CaliformPalette.muted,
            fontSize: 11,
            height: 1.45,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _showDetails(Exercise exercise) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CaliformPalette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => _ExerciseDetailsSheet(
        exercise: exercise,
        canBuildPlan: widget.controller.canBuildPlan,
        onAdd: () async {
          Navigator.of(context).pop();
          await _addToPlan(exercise);
        },
        onUpgrade: () {
          Navigator.of(context).pop();
          _showUpgradeMessage();
        },
      ),
    );
  }

  Future<void> _addToPlan(Exercise exercise) async {
    final dayKeys = widget.controller.plan.days.keys.toList()..sort();
    if (!widget.controller.canBuildPlan) {
      _showUpgradeMessage();
      return;
    }
    if (dayKeys.isEmpty) {
      _message('افتح منشئ الخطة واختار أيام تدريب أولاً.');
      return;
    }
    final selectedDay = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: CaliformPalette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'أضف التمرين لأي يوم؟',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
              ),
              const SizedBox(height: 6),
              Text(
                exercise.nameAr,
                style: const TextStyle(
                  color: CaliformPalette.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              ...dayKeys.map(
                (day) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_today_outlined,
                    color: CaliformPalette.blue,
                  ),
                  title: Text(
                    weekdays[day],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${widget.controller.plan.days[day]?.length ?? 0} تمارين',
                  ),
                  onTap: () => Navigator.pop(context, day),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selectedDay != null) {
      await widget.controller.addExercise(selectedDay, exercise.id);
      if (mounted) {
        _message('تمت إضافة ${exercise.nameAr} إلى ${weekdays[selectedDay]}.');
      }
    }
  }

  void _showUpgradeMessage() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة التمارين ضمن Pro'),
        content: const Text(
          'تقدر تتصفح المكتبة مجاناً. بناء الخطة وإضافة التمارين مخصصان لباقة Pro أو Ultra. التفعيل الموجود حالياً تجريبي فقط، بدون دفع حقيقي.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لاحقاً'),
          ),
          FilledButton(
            onPressed: () async {
              await widget.controller.setTier('pro');
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('تجربة Pro'),
          ),
        ],
      ),
    );
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _ExerciseLibraryCard extends StatelessWidget {
  const _ExerciseLibraryCard({required this.exercise, required this.onTap});
  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: CaliformPalette.bluePale,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.fitness_center,
                color: CaliformPalette.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          exercise.nameAr,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (exercise.cameraSupported) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.camera_alt_outlined,
                          size: 15,
                          color: CaliformPalette.cameraCyan,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    exercise.muscles.join(' • '),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CaliformPalette.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    children: [
                      _SmallTag(text: exercise.difficulty),
                      _SmallTag(text: exercise.equipment),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_left, color: CaliformPalette.muted),
          ],
        ),
      ),
    ),
  );
}

class _SmallTag extends StatelessWidget {
  const _SmallTag({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: CaliformPalette.paper,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 9,
        color: CaliformPalette.muted,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ExerciseDetailsSheet extends StatelessWidget {
  const _ExerciseDetailsSheet({
    required this.exercise,
    required this.canBuildPlan,
    required this.onAdd,
    required this.onUpgrade,
  });

  final Exercise exercise;
  final bool canBuildPlan;
  final VoidCallback onAdd;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        18,
        18,
        MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  exercise.nameAr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text(
            '${exercise.nameEn} • ${exercise.difficulty}',
            style: const TextStyle(
              color: CaliformPalette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          _DetailLine(
            icon: Icons.accessibility_new,
            label: 'العضلات',
            value: exercise.muscles.join('، '),
          ),
          _DetailLine(
            icon: Icons.fitness_center,
            label: 'المعدات',
            value: exercise.equipment,
          ),
          _DetailLine(
            icon: Icons.repeat,
            label: 'جرعة بداية مقترحة',
            value:
                '${exercise.defaultSets} مجموعات × ${exercise.defaultValue} ${unitLabel(exercise)}',
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E2),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: CaliformPalette.fix,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'خطأ شائع: ${exercise.commonMistake}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: CaliformPalette.ink,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (exercise.cameraSupported) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(
                  Icons.camera_alt_outlined,
                  size: 16,
                  color: CaliformPalette.cameraCyan,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'فحص الكاميرا لهذا التمرين مخطط للمرحلة القادمة — غير متصل حالياً.',
                    style: TextStyle(
                      fontSize: 11,
                      color: CaliformPalette.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canBuildPlan ? onAdd : onUpgrade,
              icon: Icon(canBuildPlan ? Icons.add : Icons.lock_outline),
              label: Text(
                canBuildPlan ? 'أضف إلى خطتي' : 'أضف إلى الخطة — Pro',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: CaliformPalette.blue),
        const SizedBox(width: 9),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(
              color: CaliformPalette.muted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
