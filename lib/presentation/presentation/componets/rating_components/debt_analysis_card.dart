import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/data/style/text_form_style.dart';
import 'package:pechat_pay/data/style/text_style.dart';
import 'package:pechat_pay/data/theme/theme_class.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_state.dart';
import '../../../../data/dashboar_model/all_dashboar_model.dart';
import '../list_tile.dart';

String _fmt(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}$b';
}

class DebtAnalysisCard extends StatelessWidget {
  const DebtAnalysisCard({super.key});

  /// Yuqori o'ngdagi chip matni (davrga qarab)

  String _prevLabel(DashboardState state) {
    if (state.chip[4].selected == true) return 'Oldingi kun';
    if (state.chip[3].selected == true) return "O'tgan hafta";
    if (state.chip[2].selected == true) return "O'tgan oy";
    return "O'tgan yil";
  }

  String _title(DashboardState state) =>
      state.chip[4].selected == true ? 'Kunlik' : 'Davr';

  String name(DashboardState state) {
    if (state.chip[4].selected) {
      return '24 soatlik qarzlar tahlili';
    } else if (state.chip[3].selected) {
      return '7 kunlik qarzlar tahlili';
    } else if (state.chip[2].selected) {
      return '1 oylik qarzlar tahlili';
    } else if (state.chip[1].selected) {
      return '1 yillik qarzlar tahlili';
    } else {
      return 'Barcha vaqt bo‘yicha umumiy qarzlar tahlili';
    }
  }

  // Sana va smena vaqti
  String endStart(DashboardState state) {
    final response = state.statsResponse;

    if (response == null) {
      return '--';
    }

    final data = response.data;

    if (state.chip[4].selected) {
      final filial = state.filiallPagel[state.index];

      String formatTime(String? value) {
        if (value == null || value.length < 5) {
          return '--:--';
        }
        return value.substring(0, 5);
      }

      return '${formatTime(filial.shift1Start)}'
          '-${formatTime(filial.shift2End)}';
    }

    final start = data.date?.previousStart;
    final end = data.date?.previousEnd;

    if (start == null || end == null) {
      return '--';
    }

    String formatDate(DateTime date) {
      return '${date.day.toString().padLeft(2, '0')}.'
          '${date.month.toString().padLeft(2, '0')}.'
          '${date.year}';
    }

    return '${formatDate(start)} - ${formatDate(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final data = state.statsResponse?.data;

        final StatsSummary? s = data?.summary;
        final StatsSummary? prev = data?.previous; // "Barchasi"da null

        return Container(
          decoration: AppTextFormStyle.container(
            color: myTheme.textColor,
            shadow: true,
            borderColor: myTheme.text.withValues(alpha: 0.5),
          ),
          child: Column(
            children: [
              ListTileWidget2(
                leading: ContainerWidget(
                  vertical: 30.h,
                  horizontal: 28.w,
                  assets: "assets/img_4.png",
                  assetsHorizontal: 16.75,
                  assetsVertical: 17.5,
                  assetsColor: myTheme.phonColor,
                  boxDecoration: AppTextFormStyle.container(
                    color: myTheme.unselctedCardColor,
                  ),
                ),
                title: Text(
                  name(state),
                  style: AppTextStyles.style14.copyWith(color: myTheme.text),
                ),
                subtitle: Text(
                  "Berilgan va qaytarilgan qarzlar",
                  style: AppTextStyles.style12.copyWith(
                    color: myTheme.text.withValues(alpha: 0.7),
                  ),
                ),
                trailing: Container(
                  decoration: AppTextFormStyle.container(
                    color: myTheme.logUot.withValues(alpha: 0.1),
                  ),
                  padding: .symmetric(vertical: 4.h, horizontal: 10.w),
                  child: Text(
                    endStart(state),
                    style: AppTextStyles.style8.copyWith(color: myTheme.logUot),
                  ),
                ),
              ),
              Padding(
                padding: .only(right: 10.w, left: 10.w),
                child: Divider(
                  height: 1.h,
                  color: myTheme.unselctedColor.withValues(alpha: 0.5),
                ),
              ),
              SizedBox(height: 8.h),

              // ── Yozilgan qarz / Qarz to'lovi ──
              Padding(
                padding: .only(right: 10.w, left: 10.w),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _DebtMini(
                          title: "YOZILGAN QARZ",
                          icon: Icons.add_circle_outline,
                          color: myTheme.logUot,
                          count: s?.debtCount ?? 0,
                          summa: "${_fmt(s?.debtSumma ?? 0)} so'm",
                          footer:
                              "Haydovchilar: ${s?.debtDriverCount ?? 0} nafar",
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _DebtMini(
                          title: "QARZ TO'LOVI",
                          icon: Icons.check_circle_outline,
                          color: myTheme.phonColor,
                          tint: myTheme.globalColor,
                          count: s?.debtPaymentCount ?? 0,
                          summa: "${_fmt(s?.debtPaymentSumma ?? 0)} so'm",
                          footer:
                              "To'lagan: ${s?.debtPaymentDriverCount ?? 0} nafar",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // ── Sof qoldiq ──
              Padding(
                padding: .only(right: 10.w, left: 10.w),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: myTheme.unselctedCardColor,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: myTheme.text.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${_title(state)} sof qoldiq qarz:",
                              style: AppTextStyles.style12.copyWith(
                                color: myTheme.text.withValues(alpha: 0.7),
                                fontSize: 11.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "${s?.debtRemainingCount ?? 0} ta qarz • ${_fmt(s?.debtRemainingSumma ?? 0)} so'm",
                              style: AppTextStyles.style12.copyWith(
                                color: myTheme.text,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "${s?.debtRemainingDriverCount ?? 0} nafar haydovchida qoldiq",
                              style: AppTextStyles.style12.copyWith(
                                color: myTheme.text.withValues(alpha: 0.7),
                                fontSize: 11.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: AppTextFormStyle.container(
                              color: myTheme.logUot.withValues(alpha: 0.1),
                            ),
                            padding: .symmetric(vertical: 4.h, horizontal: 8.w),
                            child: Text(
                              "+${_fmt(s?.debtRemainingSumma ?? 0)} so'm qoldiq",
                              style: AppTextStyles.style8.copyWith(
                                color: myTheme.logUot,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (prev != null) ...[
                            SizedBox(height: 6.h),
                            Text(
                              "${_prevLabel(state)}: ${prev.debtRemainingCount} ta (${_fmt(prev.debtRemainingSumma)} so'm)",
                              style: AppTextStyles.style8.copyWith(
                                color: myTheme.text.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        );
      },
    );
  }
}

class _DebtMini extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color; // sarlavha, ikonka va summa rangi
  final Color? tint; // fon rangi (berilmasa color ishlatiladi)
  final int count;
  final String summa;
  final String footer;

  const _DebtMini({
    required this.title,
    required this.icon,
    required this.color,
    this.tint,
    required this.count,
    required this.summa,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: (tint ?? color).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: (tint ?? color).withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.style12.copyWith(
                    color: color,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(icon, color: color, size: 16.w),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "$count",
                style: AppTextStyles.style18.copyWith(
                  color: myTheme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                "ta",
                style: AppTextStyles.style12.copyWith(
                  color: myTheme.text.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            summa,
            style: AppTextStyles.style12.copyWith(
              color: color,
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8.h),
          Divider(height: 1.h, color: myTheme.text.withValues(alpha: 0.1)),
          SizedBox(height: 6.h),
          Text(
            footer,
            style: AppTextStyles.style12.copyWith(
              color: myTheme.text.withValues(alpha: 0.7),
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}
