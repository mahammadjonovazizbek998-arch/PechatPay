import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/repository/auth.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/dashboard/dashboard_cubit.dart';
import '../../../../logon/dashboard/dashboard_state.dart';


class _Bar {
  final String label;
  final int value;

  const _Bar(this.label, this.value);
}

enum _Kind { hourly, weekdays, weeks, months, years, other }

class PechatBarChart extends StatelessWidget {
  const PechatBarChart({super.key});

  static final RegExp _hourReg = RegExp(r'^\d{1,2}:\d{2}$');
  static final RegExp _weekReg = RegExp(r'^(\d+)-hafta');
  static final RegExp _yearReg = RegExp(r'^\d{4}$');

  static const Map<String, String> _weekdays = {
    'dushanba': 'Du',
    'seshanba': 'Se',
    'chorshanba': 'Ch',
    'payshanba': 'Pa',
    'juma': 'Ju',
    'shanba': 'Sh',
    'yakshanba': 'Ya',
  };

  static const Map<String, String> _months = {
    'yanvar': 'Yan',
    'fevral': 'Fev',
    'mart': 'Mar',
    'aprel': 'Apr',
    'may': 'May',
    'iyun': 'Iyn',
    'iyul': 'Iyl',
    'avgust': 'Avg',
    'sentabr': 'Sen',
    'oktabr': 'Okt',
    'noyabr': 'Noy',
    'dekabr': 'Dek',
  };

  // ---------- Formatlash (Statistics ham ishlatadi) ----------

  /// 1548000 -> "1 548 000"
  static String spaced(int v) {
    final s = v.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return v < 0 ? '-$buf' : buf.toString();
  }

  /// 1548000 -> "1.5M", 144000 -> "144k"
  static String compact(int v) {
    if (v >= 1000000) {
      final m = v / 1000000;
      return '${m.toStringAsFixed(v % 1000000 == 0 ? 0 : 1)}M';
    }
    if (v >= 1000) {
      return '${(v / 1000).round()}k';
    }
    return '$v';
  }

  // ---------- Davr turini aniqlash ----------

  static _Kind _detect(List<_Bar> items) {
    bool all(bool Function(String l) test) =>
        items.every((e) => test(e.label));

    if (all((l) => _hourReg.hasMatch(l))) return _Kind.hourly;
    if (all((l) => _weekReg.hasMatch(l))) return _Kind.weeks;
    if (all((l) => _months.containsKey(l.toLowerCase()))) {
      return _Kind.months;
    }
    if (all((l) => _weekdays.containsKey(l.toLowerCase()))) {
      return _Kind.weekdays;
    }
    if (all((l) => _yearReg.hasMatch(l))) return _Kind.years;
    return _Kind.other;
  }

  static String _shortLabel(String label, _Kind kind) {
    switch (kind) {
      case _Kind.hourly:
        return label.length >= 2 ? label.substring(0, 2) : label;
      case _Kind.weekdays:
        return _weekdays[label.toLowerCase()] ?? label;
      case _Kind.months:
        return _months[label.toLowerCase()] ?? label;
      case _Kind.weeks:
        final m = _weekReg.firstMatch(label);
        return m == null ? label : '${m.group(1)}-h';
      case _Kind.years:
        return label;
      case _Kind.other:
        return label.length > 3 ? label.substring(0, 3) : label;
    }
  }

  static String _period(_Kind kind) {
    switch (kind) {
      case _Kind.hourly:
        return ' / soat';
      case _Kind.weekdays:
        return ' / kun';
      case _Kind.weeks:
        return ' / hafta';
      case _Kind.months:
        return ' / oy';
      case _Kind.years:
        return ' / yil';
      case _Kind.other:
        return '';
    }
  }

  static String _countTitle(_Kind kind) {
    switch (kind) {
      case _Kind.weekdays:
        return 'Kunlar:';
      case _Kind.weeks:
        return 'Haftalar:';
      case _Kind.months:
        return 'Oylar:';
      case _Kind.years:
        return 'Yillar:';
      default:
        return 'Davrlar:';
    }
  }

  // ---------- Smena ----------

  static int _min(TimeOfDay time) => time.hour * 60 + time.minute;

  static bool _isDay(
      String label,
      String? s1Str,
      String? e1Str,
      String? s2Str,
      String? e2Str,
      ) {
    if (!_hourReg.hasMatch(label)) {
      return true;
    }

    final parts = label.split(':');
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return true;

    final value = hour * 60 + minute;

    final s1 = AuthRepository.parse(
      s1Str,
      const TimeOfDay(hour: 6, minute: 0),
    );

    final e1 = AuthRepository.parse(
      e1Str,
      const TimeOfDay(hour: 18, minute: 0),
    );

    final s2 = AuthRepository.unset(s2Str, e2Str)
        ? e1
        : AuthRepository.parse(s2Str, e1);

    final start = _min(s1);
    final end = _min(s2);

    if (start == end) return true;

    return start < end
        ? value >= start && value < end
        : value >= start || value < end;
  }

