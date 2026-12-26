import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onSignedOut,
  });

  final CaliformController controller;
  final VoidCallback onSignedOut;

  @override
  Widget build(BuildContext context) {
    final tier = controller.tier;
    final tierName = tier == 'ultra'
        ? 'Ultra'
        : tier == 'pro'
        ? 'Pro'
        : 'Free';
    final email = controller.userEmail ?? '';
    final initial =
        (controller.userName?.trim().isNotEmpty == true
                ? controller.userName!.trim()[0]
                : 'ك')
            .toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: CaliformPalette.bluePale,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: CaliformPalette.blue,
                      fontWeight: FontWeight.w900,
                      fontSize: 21,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.userName ?? 'متدرّب Caliform',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CaliformPalette.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tier == 'free'
                        ? const Color(0xFFE9E5DA)
                        : CaliformPalette.clayPale,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tierName.toUpperCase(),
                    style: TextStyle(
                      color: tier == 'free'
                          ? CaliformPalette.muted
                          : CaliformPalette.clay,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 13),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الباقات',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.isDemo
                      ? 'تغيير الباقة هنا تجربة محلية فقط، من دون دفع أو اشتراك.'
                      : 'الأسعار المستهدفة حسب خطة المنتج. الدفع غير مربوط، لذلك حسابك السحابي يبقى على Free.',
                  style: TextStyle(
                    color: CaliformPalette.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _TierCard(
                  name: 'Free',
                  price: r'$0',
                  period: 'دائماً',
                  description: 'استكشف مكتبة التمارين وتعرّف على Caliform.',
                  features: const [
                    'حساب Free عبر Supabase Auth',
                    'مكتبة التمارين',
                    'الخطة الافتراضية',
                  ],
                  enabled: controller.isDemo,
                  active: tier == 'free',
                  onTap: () => _setTier(context, controller, 'free'),
                ),
                const SizedBox(height: 9),
                _TierCard(
                  name: 'Pro',
                  price: r'$20',
                  period: 'شهرياً',
                  description: 'ابنِ خطتك الأسبوعية حسب هدفك وجدولك.',
                  features: const [
                    'كل ميزات Free',
                    'اختيار أيام التدريب',
                    'إضافة وتعديل وترتيب التمارين',
                  ],
                  enabled: controller.isDemo,
                  active: tier == 'pro',
                  highlighted: true,
                  onTap: () => _setTier(context, controller, 'pro'),
                ),
                const SizedBox(height: 9),
                _TierCard(
                  name: 'Ultra',
                  price: r'$40',
                  period: 'شهرياً',
                  description:
                      'الباقة الموسّعة مع ميزات التدريب الذكي المستقبلية.',
                  features: const [
                    'كل ميزات Pro',
                    'ميزات متابعة أوسع لاحقاً',
                    'تحليل الحركة عند توفره',
                  ],
                  enabled: controller.isDemo,
                  active: tier == 'ultra',
                  onTap: () => _setTier(context, controller, 'ultra'),
                ),
                const SizedBox(height: 10),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 15,
                      color: CaliformPalette.muted,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ما في دفع أو اشتراك فعلي حالياً. الحسابات السحابية تبقى Free؛ تغيير Pro/Ultra متاح في وضع التجربة المحلي فقط.',
                        style: TextStyle(
                          color: CaliformPalette.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 13),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.phone_iphone_outlined,
                  color: CaliformPalette.blue,
                ),
                title: Text(
                  'حفظ البيانات',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(controller.planSyncDescription),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              const ListTile(
                leading: Icon(
                  Icons.g_mobiledata,
                  color: CaliformPalette.muted,
                  size: 28,
                ),
                title: Text(
                  'Supabase Auth',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'تسجيل البريد مربوط. Google يحتاج إعداد OAuth في Supabase وGoogle Cloud.',
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              const ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: CaliformPalette.cameraCyan,
                ),
                title: Text(
                  'تحليل الوضعية',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'فحص الكاميرا وPose Detection غير مفعّلين في هذه النسخة.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        OutlinedButton.icon(
          onPressed: () async {
            await controller.signOut();
            onSignedOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('تسجيل الخروج'),
          style: OutlinedButton.styleFrom(
            foregroundColor: CaliformPalette.danger,
            side: const BorderSide(color: Color(0xFFE9C9C3)),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Caliform • نسخة أولية للتجربة',
            style: TextStyle(
              color: CaliformPalette.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  static Future<void> _setTier(
    BuildContext context,
    CaliformController controller,
    String tier,
  ) async {
    await controller.setTier(tier);
    if (context.mounted) {
      final label = tier == 'ultra'
          ? 'Ultra'
          : tier == 'pro'
          ? 'Pro'
          : 'Free';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تفعيل $label كتجربة محلية — بدون دفع فعلي.'),
        ),
      );
    }
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.name,
    required this.price,
    required this.period,
    required this.description,
    required this.features,
    required this.enabled,
    required this.active,
    required this.onTap,
    this.highlighted = false,
  });

  final String name;
  final String price;
  final String period;
  final String description;
  final List<String> features;
  final bool enabled;
  final bool active;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = highlighted ? CaliformPalette.clay : CaliformPalette.blue;
    final actionLabel = enabled
        ? name == 'Free'
              ? 'الرجوع إلى Free'
              : 'تجربة $name — محلياً'
        : 'الاشتراك غير مفعّل حالياً';
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFFBF6F1) : CaliformPalette.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: active ? accent : CaliformPalette.line,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        color: CaliformPalette.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 19,
                    ),
                  ),
                  Text(
                    period,
                    style: const TextStyle(
                      color: CaliformPalette.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 9),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.check,
                    size: 14,
                    color: CaliformPalette.safe,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: active
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: const Text('الباقة الحالية'),
                  )
                : TextButton(
                    onPressed: enabled ? onTap : null,
                    child: Text(
                      actionLabel,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
