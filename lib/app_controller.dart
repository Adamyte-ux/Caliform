import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';

class CaliformController extends ChangeNotifier {
  CaliformController(this._client) {
    _authSubscription = _client.auth.onAuthStateChange.listen(
      (state) {
        final session = state.session;
        if (session == null) {
          if (!_isDemo && _userId != null) _clearSignedInState();
          return;
        }
        if (!_isDemo && session.user.id != _userId) {
          unawaited(_syncAuthenticatedUser(session.user));
        }
      },
      onError: (Object _) {
        lastSyncError = 'تعذّر متابعة جلسة الحساب حالياً.';
        notifyListeners();
      },
    );
  }

  static const _demoPlanKey = 'caliform.demo.plan.v1';
  static const _userPlanKeyPrefix = 'caliform.plan.v1.';

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _authSubscription;

  String? _userId;
  String? _cloudPlanId;
  String? _loadedUserId;
  String? _syncingUserId;
  Future<void>? _syncInFlight;
  bool _isDemo = false;
  bool isLoading = true;

  String? userName;
  String? userEmail;
  String tier = 'free';
  TrainingPlan plan = starterPlan;
  int streak = 12;
  int correctReps = 1240;
  int formScore = 92;
  String? lastSyncError;

  bool get isSignedIn => _userId != null || _isDemo;
  bool get isDemo => _isDemo;
  bool get hasCloudAccount => _userId != null && !_isDemo;
  bool get canBuildPlan => _isDemo && (tier == 'pro' || tier == 'ultra');

  String get planSyncDescription {
    if (_isDemo) return 'الخطة محفوظة محلياً في وضع التجربة فقط.';
    if (!hasCloudAccount) return 'سجّل الدخول لحفظ خطتك على السحابة.';
    return lastSyncError ?? 'الخطة مرتبطة بحسابك وتتم مزامنتها مع Supabase.';
  }