  Widget _empty(ThemeClass myTheme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Center(
        child: Text(
          "Ma'lumot yo'q",
          style: AppTextStyles.style12.copyWith(color: myTheme.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final response = state.statsResponse;

        if (response == null) return _empty(myTheme);

        final data = response.data;
        final isPechat = state.statisticsBool;
        final filial = state.filiallPagel[state.index];

        // Pechatlash -> count, Naqdlashtirish -> summa
        final List<_Bar> items = isPechat
            ? data.pechatTrend
            .where((e) => e.count > 0)
            .map((e) => _Bar(e.label, e.count))
            .toList()
            : data.paymentTrend
            .where((e) => e.summa > 0)
            .map((e) => _Bar(e.label, e.summa))
            .toList();

        if (items.isEmpty) return _empty(myTheme);

        final kind = _detect(items);
        final isHourly = kind == _Kind.hourly;

        // Eng yuqori qiymat
        var peakIndex = 0;
        for (var i = 1; i < items.length; i++) {
          if (items[i].value > items[peakIndex].value) {
            peakIndex = i;
          }
        }

        final maxValue =
        items.map((e) => e.value).reduce((a, b) => a > b ? a : b);

        final total = items.fold<int>(0, (sum, item) => sum + item.value);
        final average = total / items.length;

        bool isDay(String label) => _isDay(
          label,
          filial.shift1Start,
          filial.shift1End,
          filial.shift2Start,
          filial.shift2End,
        );

        final mainColor =
        isPechat ? myTheme.phonColor : myTheme.globalColor;

        final dayColor = mainColor;
        final nightColor = mainColor.withValues(alpha: 0.5);

        // Smena statistikasi alohida manbadan olinadi.
        final shift1 = data.shift1;
        final shift2 = data.shift2;

        final dayTotal =
        shift1 == null ? 0 : (isPechat ? shift1.count : shift1.summa);
        final nightTotal =
        shift2 == null ? 0 : (isPechat ? shift2.count : shift2.summa);

        final chartHeight = 110.h;

        // Soatlik bo'lmasa (<=12 ta) hamma label ko'rinadi
        final step = (!isHourly && items.length <= 12)
            ? 1
            : (items.length / 8).ceil().clamp(1, 24);

        final unit = isPechat ? 'ta' : 'so‘m';
        final period = _period(kind);

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    "O'rtacha: ~${spaced(average.round())} $unit$period",
                    style: AppTextStyles.style10.copyWith(
                      color: myTheme.text,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    "Maksimum: ${spaced(maxValue)} $unit$period",
                    textAlign: TextAlign.end,
                    style: AppTextStyles.style10.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            SizedBox(
              height: chartHeight + 20.h,
              child: Stack(
                children: [
                  if (maxValue > 0)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: chartHeight * (average / maxValue),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: myTheme.text.withValues(alpha: 0.25),
                      ),
                    ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(items.length, (i) {
                      final item = items[i];
                      final isPeak = i == peakIndex;

                      final height = maxValue == 0
                          ? 0.0
                          : chartHeight * item.value / maxValue;

                      final barColor = !isHourly
                          ? mainColor
                          : isDay(item.label)
                          ? dayColor
                          : nightColor;

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              compact(item.value),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: AppTextStyles.style10.copyWith(
                                color: isPeak ? mainColor : myTheme.text,
                                fontWeight: isPeak
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),

                            SizedBox(height: 2.h),

                            Container(
                              height: height,
                              margin: EdgeInsets.symmetric(
                                horizontal: 1.5.w,
                              ),
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(3.r),
                                ),
                                border: isPeak
                                    ? Border.all(
                                  color: mainColor,
                                  width: 2,
                                )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            SizedBox(height: 6.h),

            Row(
              children: List.generate(items.length, (i) {
                final show = i % step == 0 || i == peakIndex;

                return Expanded(
                  child: Text(
                    show ? _shortLabel(items[i].label, kind) : '',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: AppTextStyles.style10.copyWith(
                      color: i == peakIndex
                          ? mainColor
                          : myTheme.text.withValues(alpha: 0.6),
                      fontWeight: i == peakIndex
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                );
              }),
            ),

            Divider(
              height: 20.h,
              color: myTheme.text.withValues(alpha: 0.1),
            ),

            // Kunduzgi va tungi qiymatlar faqat soatlik diagrammada.
            if (isHourly)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _legend(
                      dayColor,
                      'Kunduzgi:',
                      '${spaced(dayTotal)} $unit',
                      myTheme,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: _legend(
                      nightColor,
                      'Tungi:',
                      '${spaced(nightTotal)} $unit',
                      myTheme,
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _legend(
                      mainColor,
                      'Jami:',
                      '${spaced(total)} $unit',
                      myTheme,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: _legend(
                      mainColor,
                      _countTitle(kind),
                      '${items.length} ta',
                      myTheme,
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _legend(
      Color color,
      String title,
      String value,
      ThemeClass theme,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(backgroundColor: color, radius: 6.r),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            title,
            style: AppTextStyles.style12.copyWith(color: theme.text),
          ),
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style12.copyWith(
              color: theme.text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}