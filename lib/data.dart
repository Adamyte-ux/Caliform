/// Core data models and static content for the Caliform calisthenics coach.
///
/// This file intentionally has no Flutter or external-package dependencies.
library;

class Exercise {
  final String id;
  final String nameAr;
  final String nameEn;
  final List<String> muscles;
  final String difficulty;
  final String equipment;
  final bool usesSeconds;
  final int defaultSets;
  final int defaultValue;
  final bool cameraSupported;
  final String commonMistake;

  const Exercise({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.muscles,
    required this.difficulty,
    required this.equipment,
    required this.usesSeconds,
    required this.defaultSets,
    required this.defaultValue,
    required this.cameraSupported,
    required this.commonMistake,
  });
}

class ExerciseEntry {
  final String exerciseId;
  final int sets;
  final int value;
  final String note;

  const ExerciseEntry({
    required this.exerciseId,
    required this.sets,
    required this.value,
    this.note = '',
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'exerciseId': exerciseId,
    'sets': sets,
    'value': value,
    'note': note,
  };

  factory ExerciseEntry.fromJson(dynamic json) {
    if (json is! Map) {
      return const ExerciseEntry(exerciseId: '', sets: 0, value: 0);
    }
    return ExerciseEntry(
      exerciseId: _asString(json['exerciseId']),
      sets: _asInt(json['sets']),
      value: _asInt(json['value']),
      note: _asString(json['note']),
    );
  }

  ExerciseEntry copyWith({int? sets, int? value, String? note}) =>
      ExerciseEntry(
        exerciseId: exerciseId,
        sets: sets ?? this.sets,
        value: value ?? this.value,
        note: note ?? this.note,
      );
}

class TrainingPlan {
  final String name;
  final String goal;
  final Map<int, List<ExerciseEntry>> days;

