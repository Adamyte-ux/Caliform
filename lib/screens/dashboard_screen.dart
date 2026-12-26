import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data.dart';
import '../theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenPlan,
    required this.onOpenBuilder,
  });

  final CaliformController controller;
  final VoidCallback onOpenPlan;
  final VoidCallback onOpenBuilder;

  int get _todayIndex => (DateTime.now().weekday + 1) % 7; // السبت = 0

  @override
  Widget build(BuildContext context) {
    final today = _todayIndex;
    final todayExercises =
        controller.plan.days[today] ?? const <ExerciseEntry>[];
    final sortedDays = controller.plan.days.keys.toList()..sort();
    final weeklyMinutes = controller.plan.days.values.fold<int>(
      0,
      (sum, entries) => sum + entries.length * 8,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً ${controller.userName ?? 'بك'}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: CaliformPalette.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${weekdays[today]} • خليك ثابت، وخلي الحركة نظيفة.',
                    style: const TextStyle(
                      color: CaliformPalette.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: CaliformPalette.clayPale,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_outlined,
                    color: CaliformPalette.clay,
                    size: 18,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${controller.streak} يوم',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: CaliformPalette.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ScoreCard(controller: controller),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'جلسة اليوم',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      controller.plan.name,
                      style: const TextStyle(
                        color: CaliformPalette.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  todayExercises.isEmpty
                      ? 'اليوم راحة حسب جدولك.'
                      : '${todayExercises.length} تمارين • حوالي ${todayExercises.length * 8} دقيقة',
                  style: const TextStyle(
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (todayExercises.isEmpty)
                  _EmptyDay(onOpenBuilder: onOpenBuilder)
                else ...[
                  for (final entry in todayExercises.take(4))
                    _ExerciseRow(
                      entry: entry,
                      onCheck: () => _showCheckInfo(
                        context,
                        exerciseById(entry.exerciseId),
                      ),
                    ),
                  if (todayExercises.length > 4)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Text(
                        '+ ${todayExercises.length - 4} تمارين أخرى',
                        style: const TextStyle(
                          color: CaliformPalette.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _showCheckInfo(
                        context,
                        exerciseById(todayExercises.first.exerciseId),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('ابدأ تمرين اليوم'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'الأسبوع الحالي',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenPlan,
                      child: const Text('عرض الخطة'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(7, (day) {
                    final active = controller.plan.days.containsKey(day);
                    final isToday = day == today;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: day == 6 ? 0 : 5,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: onOpenPlan,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? CaliformPalette.blue
                                  : active
                                  ? CaliformPalette.bluePale
                                  : CaliformPalette.paper,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: isToday
                                    ? CaliformPalette.blue
                                    : CaliformPalette.line,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  weekdayShort[day],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: isToday
                                        ? Colors.white
                                        : CaliformPalette.ink,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Icon(
                                  active ? Icons.fitness_center : Icons.remove,
                                  size: 14,
                                  color: isToday
                                      ? Colors.white
                                      : active
                                      ? CaliformPalette.blue
                                      : CaliformPalette.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 11),
                Text(
                  '${sortedDays.length} أيام تدريب • حوالي $weeklyMinutes دقيقة أسبوعياً',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: CaliformPalette.blue,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.edit_calendar_outlined,
                color: Colors.white,
                size: 25,
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خطة على مقاس أسبوعك',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'اختار أيامك والتمارين والمجموعات بنفسك.',
                      style: TextStyle(
                        color: Color(0xFFDCE5EA),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              IconButton.filledTonal(
                onPressed: onOpenBuilder,
                tooltip: 'منشئ الخطة',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: CaliformPalette.blue,
                ),
                icon: const Icon(Icons.arrow_back),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static void _showCheckInfo(BuildContext context, Exercise? exercise) {
    if (exercise == null) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('فحص ${exercise.nameAr}'),
        content: Text(
          exercise.cameraSupported
              ? 'شاشة الكاميرا وتحليل الوضعية ضمن المرحلة التالية. نجهّز حالياً تسجيل الدخول والخطط والمكتبة.'
              : 'هذا التمرين موجود في المكتبة، لكن فحص الكاميرا له سيضاف بعد اختبار دقة الحركات الأساسية.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.controller});
  final CaliformController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: CaliformPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CaliformPalette.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: controller.formScore / 100,
                  backgroundColor: CaliformPalette.line,
                  color: CaliformPalette.blue,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '${controller.formScore}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: CaliformPalette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'درجة أدائك',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 3),
                const Text(
                  'هدفنا حركة ثابتة وآمنة قبل زيادة التكرارات.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _MiniStat(
                      value: '${controller.correctReps}',
                      label: 'تكرار مسجل',
                    ),
                    const SizedBox(width: 18),
                    _MiniStat(
                      value: '${controller.plan.days.length}',
                      label: 'أيام بالأسبوع',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 15,
          color: CaliformPalette.blue,
        ),
      ),
      Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          color: CaliformPalette.muted,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.entry, required this.onCheck});
  final ExerciseEntry entry;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final exercise = exerciseById(entry.exerciseId);
    if (exercise == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 13, 10),
        decoration: BoxDecoration(
          color: CaliformPalette.paper,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.fitness_center,
              size: 16,
              color: CaliformPalette.blue,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                exercise.nameAr,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '${entry.sets} × ${entry.value} ${unitLabel(exercise)}',
              style: const TextStyle(
                fontSize: 12,
                color: CaliformPalette.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (exercise.cameraSupported) ...[
              const SizedBox(width: 7),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onCheck,
                tooltip: 'فحص الكاميرا قيد البناء',
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  color: CaliformPalette.blue,
                  size: 18,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onOpenBuilder});
  final VoidCallback onOpenBuilder;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: CaliformPalette.paper,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.self_improvement_outlined,
          size: 28,
          color: CaliformPalette.muted,
        ),
        const SizedBox(height: 6),
        const Text(
          'يوم استشفاء — ممتاز، الراحة جزء من الخطة.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: CaliformPalette.muted,
          ),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: onOpenBuilder,
          icon: const Icon(Icons.add),
          label: const Text('أضف تمارين لهذا اليوم'),
        ),
      ],
    ),
  );
}
