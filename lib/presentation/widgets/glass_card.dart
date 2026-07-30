import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/color_compat.dart';

/// بطاقة شبه شفافة بحواف دائرية.
///
/// ملاحظة أداء: كانت تستخدم BackdropFilter (ضبابية خلفية)، وهي من أغلى
/// العمليات الرسومية على الأجهزة المحمولة — خصوصًا عند وجود عدة بطاقات
/// في الشاشة الواحدة. استُبدلت بطبقة لون شبه شفافة تعطي إحساسًا مشابهًا
/// بتكلفة شبه معدومة.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Widget card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.glassDark : AppColors.glassLight,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: isDark ? 0.15 : 0.6),
          width: 1.2,
        ),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}
