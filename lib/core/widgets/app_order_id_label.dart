import 'package:material_ui/material_ui.dart';
import 'package:storeus_delivery/core/helpers/functions/app_order_id.dart';
import 'package:storeus_delivery/core/theme/app_colors.dart';
import 'package:storeus_delivery/core/theme/text_styles.dart';

/// Shared display for the external app order reference.
class AppOrderIdLabel extends StatelessWidget {
  const AppOrderIdLabel({super.key, required this.appOrderId});

  final String? appOrderId;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final value = normalizeAppOrderId(appOrderId);

    return Wrap(
      spacing: 6,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          isArabic ? 'رقم طلب التطبيق:' : 'App Order ID:',
          style: Styles.textStyle12.copyWith(color: AppColors.grey4),
        ),
        Text(
          value ?? '—',
          textDirection: TextDirection.ltr,
          style: Styles.textStyle12.copyWith(
            color: value == null ? AppColors.grey4 : AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
