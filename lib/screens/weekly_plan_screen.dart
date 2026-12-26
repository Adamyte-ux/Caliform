import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data.dart';
import '../theme.dart';

class WeeklyPlanScreen extends StatefulWidget {
  const WeeklyPlanScreen({
    super.key,
    required this.controller,
    required this.onEditPlan,
  });

  final CaliformController controller;
  final VoidCallback onEditPlan;

  @override
  State<WeeklyPlanScreen> createState() => _WeeklyPlanScreenState();
}

class _WeeklyPlanScreenState extends State<WeeklyPlanScreen> {
  int _selectedDay = (DateTime.now().weekday + 1) % 7;

  @override
  Widget build(BuildContext context) {
    final plan = widget.controller.plan;
    final entries = plan.days[_selectedDay] ?? const <ExerciseEntry>[];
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
                    plan.name,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${plan.days.length} أيام تدريب • ${plan.goal}',
                    style: const TextStyle(
                      color: CaliformPalette.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: widget.onEditPlan,
              tooltip: 'تعديل الخطة',
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        const SizedBox(height: 17),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: List.generate(7, (day) {
                final selected = day == _selectedDay;
                final active = plan.days.containsKey(day);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: day == 6 ? 0 : 4),
                    child: InkWell(
                      onTap: () => setState(() => _selectedDay = day),
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 1,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? CaliformPalette.blue
                              : active
                              ? CaliformPalette.bluePale
                              : CaliformPalette.paper,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Column(
                          children: [
                            Text(
                              weekdayShort[day],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: selected
                                    ? Colors.white
                                    : CaliformPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Icon(
                              active
                                  ? Icons.fitness_center
                                  : Icons.bedtime_outlined,
                              size: 15,
                              color: selected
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
          ),
        ),
        const SizedBox(height: 13),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weekdays[_selectedDay],
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  entries.isEmpty
                      ? 'راحة واستشفاء'
                      : '${entries.length} تمارين • حوالي ${entries.length * 8} دقيقة',
                  style: const TextStyle(
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 13),
                if (entries.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 27,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: CaliformPalette.paper,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.self_improvement_outlined,
                          size: 32,
                          color: CaliformPalette.muted,
                        ),
                        SizedBox(height: 9),
                        Text(
                          'هذا اليوم للراحة. جسمك يتطور أثناء الاستشفاء أيضاً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: CaliformPalette.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(entries.length, (index) {
                    final entry = entries[index];
                    final exercise = exerciseById(entry.exerciseId);
                    if (exercise == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: CaliformPalette.paper,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 31,
                              height: 31,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: CaliformPalette.bluePale,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: CaliformPalette.blue,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exercise.nameAr,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    exercise.muscles.join(' • '),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: CaliformPalette.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${entry.sets} × ${entry.value}\n${unitLabel(exercise)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onEditPlan,
                    icon: const Icon(Icons.tune),
                    label: const Text('تعديل الأيام والتمارين'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
