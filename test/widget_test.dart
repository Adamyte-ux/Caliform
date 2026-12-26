// Caliform smoke test for the pure Dart data layer.
//
// This intentionally avoids pumping the full app because `main()` initializes
// Supabase. The test verifies that the starter plan can be serialized for
// cloud persistence through `TrainingPlan.toJson()` / `fromJson()`.

import 'package:caliform/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starter plan round-trips through JSON serialization', () {
    final restored = TrainingPlan.fromJson(starterPlan.toJson());

    expect(restored.name, starterPlan.name);
    expect(restored.goal, starterPlan.goal);
    expect(restored.days.keys.toSet(), starterPlan.days.keys.toSet());
    expect(restored.days[0]?.first.exerciseId, 'pushup');
  });
}
