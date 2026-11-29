import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/data/style/text_form_style.dart';
import 'package:pechat_pay/data/style/text_style.dart';
import 'package:pechat_pay/data/theme/theme_class.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_state.dart';
import '../../../../data/repository/auth.dart';
import '../list_tile.dart';

class AllTimeUnpaidPechats extends StatelessWidget {
  const AllTimeUnpaidPechats({super.key});

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        // --- SHU YERGA NULL TEKSHIRUVI QO'SHILADI ---
        if (state.statsResponse == null) {
          return const SizedBox.shrink(); // Ma'lumot kelguncha bo'sh joy qoldiradi
        }

        final unpaid = state.statsResponse?.data.allTimeUnpaidPechats;
        final count = unpaid?.count ?? 0;
        final summa = unpaid?.summa ?? 0;
        final debts = state.statsResponse?.data.allTimeUnpaidDebt;
final debtCount =debts?.driversCount??0;
final debtsumma =debts?.summa??0;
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
                  assets: "assets/img_40.png",
                  assetsHorizontal: 16.75,
                  assetsVertical: 17.5,
                  assetsColor: myTheme.phonColor,
                  boxDecoration: AppTextFormStyle.container(
                    color: myTheme.unselctedCardColor,
                  ),
                ),
                title: Text(
                  "Barcha to'lanmagan majburiyatlar",
                  style: AppTextStyles.style14.copyWith(color: myTheme.text),
                ),
                subtitle: null,
                trailing: Container(
                  decoration: AppTextFormStyle.container(
                    color: myTheme.logUot.withValues(alpha: 0.1),
                  ),
                  padding: .symmetric(vertical: 4.h, horizontal: 10.w),
                  child: Text(
                    "Umumiy qarz",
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
              Padding(
                padding:.only(right: 10.w, left: 10.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _InfoBox(
                        title: "Muhrlar qarzdorligi",
                        big: "$count ta muhr",
                        bigColor: myTheme.text,
                        small: "${AuthRepository.formatSum(summa.toString())} so'm",
                        smallColor: myTheme.globalColor,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _InfoBox(
                        title: "To'lanmagan qarzlar",
                        big: "$debtCount nafar haydovchi",
                        bigColor: myTheme.logUot,
                        small: "${AuthRepository.formatSum(debtsumma.toString())} so'm",
                        smallColor: myTheme.logUot,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String title;
  final String big;
  final Color bigColor;
  final String small;
  final Color smallColor;

  const _InfoBox({
    required this.title,
    required this.big,
    required this.bigColor,
    required this.small,
    required this.smallColor,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: myTheme.unselctedCardColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: myTheme.text.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.style12.copyWith(
              color: myTheme.text.withValues(alpha: 0.7),
              fontSize: 11.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            big,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style12.copyWith(
              color: bigColor,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            small,
            style: AppTextStyles.style12.copyWith(
              color: smallColor,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
