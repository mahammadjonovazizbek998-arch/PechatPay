import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/driver_model/debts_pay_model.dart';
import '../../../../data/repository/auth.dart';
import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';

/// "To'lov qabul qilindi!" dialogi.
/// DebtPayResponse dan olingan ma'lumotlarni ko'rsatadi.
class DebtPayDialog extends StatelessWidget {
  final DebtPayResponse response;

  const DebtPayDialog({super.key, required this.response});

  /// 2026-11-20, 23:31
  String _dateText(DateTime? date) {
    if (date == null) return "—";
    String two(int v) => v.toString().padLeft(2, '0');
    return "${date.year}-${two(date.month)}-${two(date.day)}, "
        "${two(date.hour)}:${two(date.minute)}";
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    final green = myTheme.phonColor;
    final red = myTheme.logUot;

    final payment = response.data?.payment;
    final remaining = response.data?.remainingAmount ?? 0;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      backgroundColor: myTheme.cardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Yashil belgi
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: green.withValues(alpha: 0.3),
                      width: 0.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: green.withValues(alpha: 0.1),
                        blurRadius: 10,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 32.r,
                    backgroundColor: green.withValues(alpha: 0.12),
                    child: Icon(Icons.check_rounded, size: 34.w, color: green),
                  ),
                ),
                SizedBox(height: 16.h),

                // Sarlavha
                Text(
                  "To'lov qabul qilindi!",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.style18.copyWith(
                    fontWeight: FontWeight.bold,
                    color: myTheme.text,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Haydovchi qarz hisobiga to'lov muvaffaqiyatli kiritildi",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: FontWeight.w500,
                    color: myTheme.unselctedColor,
                  ),
                ),
                SizedBox(height: 16.h),

                // Ma'lumotlar bloki
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 14.h,
                    horizontal: 14.w,
                  ),
                  decoration: AppTextFormStyle.container(
                    color: myTheme.unselctedCardColor.withValues(alpha: 0.5),
                    borderColor: myTheme.text.withValues(alpha: 0.1),
                  ),
                  child: Column(
                    children: [
                      _Row(
                        label: "Qabul qilingan summa (To'lov #${payment?.id ?? '—'}):",
                        labelColor: green,
                        value: "+${AuthRepository.formatSum((payment?.amount ?? 0).toString())} so'm",
                        valueColor: green,
                        valueSize: 14,
                      ),
                      SizedBox(height: 12.h),
                      _Row(
                        label: "Filial / Kassir:",
                        labelColor: myTheme.unselctedColor,
                        value: payment?.receivedBy.isNotEmpty == true
                            ? payment!.receivedBy
                            : "—",
                        valueColor: myTheme.text,
                      ),
                      SizedBox(height: 10.h),
                      _Row(
                        label: "Sana va vaqt:",
                        labelColor: myTheme.unselctedColor,
                        value: _dateText(payment?.createdAt),
                        valueColor: myTheme.text,
                      ),
                      SizedBox(height: 10.h),
                      Divider(
                        height: 1,
                        color: myTheme.unselctedColor.withValues(alpha: 0.3),
                      ),
                      SizedBox(height: 10.h),
                      _Row(
                        label: "Qoldiq jami qarzdorlik:",
                        labelColor: myTheme.text,
                        labelBold: true,
                        value: "${AuthRepository.formatSum(remaining.toString())} so'm",
                        // Qarz qolmagan bo'lsa yashil, qolgan bo'lsa qizil
                        valueColor: remaining == 0 ? green : red,
                        valueSize: 14,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Davom etish tugmasi
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: AppTextFormStyle.buttonStyle(
                      background: myTheme.globalColor,
                      foreground: Colors.white,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, size: 18.w),
                        SizedBox(width: 6.w),
                        Text(
                          "Davom etish",
                          style: AppTextStyles.style14.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Yopish (X) tugmasi
          Positioned(
            top: 12.h,
            right: 12.w,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: CircleAvatar(
                radius: 15.r,
                backgroundColor: myTheme.unselctedCardColor.withValues(
                  alpha: 0.8,
                ),
                child: Icon(Icons.close, size: 16.w, color: myTheme.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chap tomonda yorliq, o'ng tomonda qiymat turadigan qator
class _Row extends StatelessWidget {
  final String label;
  final Color labelColor;
  final bool labelBold;
  final String value;
  final Color valueColor;
  final double valueSize;

  const _Row({
    required this.label,
    required this.labelColor,
    required this.value,
    required this.valueColor,
    this.labelBold = false,
    this.valueSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            label,
            style: AppTextStyles.style12.copyWith(
              fontWeight: labelBold ? FontWeight.bold : FontWeight.w500,
              color: labelColor,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.style12.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: valueSize.sp,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}