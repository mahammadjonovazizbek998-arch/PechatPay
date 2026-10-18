
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/data/style/text_style.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_state.dart';
import 'package:pechat_pay/presentation/presentation/componets/list_tile.dart';
import 'package:pechat_pay/presentation/presentation/componets/rating_components/pedhat_bar_chart.dart';

import '../../../../data/style/text_form_style.dart';
import '../../../../data/theme/theme_class.dart';
import 'all_statistiics.dart';

class Statistics extends StatefulWidget {
  const Statistics({super.key});

  @override
  State<Statistics> createState() => _StatisticsState();
}

class _StatisticsState extends State<Statistics> {
  // Tanlangan davr nomi
  String name(DashboardState state) {
    if (state.chip[4].selected) {
      return '24 soatlik dinamika';
    } else if (state.chip[3].selected) {
      return '7 kunlik dinamika';
    } else if (state.chip[2].selected) {
      return '1 oylik dinamika';
    } else if (state.chip[1].selected) {
      return '1 yillik dinamika';
    } else {
      return 'Barcha vaqt bo‘yicha umumiy dinamika';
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

  // Diagramma sarlavhasi
  String headlineText(DashboardState state) {
    final isPechat = state.statisticsBool;

    if (state.chip[4].selected) {
      return isPechat
          ? 'Soatbay berilgan muhrlar'
          : 'Soatbay naqdlashtirish summasi';
    } else if (state.chip[3].selected) {
      return isPechat
          ? 'Kunbay berilgan muhrlar'
          : 'Kunbay naqdlashtirish summasi';
    } else if (state.chip[2].selected) {
      return isPechat
          ? 'Oylik berilgan muhrlar'
          : 'Oylik naqdlashtirish summasi';
    } else if (state.chip[1].selected) {
      return isPechat
          ? 'Yillik berilgan muhrlar'
          : 'Yillik naqdlashtirish summasi';
    } else {
      return isPechat
          ? 'Barcha vaqt bo‘yicha berilgan muhrlar'
          : 'Barcha vaqt bo‘yicha naqdlashtirish summasi';
    }
  }

  // Eng yuqori nuqta:
  // Pechat -> count
  // Naqdlashtirish -> summa
  String peakText(DashboardState state) {
    final response = state.statsResponse;

    if (response == null) {
      return '--';
    }

    final data = response.data;

    if (state.statisticsBool) {
      final list = data.pechatTrend
          .where((e) => e.count > 0 && e.summa > 0)
          .toList();

      if (list.isEmpty) {
        return '--';
      }

      final peak = list.reduce(
            (a, b) => a.count >= b.count ? a : b,
      );

      return '${peak.label} (${peak.count} ta)';
    } else {
      final list = data.paymentTrend
          .where((e) => e.summa > 0)
          .toList();

      if (list.isEmpty) {
        return '--';
      }

      final peak = list.reduce(
            (a, b) => a.summa >= b.summa ? a : b,
      );

      return '${peak.label} (${peak.summa} so‘m)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final response = state.statsResponse;

        if (response == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = response.data;
        final isPechat = state.statisticsBool;

        final Color mainColor =
        isPechat ? myTheme.phonColor : myTheme.globalColor;

        final String peak = peakText(state);

        return Container(
          padding: EdgeInsets.symmetric(
            vertical: 14.h,
            horizontal: 14.w,
          ),
          decoration: AppTextFormStyle.container(
            color: myTheme.textColor,
            shadow: true,
            shadowColor: myTheme.text,
          ),
          child: Column(
            children: [
              // Sarlavha
              ListTileWidget(
                peding: true,
                selected: Text(
                  name(state),
                  style: AppTextStyles.style14.copyWith(
                    color: myTheme.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                unselected: Text(
                  state.chip[4].selected
                      ? 'Smena soatlari bo‘yicha tahlil'
                      : 'Tanlangan davr bo‘yicha tahlil',
                  style: AppTextStyles.style10.copyWith(
                    color: myTheme.text,
                  ),
                ),
                leading: ContainerWidget(
                  vertical: 46.h,
                  horizontal: 44.w,
                  assets: 'assets/img.png',
                  assetsHorizontal: 16.75,
                  assetsVertical: 17.5,
                  assetsColor: myTheme.globalColor,
                  boxDecoration: AppTextFormStyle.container(
                    borderColor:
                    myTheme.globalColor.withValues(alpha: 0.1),
                    color:
                    myTheme.globalColor.withValues(alpha: 0.1),
                  ),
                ),
                trailing: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 5.h,
                    horizontal: 10.w,
                  ),
                  decoration: AppTextFormStyle.container(
                    color: myTheme.unselctedColor.withValues(
                      alpha: 0.1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        color: myTheme.text,
                        size: 14.w,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        endStart(state),
                        style: AppTextStyles.style10.copyWith(
                          color: myTheme.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Pechatlash / Naqdlashtirish tugmalari
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: 3.h,
                  horizontal: 3.w,
                ),
                margin: EdgeInsets.symmetric(vertical: 10.h),
                decoration: AppTextFormStyle.container(
                  color: myTheme.unselctedCardColor.withValues(
                    alpha: 0.7,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          style: AppTextFormStyle.buttonStyleBorder(
                            button: true,
                            padding: true,
                            background: isPechat
                                ? myTheme.globalColor.withValues(
                              alpha: 0.1,
                            )
                                : myTheme.unselctedCardColor
                                .withValues(alpha: 0.6),
                            foreground: isPechat
                                ? myTheme.globalColor
                                : myTheme.text,
                          ),
                          onPressed: () {
                            context
                                .read<DashboardCubit>()
                                .statisticsPage(true);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/stamp.png',
                                width: 16.w,
                                color: isPechat
                                    ? myTheme.globalColor
                                    : myTheme.text,
                              ),
                              Flexible(
                                child: Text(
                                  ' Pechatlash',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.style12.copyWith(
                                    color: isPechat
                                        ? myTheme.globalColor
                                        : myTheme.text,
                                  ),
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Container(
                                decoration: BoxDecoration(
                                  color: myTheme.phonColor.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius:
                                  BorderRadius.circular(10.r),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: 5.h,
                                  horizontal: 10.w,
                                ),
                                child: Text(
                                  data.summary.count.toString(),
                                  style: AppTextStyles.style12.copyWith(
                                    color: myTheme.phonColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          style: AppTextFormStyle.buttonStyleBorder(
                            button: true,
                            padding: true,
                            background: !isPechat
                                ? myTheme.globalColor.withValues(
                              alpha: 0.1,
                            )
                                : myTheme.unselctedCardColor
                                .withValues(alpha: 0.6),
                            foreground: !isPechat
                                ? myTheme.globalColor
                                : myTheme.text,
                          ),
                          onPressed: () {
                            context
                                .read<DashboardCubit>()
                                .statisticsPage(false);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/money.png',
                                width: 16.w,
                                color: !isPechat
                                    ? myTheme.globalColor
                                    : myTheme.text,
                              ),
                              Flexible(
                                child: Text(
                                  ' Naqdlashtirish',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.style12.copyWith(
                                    color: !isPechat
                                        ? myTheme.globalColor
                                        : myTheme.text,
                                  ),
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Flexible(
                                child: Text(
                                  data.summary.paymentPechatCount
                                      .toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.style12.copyWith(
                                    color: myTheme.logUot.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 7.h),

              // Diagramma sarlavhasi va maksimum
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: .spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: mainColor,
                          radius: 8.r,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            headlineText(state),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.style12.copyWith(
                              color: myTheme.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 8.h,
                    ),
                    decoration: AppTextFormStyle.container(
                      color: mainColor.withValues(alpha: 0.1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 14.w,
                          color: mainColor,
                        ),
                        SizedBox(width: 2.w),
                        Flexible(
                          child: Text(
                            'Pik: $peak',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.style10.copyWith(
                              color: mainColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 14.h),

              // Diagramma
              Container(
                width: double.infinity,
                decoration: AppTextFormStyle.container(
                  color: myTheme.unselctedColor.withValues(alpha: 0.2),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: 10.h,
                  horizontal: 10.w,
                ),
                child:state.index==0?AllPechatBarChart():const PechatBarChart(),
              ),
            ],
          ),
        );
      },
    );
  }
}