  const TrainingPlan({
    required this.name,
    required this.goal,
    required this.days,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'goal': goal,
    'days': <String, dynamic>{
      for (final entry in days.entries)
        entry.key.toString(): entry.value.map((item) => item.toJson()).toList(),
    },
  };

  factory TrainingPlan.fromJson(dynamic json) {
    if (json is! Map) {
      return const TrainingPlan(
        name: '',
        goal: '',
        days: <int, List<ExerciseEntry>>{},
      );
    }

    final parsedDays = <int, List<ExerciseEntry>>{};
    final rawDays = json['days'];
    if (rawDays is Map) {
      rawDays.forEach((dynamic rawKey, dynamic rawValue) {
        final day = _asInt(rawKey, fallback: -1);
        if (day < 0 || day > 6) return;
        final entries = <ExerciseEntry>[];
        if (rawValue is List) {
          for (final item in rawValue) {
            final entry = ExerciseEntry.fromJson(item);
            if (entry.exerciseId.isNotEmpty) entries.add(entry);
          }
        }
        parsedDays[day] = entries;
      });
    }

    return TrainingPlan(
      name: _asString(json['name']),
      goal: _asString(json['goal']),
      days: parsedDays,
    );
  }

  TrainingPlan copyWith({
    String? name,
    String? goal,
    Map<int, List<ExerciseEntry>>? days,
  }) => TrainingPlan(
    name: name ?? this.name,
    goal: goal ?? this.goal,
    days: days ?? this.days,
  );
}

String _asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

const String difficultyBeginner = 'مبتدئ';
const String difficultyIntermediate = 'متوسط';
const String difficultyAdvanced = 'متقدم';

/// Weekday indexes are Saturday (0) through Friday (6).
const List<String> weekdays = <String>[
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

const List<String> weekdayShort = <String>[
  'سبت',
  'أحد',
  'اثن',
  'ثلا',
  'أرب',
  'خمي',
  'جمع',
];

const String goalStrength = 'القوة';
const String goalMuscle = 'بناء العضلات';
const String goalFitness = 'اللياقة العامة';
const String goalFlexibility = 'المرونة';
const String goalWeightLoss = 'خسارة الوزن';

const List<Map<String, String>> goals = <Map<String, String>>[
  <String, String>{'id': 'strength', 'label': goalStrength},
  <String, String>{'id': 'muscle', 'label': goalMuscle},
  <String, String>{'id': 'fitness', 'label': goalFitness},
  <String, String>{'id': 'flexibility', 'label': goalFlexibility},
  <String, String>{'id': 'weight_loss', 'label': goalWeightLoss},
];

const List<Exercise> exercises = <Exercise>[
  Exercise(
    id: 'pushup',
    nameAr: 'ضغط',
    nameEn: 'Push-up',
    muscles: <String>['الصدر', 'الكتف', 'الترايسبس'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 10,
    cameraSupported: true,
    commonMistake: 'هبوط الحوض أو فتح المرفقين بعيداً عن الجسم',
  ),
  Exercise(
    id: 'incline_pushup',
    nameAr: 'ضغط مائل',
    nameEn: 'Incline Push-up',
    muscles: <String>['الصدر', 'الكتف', 'الترايسبس'],
    difficulty: difficultyBeginner,
    equipment: 'سطح مرتفع',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 12,
    cameraSupported: false,
    commonMistake: 'عدم إبقاء الجسم في خط مستقيم',
  ),
  Exercise(
    id: 'diamond_pushup',
    nameAr: 'ضغط ماسي',
    nameEn: 'Diamond Push-up',
    muscles: <String>['الترايسبس', 'الصدر'],
    difficulty: difficultyAdvanced,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 8,
    cameraSupported: false,
    commonMistake: 'توسيع المرفقين بدلاً من إبقائهما قريبين',
  ),
  Exercise(
    id: 'squat',
    nameAr: 'سكوات',
    nameEn: 'Squat',
    muscles: <String>['الفخذان', 'الأرداف'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 15,
    cameraSupported: true,
    commonMistake: 'دخول الركبتين إلى الداخل أو رفع الكعبين',
  ),
  Exercise(
    id: 'lunge',
    nameAr: 'اندفاع أمامي',
    nameEn: 'Lunge',
    muscles: <String>['الفخذان', 'الأرداف'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 10,
    cameraSupported: false,
    commonMistake: 'ميل الجذع للأمام أكثر من اللازم',
  ),
  Exercise(
    id: 'plank',
    nameAr: 'بلانك',
    nameEn: 'Plank',
    muscles: <String>['البطن', 'أسفل الظهر'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 30,
    cameraSupported: true,
    commonMistake: 'رفع الحوض أو ترك أسفل الظهر يهبط',
  ),
  Exercise(
    id: 'side_plank',
    nameAr: 'بلانك جانبي',
    nameEn: 'Side Plank',
    muscles: <String>['العضلات الجانبية', 'الكتف'],
    difficulty: difficultyIntermediate,
    equipment: 'بدون معدات',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 20,
    cameraSupported: false,
    commonMistake: 'إسقاط الورك نحو الأرض',
  ),
  Exercise(
    id: 'pullup',
    nameAr: 'سحب علوي',
    nameEn: 'Pull-up',
    muscles: <String>['الظهر', 'البايسبس'],
    difficulty: difficultyAdvanced,
    equipment: 'عقلة',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 5,
    cameraSupported: false,
    commonMistake: 'التأرجح واستخدام الدفع من الساقين',
  ),
  Exercise(
    id: 'dips',
    nameAr: 'متوازي',
    nameEn: 'Dips',
    muscles: <String>['الصدر', 'الترايسبس', 'الكتف'],
    difficulty: difficultyIntermediate,
    equipment: 'متوازي',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 8,
    cameraSupported: false,
    commonMistake: 'خفض الكتفين للأمام وفقدان التحكم',
  ),
  Exercise(
    id: 'burpee',
    nameAr: 'بيربي',
    nameEn: 'Burpee',
    muscles: <String>['الجسم الكامل', 'القلب'],
    difficulty: difficultyIntermediate,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 10,
    cameraSupported: false,
    commonMistake: 'تقويس الظهر أثناء وضعية الضغط',
  ),
  Exercise(
    id: 'glute_bridge',
    nameAr: 'جسر الأرداف',
    nameEn: 'Glute Bridge',
    muscles: <String>['الأرداف', 'أوتار الركبة'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 15,
    cameraSupported: false,
    commonMistake: 'رفع الظهر بدلاً من عصر الأرداف',
  ),
  Exercise(
    id: 'calf_raise',
    nameAr: 'رفع الساق',
    nameEn: 'Calf Raise',
    muscles: <String>['السمانة'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 20,
    cameraSupported: false,
    commonMistake: 'أداء الحركة بسرعة ومن دون مدى كامل',
  ),
  Exercise(
    id: 'superman',
    nameAr: 'سوبرمان',
    nameEn: 'Superman',
    muscles: <String>['أسفل الظهر', 'الأرداف'],
    difficulty: difficultyBeginner,
    equipment: 'بدون معدات',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 20,
    cameraSupported: false,
    commonMistake: 'المبالغة في تقويس الرقبة',
  ),
  Exercise(
    id: 'hollow_body',
    nameAr: 'هولو بودي',
    nameEn: 'Hollow Body Hold',
    muscles: <String>['البطن'],
    difficulty: difficultyIntermediate,
    equipment: 'بدون معدات',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 20,
    cameraSupported: false,
    commonMistake: 'انفصال أسفل الظهر عن الأرض',
  ),
  Exercise(
    id: 'wall_sit',
    nameAr: 'جلوس الحائط',
    nameEn: 'Wall Sit',
    muscles: <String>['الفخذان', 'الأرداف'],
    difficulty: difficultyBeginner,
    equipment: 'حائط',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 30,
    cameraSupported: false,
    commonMistake: 'رفع الوركين فوق مستوى الركبتين',
  ),
  Exercise(
    id: 'handstand',
    nameAr: 'وقوف على اليدين',
    nameEn: 'Handstand',
    muscles: <String>['الكتف', 'الذراعان', 'البطن'],
    difficulty: difficultyAdvanced,
    equipment: 'حائط اختياري',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 20,
    cameraSupported: false,
    commonMistake: 'تقويس الظهر وفقدان شد البطن',
  ),
  Exercise(
    id: 'mountain_climber',
    nameAr: 'تسلق الجبل',
    nameEn: 'Mountain Climber',
    muscles: <String>['البطن', 'الكتف', 'القلب'],
    difficulty: difficultyIntermediate,
    equipment: 'بدون معدات',
    usesSeconds: true,
    defaultSets: 3,
    defaultValue: 30,
    cameraSupported: false,
    commonMistake: 'رفع الحوض أو تحريك الكتفين بعيداً عن اليدين',
  ),
  Exercise(
    id: 'pike_pushup',
    nameAr: 'ضغط بايك',
    nameEn: 'Pike Push-up',
    muscles: <String>['الكتف', 'الترايسبس'],
    difficulty: difficultyIntermediate,
    equipment: 'بدون معدات',
    usesSeconds: false,
    defaultSets: 3,
    defaultValue: 8,
    cameraSupported: false,
    commonMistake: 'تحويل الحركة إلى ضغط عادي بدلاً من دفع الكتفين',
  ),
];

Exercise? exerciseById(String id) {
  for (final exercise in exercises) {
    if (exercise.id == id) return exercise;
  }
  return null;
}

String unitLabel(Exercise exercise) => exercise.usesSeconds ? 'ثانية' : 'تكرار';

ExerciseEntry _entry(String id, {int? sets, int? value, String note = ''}) {
  final exercise = exerciseById(id);
  return ExerciseEntry(
    exerciseId: id,
    sets: sets ?? exercise?.defaultSets ?? 3,
    value: value ?? exercise?.defaultValue ?? 10,
    note: note,
  );
}

final TrainingPlan starterPlan = TrainingPlan(
  name: 'خطة البداية',
  goal: goalFitness,
  days: <int, List<ExerciseEntry>>{
    0: <ExerciseEntry>[_entry('pushup'), _entry('squat'), _entry('plank')],
    2: <ExerciseEntry>[
      _entry('incline_pushup'),
      _entry('lunge'),
      _entry('side_plank'),
    ],
    4: <ExerciseEntry>[
      _entry('pushup'),
      _entry('glute_bridge'),
      _entry('mountain_climber'),
    ],
  },
);

final TrainingPlan fullbody3Days = TrainingPlan(
  name: 'الجسم الكامل - 3 أيام',
  goal: goalFitness,
  days: <int, List<ExerciseEntry>>{
    0: <ExerciseEntry>[
      _entry('pushup'),
      _entry('squat'),
      _entry('plank'),
      _entry('glute_bridge'),
    ],
    2: <ExerciseEntry>[
      _entry('incline_pushup'),
      _entry('lunge'),
      _entry('side_plank'),
      _entry('calf_raise'),
    ],
    4: <ExerciseEntry>[
      _entry('diamond_pushup'),
      _entry('wall_sit'),
      _entry('superman'),
      _entry('mountain_climber'),
    ],
  },
);

final TrainingPlan ppl4Days = TrainingPlan(
  name: 'دفع وسحب وأرجل - 4 أيام',
  goal: goalStrength,
  days: <int, List<ExerciseEntry>>{
    0: <ExerciseEntry>[
      _entry('pushup'),
      _entry('diamond_pushup'),
      _entry('dips'),
      _entry('pike_pushup'),
    ],
    1: <ExerciseEntry>[
      _entry('pullup'),
      _entry('superman'),
      _entry('side_plank'),
      _entry('hollow_body'),
    ],
    3: <ExerciseEntry>[
      _entry('squat'),
      _entry('lunge'),
      _entry('glute_bridge'),
      _entry('calf_raise'),
    ],
    5: <ExerciseEntry>[
      _entry('handstand'),
      _entry('pushup'),
      _entry('plank'),
      _entry('mountain_climber'),
    ],
  },
);

final TrainingPlan upperLower4Days = TrainingPlan(
  name: 'علوي وسفلي - 4 أيام',
  goal: goalMuscle,
  days: <int, List<ExerciseEntry>>{
    0: <ExerciseEntry>[
      _entry('pushup'),
      _entry('pullup'),
      _entry('dips'),
      _entry('plank'),
    ],
    1: <ExerciseEntry>[
      _entry('squat'),
      _entry('lunge'),
      _entry('glute_bridge'),
      _entry('calf_raise'),
    ],
    3: <ExerciseEntry>[
      _entry('diamond_pushup'),
      _entry('pike_pushup'),
      _entry('side_plank'),
      _entry('hollow_body'),
    ],
    5: <ExerciseEntry>[
      _entry('wall_sit'),
      _entry('superman'),
      _entry('mountain_climber'),
      _entry('squat'),
    ],
  },
);

/// Aliases that make template selection convenient for callers.
final TrainingPlan fullbody = fullbody3Days;
final TrainingPlan ppl = ppl4Days;
final TrainingPlan upperlower = upperLower4Days;