  Future<void> load() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) {
        _clearSignedInState(notify: false);
      } else {
        await _syncAuthenticatedUser(session.user);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user ?? _client.auth.currentUser;
    if (user != null) await _syncAuthenticatedUser(user);
  }

  /// Returns true when Supabase immediately issued a session. If email
  /// confirmation is enabled, false means the user should check their inbox.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final displayName = name.trim();
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{'display_name': displayName},
    );
    final user = response.user;
    if (response.session != null && user != null) {
      await _syncAuthenticatedUser(user);
      return true;
    }
    return false;
  }

  /// Starts Google sign-in through Supabase Auth.
  ///
  /// Returns true when the OAuth browser was launched. The actual session
  /// arrives through [Supabase.instance.client.auth.onAuthStateChange] after
  /// Google redirects back to the app deep link (`com.caliform.app://...`).
  Future<bool> signInWithGoogle() async {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'com.caliform.app://login-callback/',
    );
  }

  Future<void> signInDemo({String asTier = 'pro'}) async {
    if (_client.auth.currentSession != null) {
      await _client.auth.signOut();
    }
    _clearSignedInState(notify: false);
    _isDemo = true;
    userName = 'آدم';
    userEmail = 'demo@caliform.local';
    tier = asTier == 'ultra' ? 'ultra' : 'pro';
    plan = await _readPlanCache(_demoPlanKey) ?? starterPlan;
    notifyListeners();
  }

  Future<void> signOut() async {
    if (!_isDemo) await _client.auth.signOut();
    _clearSignedInState();
  }

  Future<void> setTier(String value) async {
    if (!_isDemo || !<String>{'free', 'pro', 'ultra'}.contains(value)) return;
    tier = value;
    notifyListeners();
  }

  Future<void> setPlan(TrainingPlan value) async {
    plan = value;
    notifyListeners();

    if (_isDemo) {
      await _writePlanCache(_demoPlanKey, value);
      return;
    }
    final userId = _userId;
    if (userId == null) return;

    await _writePlanCache(_userPlanCacheKey(userId), value);
    await _savePlanToCloud(userId);
    notifyListeners();
  }

  Future<void> toggleDay(int day) async {
    final days = Map<int, List<ExerciseEntry>>.from(plan.days);
    if (days.containsKey(day)) {
      days.remove(day);
    } else {
      days[day] = <ExerciseEntry>[];
    }
    await setPlan(plan.copyWith(days: days));
  }

  Future<void> addExercise(int day, String exerciseId) async {
    final exercise = exerciseById(exerciseId);
    if (exercise == null) return;
    final days = Map<int, List<ExerciseEntry>>.from(plan.days);
    final entries = List<ExerciseEntry>.from(days[day] ?? <ExerciseEntry>[]);
    entries.add(
      ExerciseEntry(
        exerciseId: exercise.id,
        sets: exercise.defaultSets,
        value: exercise.defaultValue,
      ),
    );
    days[day] = entries;
    await setPlan(plan.copyWith(days: days));
  }

  Future<void> updateExercise(
    int day,
    int index, {
    int? sets,
    int? value,
    String? note,
  }) async {
    final days = Map<int, List<ExerciseEntry>>.from(plan.days);
    final entries = List<ExerciseEntry>.from(days[day] ?? <ExerciseEntry>[]);
    if (index < 0 || index >= entries.length) return;
    entries[index] = entries[index].copyWith(
      sets: sets,
      value: value,
      note: note,
    );
    days[day] = entries;
    await setPlan(plan.copyWith(days: days));
  }

  Future<void> removeExercise(int day, int index) async {
    final days = Map<int, List<ExerciseEntry>>.from(plan.days);
    final entries = List<ExerciseEntry>.from(days[day] ?? <ExerciseEntry>[]);
    if (index < 0 || index >= entries.length) return;
    entries.removeAt(index);
    days[day] = entries;
    await setPlan(plan.copyWith(days: days));
  }

  Future<void> moveExercise(int day, int index, int direction) async {
    final days = Map<int, List<ExerciseEntry>>.from(plan.days);
    final entries = List<ExerciseEntry>.from(days[day] ?? <ExerciseEntry>[]);
    final target = index + direction;
    if (index < 0 ||
        index >= entries.length ||
        target < 0 ||
        target >= entries.length) {
      return;
    }
    final item = entries.removeAt(index);
    entries.insert(target, item);
    days[day] = entries;
    await setPlan(plan.copyWith(days: days));
  }

  Future<void> replacePlan(TrainingPlan value) => setPlan(value);

  String authErrorMessage(Object error) {
    final message = error is AuthException
        ? error.message.toLowerCase()
        : error.toString().toLowerCase();

    if (message.contains('invalid login credentials') ||
        message.contains('invalid_credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }
    if (message.contains('email not confirmed')) {
      return 'أكد بريدك الإلكتروني من الرسالة اللي وصلتك، وبعدها سجّل الدخول.';
    }
    if (message.contains('user already registered') ||
        message.contains('already registered')) {
      return 'هذا البريد مسجّل بالفعل. جرّب تسجيل الدخول.';
    }
    if (message.contains('rate limit') ||
        message.contains('too many requests')) {
      return 'في محاولات كثيرة خلال وقت قصير. استنى شوي وحاول مرة ثانية.';
    }
    if (message.contains('socket') ||
        message.contains('network') ||
        message.contains('connection') ||
        message.contains('failed host lookup') ||
        message.contains('timed out')) {
      return 'تعذّر الاتصال بالخدمة. تأكد من الإنترنت وحاول مرة ثانية.';
    }
    return 'ما زبط تسجيل الدخول حالياً. راجع البيانات وحاول مرة ثانية.';
  }

  Future<void> _syncAuthenticatedUser(User user) async {
    if (_loadedUserId == user.id) return;
    if (_syncingUserId == user.id && _syncInFlight != null) {
      await _syncInFlight;
      return;
    }

    _syncingUserId = user.id;
    final sync = _loadAuthenticatedAccount(user);
    _syncInFlight = sync;
    try {
      await sync;
      _loadedUserId = user.id;
    } finally {
      if (_syncingUserId == user.id) {
        _syncingUserId = null;
        _syncInFlight = null;
      }
    }
  }

  Future<void> _loadAuthenticatedAccount(User user) async {
    _userId = user.id;
    _isDemo = false;
    userEmail = user.email;
    tier = 'free';
    _cloudPlanId = null;
    plan = starterPlan;
    lastSyncError = null;

    final metadataName = user.userMetadata?['display_name']?.toString().trim();
    userName = metadataName != null && metadataName.isNotEmpty
        ? metadataName
        : (user.email ?? '').split('@').first;

    try {
      final profile = await _client
          .from('caliform_profiles')
          .select('display_name')
          .eq('id', user.id)
          .maybeSingle();
      final savedName = profile?['display_name']?.toString().trim() ?? '';
      if (savedName.isNotEmpty) {
        userName = savedName;
      } else {
        await _client.from('caliform_profiles').upsert(<String, dynamic>{
          'id': user.id,
          'display_name': userName ?? '',
        }, onConflict: 'id');
      }
    } catch (_) {
      // Keep authentication usable if the profile request temporarily fails.
    }

    try {
      await _loadCloudPlan(user.id);
    } catch (_) {
      final cachedPlan = await _readPlanCache(_userPlanCacheKey(user.id));
      plan = cachedPlan ?? starterPlan;
      lastSyncError = cachedPlan == null
          ? 'تعذّر تحميل الخطة السحابية؛ نستخدم خطة البداية مؤقتاً.'
          : 'تعذّر تحميل الخطة السحابية؛ نعرض النسخة المحفوظة على الجهاز.';
    }

    if (_userId == user.id) notifyListeners();
  }

  Future<void> _loadCloudPlan(String userId) async {
    final row = await _client
        .from('caliform_workout_plans')
        .select('id, name, goal, days')
        .eq('user_id', userId)
        .order('updated_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (row == null) {
      _cloudPlanId = null;
      plan = await _readPlanCache(_userPlanCacheKey(userId)) ?? starterPlan;
      await _writePlanCache(_userPlanCacheKey(userId), plan);
      await _savePlanToCloud(userId);
      return;
    }

    _cloudPlanId = row['id']?.toString();
    plan = TrainingPlan.fromJson(<String, dynamic>{
      'name': row['name'],
      'goal': row['goal'],
      'days': row['days'],
    });
    lastSyncError = null;
    await _writePlanCache(_userPlanCacheKey(userId), plan);
  }

  Future<void> _savePlanToCloud(String userId) async {
    final payload = <String, dynamic>{
      'name': plan.name,
      'goal': plan.goal,
      'days': plan.toJson()['days'],
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final planId = _cloudPlanId;
      if (planId == null) {
        final inserted = await _client
            .from('caliform_workout_plans')
            .insert(payload)
            .select('id')
            .single();
        _cloudPlanId = inserted['id']?.toString();
      } else {
        final updated = await _client
            .from('caliform_workout_plans')
            .update(payload)
            .eq('id', planId)
            .eq('user_id', userId)
            .select('id')
            .maybeSingle();
        if (updated == null) {
          final inserted = await _client
              .from('caliform_workout_plans')
              .insert(payload)
              .select('id')
              .single();
          _cloudPlanId = inserted['id']?.toString();
        }
      }
      lastSyncError = null;
    } catch (_) {
      lastSyncError = 'تعذّر حفظ التغييرات على السحابة؛ بقيت نسخة على الجهاز.';
    }
  }

  String _userPlanCacheKey(String userId) => '$_userPlanKeyPrefix$userId';

  Future<TrainingPlan?> _readPlanCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(key);
      if (stored == null) return null;
      return TrainingPlan.fromJson(jsonDecode(stored));
    } catch (_) {
      return null;
    }
  }

  Future<void> _writePlanCache(String key, TrainingPlan value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(value.toJson()));
    } catch (_) {
      // Cloud persistence remains the source of truth if local caching fails.
    }
  }

  void _clearSignedInState({bool notify = true}) {
    _userId = null;
    _cloudPlanId = null;
    _loadedUserId = null;
    _syncingUserId = null;
    _syncInFlight = null;
    _isDemo = false;
    userName = null;
    userEmail = null;
    tier = 'free';
    plan = starterPlan;
    lastSyncError = null;
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_authSubscription.cancel());
    super.dispose();
  }
}
