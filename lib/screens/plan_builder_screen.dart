import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data.dart';
import '../theme.dart';

class PlanBuilderScreen extends StatefulWidget {
  const PlanBuilderScreen({super.key, required this.controller});

  final CaliformController controller;

  @override
  State<PlanBuilderScreen> createState() => _PlanBuilderScreenState();
}

class _PlanBuilderScreenState extends State<PlanBuilderScreen> {
  late final TextEditingController _nameController;
  int _activeDay = 0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.controller.plan.name);
    _activeDay = widget.controller.plan.days.keys.isEmpty
        ? 0
        : widget.controller.plan.days.keys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (!controller.canBuildPlan) return _UpgradeGate(controller: controller);

    final plan = controller.plan;
    final dayKeys = plan.days.keys.toList()..sort();
    if (dayKeys.isNotEmpty && !dayKeys.contains(_activeDay)) {
      _activeDay = dayKeys.first;
    }
    final entries = plan.days[_activeDay] ?? const <ExerciseEntry>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'خطتك، على طريقتك',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'اختار أيامك وضيف تمارينك وعدّل الجرعة.',
                    style: TextStyle(
                      color: CaliformPalette.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _PlanTierBadge(tier: controller.tier),
          ],
        ),
        const SizedBox(height: 15),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel(number: '01', title: 'سمّي خطتك'),
                const SizedBox(height: 10),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'مثال: خطة قوة 3 أيام',
                  ),
                  onChanged: (value) =>
                      controller.setPlan(plan.copyWith(name: value)),
                ),
                const SizedBox(height: 15),
                const _SectionLabel(number: '02', title: 'حدد هدفك'),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: goals.map((goal) {
                    final selected = plan.goal == goal['label'];
                    return ChoiceChip(
                      label: Text(goal['label'] ?? ''),
                      selected: selected,
                      onSelected: (_) => controller.setPlan(
                        plan.copyWith(goal: goal['label'] ?? goalFitness),
                      ),
                      selectedColor: CaliformPalette.bluePale,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? CaliformPalette.blue
                            : CaliformPalette.ink,
                      ),
                      side: BorderSide(
                        color: selected
                            ? CaliformPalette.blue.withValues(alpha: 0.35)
                            : CaliformPalette.line,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: _SectionLabel(
                        number: '03',
                        title: 'اختار أيام التدريب',
                      ),
                    ),
                    _CountBadge(count: plan.days.length),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'اختار من يومين إلى 6 أيام. الأيام الفعّالة تظهر في تقويم خطتك.',
                  style: TextStyle(
                    color: CaliformPalette.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: List.generate(7, (day) {
                    final selected = plan.days.containsKey(day);
                    return FilterChip(
                      label: Text(weekdayShort[day]),
                      selected: selected,
                      onSelected: (_) => _toggleDay(day),
                      selectedColor: CaliformPalette.blue,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: selected ? Colors.white : CaliformPalette.ink,
                      ),
                      side: BorderSide(
                        color: selected
                            ? CaliformPalette.blue
                            : CaliformPalette.line,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_outlined,
                      size: 16,
                      color: CaliformPalette.clay,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'ابدأ بقالب جاهز، وعدّله براحتك:',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TemplateChip(
                        label: 'جسم كامل · 3 أيام',
                        onTap: () => _useTemplate(fullbody3Days),
                      ),
                      const SizedBox(width: 7),
                      _TemplateChip(
                        label: 'دفع/سحب/أرجل · 4 أيام',
                        onTap: () => _useTemplate(ppl4Days),
                      ),
                      const SizedBox(width: 7),
                      _TemplateChip(
                        label: 'علوي/سفلي · 4 أيام',
                        onTap: () => _useTemplate(upperLower4Days),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: _SectionLabel(
                        number: '04',
                        title: 'تمارين كل يوم',
                      ),
                    ),
                    Text(
                      '${entries.length} تمارين',
                      style: const TextStyle(
                        color: CaliformPalette.muted,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (dayKeys.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: dayKeys.map((day) {
                        final selected = day == _activeDay;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 7),
                          child: ChoiceChip(
                            label: Text(weekdayShort[day]),
                            selected: selected,
                            onSelected: (_) => setState(() => _activeDay = day),
                            selectedColor: CaliformPalette.bluePale,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: selected
                                  ? CaliformPalette.blue
                                  : CaliformPalette.ink,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? CaliformPalette.blue.withValues(alpha: 0.35)
                                  : CaliformPalette.line,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                if (entries.isEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 9),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CaliformPalette.paper,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'ما في تمارين بهذا اليوم بعد. أضف أول تمرين من الزر تحت.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: CaliformPalette.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  ...List.generate(
                    entries.length,
                    (index) => _EditableEntryCard(
                      key: ValueKey('${entries[index].exerciseId}-$index'),
                      entry: entries[index],
                      index: index,
                      total: entries.length,
                      onChange: (sets, value, note) =>
                          controller.updateExercise(
                            _activeDay,
                            index,
                            sets: sets,
                            value: value,
                            note: note,
                          ),
                      onMove: (direction) =>
                          controller.moveExercise(_activeDay, index, direction),
                      onRemove: () =>
                          controller.removeExercise(_activeDay, index),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: dayKeys.isEmpty
                        ? null
                        : () => _showExercisePicker(context),
                    icon: const Icon(Icons.add),
                    label: Text(
                      dayKeys.isEmpty
                          ? 'اختار يومين تدريب أولاً'
                          : 'أضف تمريناً ليوم ${weekdayShort[_activeDay]}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E6DE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.save_outlined, size: 18, color: CaliformPalette.blue),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'تعديلاتك تنحفظ تلقائياً على هذا الجهاز. المزامنة بين الأجهزة وربط الاشتراكات الفعلية نضيفها لاحقاً.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _toggleDay(int day) async {
    final plan = widget.controller.plan;
    final active = plan.days.containsKey(day);
    if (active && plan.days.length <= 2) {
      _message('خلي على الأقل يومين تدريب بالأسبوع.');
      return;
    }
    if (!active && plan.days.length >= 6) {
      _message('اختار 6 أيام كحد أقصى وخلي يوم راحة واحد.');
      return;
    }
    await widget.controller.toggleDay(day);
    if (!active) setState(() => _activeDay = day);
  }

  Future<void> _useTemplate(TrainingPlan template) async {
    await widget.controller.replacePlan(template);
    _nameController.text = template.name;
    setState(
      () => _activeDay = template.days.keys.isEmpty
          ? 0
          : template.days.keys.first,
    );
    _message('تم تطبيق القالب. عدّله ليناسب مستواك ووقتك.');
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _showExercisePicker(BuildContext context) async {
    final exercise = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CaliformPalette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => const _ExercisePickerSheet(),
    );
    if (exercise != null) {
      await widget.controller.addExercise(_activeDay, exercise.id);
      if (mounted) {
        _message('أُضيف ${exercise.nameAr} إلى ${weekdays[_activeDay]}.');
      }
    }
  }
}

class _UpgradeGate extends StatelessWidget {
  const _UpgradeGate({required this.controller});
  final CaliformController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
            child: Column(
              children: [
                Container(
                  width: 57,
                  height: 57,
                  decoration: BoxDecoration(
                    color: CaliformPalette.clayPale,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.edit_calendar_outlined,
                    color: CaliformPalette.clay,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'منشئ الخطة ضمن Pro',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'اختار أيام التمرين، أضف حركاتك من المكتبة، وحدد المجموعات والتكرارات لكل يوم.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CaliformPalette.muted,
                    fontWeight: FontWeight.w600,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 17),
                const _GateFeature(
                  icon: Icons.calendar_today_outlined,
                  text: 'من يومين إلى 6 أيام بالأسبوع',
                ),
                const _GateFeature(
                  icon: Icons.add_circle_outline,
                  text: 'أضف تمارينك ورتّبها لكل يوم',
                ),
                const _GateFeature(
                  icon: Icons.tune,
                  text: 'عدّل المجموعات والتكرارات والملاحظات',
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => controller.setTier('pro'),
                    icon: const Icon(Icons.bolt),
                    label: const Text('تجربة Pro — \$20 / شهر'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => controller.setTier('ultra'),
                    icon: const Icon(Icons.workspace_premium_outlined),
                    label: const Text('تجربة Ultra — \$40 / شهر'),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'تفعيل تجريبي فقط — لا يوجد دفع فعلي في هذه النسخة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CaliformPalette.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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

class _GateFeature extends StatelessWidget {
  const _GateFeature({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Icon(icon, size: 17, color: CaliformPalette.blue),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        number,
        style: const TextStyle(
          fontSize: 11,
          color: CaliformPalette.clay,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
      const SizedBox(width: 8),
      Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
      ),
    ],
  );
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: CaliformPalette.bluePale,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      '$count أيام',
      style: const TextStyle(
        color: CaliformPalette.blue,
        fontWeight: FontWeight.w900,
        fontSize: 12,
      ),
    ),
  );
}

class _TemplateChip extends StatelessWidget {
  const _TemplateChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
    onPressed: onTap,
    avatar: const Icon(
      Icons.auto_awesome_outlined,
      size: 15,
      color: CaliformPalette.clay,
    ),
    label: Text(label),
    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
    side: const BorderSide(color: CaliformPalette.line),
    backgroundColor: CaliformPalette.card,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );
}

class _EditableEntryCard extends StatelessWidget {
  const _EditableEntryCard({
    super.key,
    required this.entry,
    required this.index,
    required this.total,
    required this.onChange,
    required this.onMove,
    required this.onRemove,
  });

  final ExerciseEntry entry;
  final int index;
  final int total;
  final void Function(int? sets, int? value, String? note) onChange;
  final ValueChanged<int> onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final exercise = exerciseById(entry.exerciseId);
    if (exercise == null) return const SizedBox.shrink();
    final step = exercise.usesSeconds ? 5 : 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CaliformPalette.paper,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (exercise.cameraSupported) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.camera_alt_outlined,
                            size: 14,
                            color: CaliformPalette.cameraCyan,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      exercise.muscles.join(' • '),
                      style: const TextStyle(
                        fontSize: 10,
                        color: CaliformPalette.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'نقل لأعلى',
                onPressed: index == 0 ? null : () => onMove(-1),
                icon: const Icon(Icons.keyboard_arrow_up, size: 20),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'نقل لأسفل',
                onPressed: index == total - 1 ? null : () => onMove(1),
                icon: const Icon(Icons.keyboard_arrow_down, size: 20),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'حذف',
                onPressed: onRemove,
                color: CaliformPalette.danger,
                icon: const Icon(Icons.delete_outline, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: 'مجموعات',
                  value: entry.sets,
                  min: 1,
                  max: 10,
                  onChanged: (value) => onChange(value, null, null),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stepper(
                  label: exercise.usesSeconds ? 'ثوانٍ' : 'تكرارات',
                  value: entry.value,
                  min: step,
                  max: exercise.usesSeconds ? 300 : 100,
                  step: step,
                  onChanged: (value) => onChange(null, value, null),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextFormField(
            initialValue: entry.note,
            onChanged: (value) => onChange(null, null, value),
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'ملاحظة اختيارية',
              prefixIcon: Icon(Icons.sticky_note_2_outlined, size: 17),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            ),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.step = 1,
    required this.onChanged,
  });
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: CaliformPalette.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: CaliformPalette.line),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: CaliformPalette.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          onPressed: value <= min ? null : () => onChanged(value - step),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 29, height: 30),
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.remove, size: 16),
        ),
        Text(
          '$value',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
        ),
        IconButton(
          onPressed: value >= max ? null : () => onChanged(value + step),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 29, height: 30),
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.add, size: 16),
        ),
      ],
    ),
  );
}

class _ExercisePickerSheet extends StatefulWidget {
  const _ExercisePickerSheet();

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matches = exercises.where((exercise) {
      final query = _query.trim().toLowerCase();
      return query.isEmpty ||
          exercise.nameAr.contains(query) ||
          exercise.nameEn.toLowerCase().contains(query) ||
          exercise.muscles.any((muscle) => muscle.contains(query));
    }).toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          15,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 14,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.78,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'اختار تمريناً',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'اسم التمرين أو العضلة',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: matches.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final exercise = matches[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: CircleAvatar(
                        backgroundColor: CaliformPalette.bluePale,
                        child: Icon(
                          Icons.fitness_center,
                          color: CaliformPalette.blue,
                          size: 19,
                        ),
                      ),
                      title: Text(
                        exercise.nameAr,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${exercise.muscles.join('، ')} • ${exercise.defaultSets} × ${exercise.defaultValue} ${unitLabel(exercise)}',
                      ),
                      trailing: Icon(
                        exercise.cameraSupported
                            ? Icons.camera_alt_outlined
                            : Icons.add_circle_outline,
                        color: exercise.cameraSupported
                            ? CaliformPalette.cameraCyan
                            : CaliformPalette.blue,
                      ),
                      onTap: () => Navigator.pop(context, exercise),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanTierBadge extends StatelessWidget {
  const _PlanTierBadge({required this.tier});
  final String tier;

  @override
  Widget build(BuildContext context) {
    final label = tier == 'ultra'
        ? 'ULTRA'
        : tier == 'pro'
        ? 'PRO'
        : 'FREE';
    final color = tier == 'ultra'
        ? const Color(0xFF8A6419)
        : tier == 'pro'
        ? CaliformPalette.clay
        : CaliformPalette.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: tier == 'ultra'
            ? const Color(0xFFF6ECCF)
            : tier == 'pro'
            ? CaliformPalette.clayPale
            : const Color(0xFFE9E5DA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
