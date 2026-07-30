import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// خلفية متدرجة ثابتة.
///
/// ملاحظة أداء مهمة: كانت هذه الخلفية متحركة سابقًا، وهو ما أجبر الشاشة
/// كاملةً على إعادة الرسم في كل إطار (٦٠ مرة بالثانية). مع وجود عناصر
/// زجاجية فوقها كان ذلك يسبب تقطيعًا واضحًا على الأجهزة المتوسطة.
/// الخلفية الثابتة تُرسم مرة واحدة فقط.
class GradientBackground extends StatelessWidget {
  const GradientBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        ),
      ),
      child: child,
    );
  }
}
