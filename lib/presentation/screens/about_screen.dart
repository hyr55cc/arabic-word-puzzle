import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../../core/utils/color_compat.dart';

/// شاشة "حول اللعبة".
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حول اللعبة')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                Center(
                  child: Container(
                    width: 96,
                    height: 96,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: AppColors.letterGradient,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: const Text(
                      'ح',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    AppConstants.appNameAr,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                ),
                Center(
                  child: Text(
                    'الإصدار ١٫٠٫٠',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'عن اللعبة',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'لعبة كلمات عربية ممتعة: اربط الحروف بإصبعك لتكوين '
                        'كلمات صحيحة واكتشف الكلمات الإضافية المخفية. '
                        'مئة مرحلة متدرجة الصعوبة، بلا قيود وبلا انتظار — '
                        'كل التلميحات متاحة دائمًا ومجانًا.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'كيف تلعب؟',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '١. اسحب إصبعك بين الحروف لتكوين كلمة.\n'
                        '٢. الكلمات الصحيحة تظهر في اللوحة أعلى الشاشة.\n'
                        '٣. الكلمات الإضافية الصحيحة تمنحك نجومًا.\n'
                        '٤. أكمل كل الكلمات المطلوبة للفوز بالمرحلة.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'شكر وتقدير',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'الخط المستخدم: "تجوال" — مرخّص برخصة الخطوط '
                        'المفتوحة (OFL). المؤثرات الصوتية والرسومات أصلية '
                        'وصُنعت خصيصًا لهذه اللعبة.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
