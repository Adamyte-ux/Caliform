import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../theme.dart';
import 'dashboard_screen.dart';
import 'exercise_library_screen.dart';
import 'plan_builder_screen.dart';
import 'profile_screen.dart';
import 'weekly_plan_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final CaliformController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _titles = <String>[
    'الرئيسية',
    'خطتي الأسبوعية',
    'منشئ الخطة',
    'مكتبة التمارين',
    'حسابي',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: CaliformPalette.blue,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.fitness_center,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 9),
            Text(_titles[_selectedIndex]),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: _TierPill(tier: controller.tier),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(
            controller: controller,
            onOpenPlan: () => setState(() => _selectedIndex = 1),
            onOpenBuilder: () => setState(() => _selectedIndex = 2),
          ),
          WeeklyPlanScreen(
            controller: controller,
            onEditPlan: () => setState(() => _selectedIndex = 2),
          ),
          PlanBuilderScreen(controller: controller),
          ExerciseLibraryScreen(controller: controller),
          ProfileScreen(
            controller: controller,
            onSignedOut: () => setState(() => _selectedIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 70,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: CaliformPalette.card,
        indicatorColor: CaliformPalette.bluePale,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'خطتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'ابنِ خطتك',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'التمارين',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class _TierPill extends StatelessWidget {
  const _TierPill({required this.tier});

  final String tier;

  @override
  Widget build(BuildContext context) {
    final isUltra = tier == 'ultra';
    final isPro = tier == 'pro';
    final color = isUltra
        ? const Color(0xFF8A6419)
        : isPro
        ? CaliformPalette.clay
        : CaliformPalette.muted;
    final label = isUltra
        ? 'ULTRA'
        : isPro
        ? 'PRO'
        : 'FREE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (isUltra
            ? const Color(0xFFF6ECCF)
            : isPro
            ? CaliformPalette.clayPale
            : const Color(0xFFE9E5DA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
