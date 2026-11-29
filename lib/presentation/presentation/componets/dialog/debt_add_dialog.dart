import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/driver_model/debts_model.dart';
import '../../../../data/repository/auth.dart';
import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';

/// "Qarz yozildi!" dialogi.
/// DebtCreateResponse dan olingan ma'lumotlarni ko'rsatadi.
class DebtAddDialog extends StatelessWidget {
  final DebtCreateResponse response;

  const DebtAddDialog({super.key, required this.response});

  /// 2026-11-20, 07:47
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

    final debt = response.data?.debt;
    final summary = response.data?.summary;

    final note = (debt?.note ?? '').trim();
    final createdBy = (debt?.createdBy ?? '').trim();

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
                  response.message.isEmpty
                      ? "Qarz yozildi!"
                      : response.message.replaceAll(RegExp(r'\.$'), '!'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.style18.copyWith(
                    fontWeight: FontWeight.bold,
                    color: myTheme.text,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Haydovchi hisobiga yangi qarz muvaffaqiyatli kiritildi",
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
                        label: "Yozilgan qarz (ID #${debt?.id ?? '—'}):",
                        labelColor: myTheme.text,
                        value:
                        "+${AuthRepository.formatSum((debt?.totalAmount ?? 0).toString())} so'm",
                        valueColor: red,
                        valueSize: 14,
                      ),
                      SizedBox(height: 12.h),
                      // Izoh bo'sh bo'lsa, qator ko'rsatilmaydi
                      if (note.isNotEmpty) ...[
                        _Row(
                          label: "Izoh / Sharh:",
                          labelColor: myTheme.unselctedColor,
                          value: note,
                          valueColor: myTheme.text,
                        ),
                        SizedBox(height: 10.h),
                      ],
                      _Row(
                        label: "Filial / Kassir:",
                        labelColor: myTheme.unselctedColor,
                        value: createdBy.isNotEmpty ? createdBy : "—",
                        valueColor: myTheme.text,
                      ),
                      SizedBox(height: 10.h),
                      _Row(
                        label: "Sana va vaqt:",
                        labelColor: myTheme.unselctedColor,
                        value: _dateText(debt?.createdAt),
                        valueColor: myTheme.text,
                      ),
                      SizedBox(height: 10.h),
                      Divider(
                        height: 1,
                        color: myTheme.unselctedColor.withValues(alpha: 0.3),
                      ),
                      SizedBox(height: 10.h),
                      _Row(
                        label: "Mavjud jami qarzdorlik:",
                        labelColor: myTheme.text,
                        labelBold: true,
                        value:
                        "${AuthRepository.formatSum((summary?.remainingAmount ?? debt?.remainingAmount ?? 0).toString())} so'm",
                        valueColor: red,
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