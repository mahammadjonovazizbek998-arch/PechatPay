import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/dashboard/dashboard_cubit.dart';
import '../../../../logon/dashboard/dashboard_state.dart';

class _Seg {
  final int id;
  final String name;
  final int value;

  const _Seg(this.id, this.name, this.value);
}

class _Col {
  final String label;
  final List<_Seg> segs;

  const _Col(this.label, this.segs);

  int get total => segs.fold<int>(0, (s, e) => s + e.value);
}

enum _Kind { hourly, weekdays, weeks, months, years, other }

class AllPechatBarChart extends StatefulWidget {
  const AllPechatBarChart({super.key});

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
    if (v >= 1000) return '${(v / 1000).round()}k';
    return '$v';
  }

  @override
  State<AllPechatBarChart> createState() => _AllPechatBarChartState();
}

class _AllPechatBarChartState extends State<AllPechatBarChart> {
  int? _selected;

  static const List<Color> _palette = [
    Color(0xFF2F6FED),
    Color(0xFF6AAEF5),
    Color(0xFFA78BFA),
    Color(0xFFFDAA5C),
    Color(0xFF14B8A6),
    Color(0xFFF472B6),
    Color(0xFFFACC15),
    Color(0xFF94A3B8),
  ];

  static const Color _lineColor = Color(0xFF10B981);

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

  // ---------- Davr turi ----------

  static _Kind _detect(List<_Col> cols) {
    bool all(bool Function(String l) t) => cols.every((e) => t(e.label));

    if (all((l) => _hourReg.hasMatch(l))) return _Kind.hourly;
    if (all((l) => _weekReg.hasMatch(l))) return _Kind.weeks;
    if (all((l) => _months.containsKey(l.toLowerCase()))) return _Kind.months;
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

  // ---------- Ma'lumot ----------

  List<_Col> _columns(DashboardState state) {
    final data = state.statsResponse!.data;

    final List<_Col> cols;

    if (state.statisticsBool) {
      // Pechatlash -> count
      cols = data.pechatTrend.map<_Col>((e) {
        if (e.branches.isNotEmpty) {
          return _Col(
            e.label,
            e.branches
                .map<_Seg>((b) => _Seg(b.id, b.name, b.count))
                .toList(),
          );
        }
        return _Col(e.label, [_Seg(0, 'Pechatlar', e.count)]);
      }).toList();
    } else {
      // Naqdlashtirish -> summa
      cols = data.paymentTrend.map<_Col>((e) {
        if (e.branches.isNotEmpty) {
          return _Col(
            e.label,
            e.branches
                .map<_Seg>((b) => _Seg(b.id, b.name, b.summa))
                .toList(),
          );
        }
        return _Col(e.label, [_Seg(0, 'Naqdlashtirish', e.summa)]);
      }).toList();
    }

    // Jami qiymati 0 bo'lgan ustunlar chizilmaydi (PechatBarChart bilan bir xil)
    return cols.where((c) => c.total > 0).toList();
  }

  // Y o'qi: [maksimum, qadam], 4 ta oraliq
  static List<int> _nice(int maxV) {
    if (maxV <= 0) return [4, 1];

    final rough = maxV / 4;
    final mag =
    math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
    final norm = rough / mag;

    final int stepN;
    if (norm <= 1) {
      stepN = 1;
    } else if (norm <= 2) {
      stepN = 2;
    } else if (norm <= 5) {
      stepN = 5;
    } else {
      stepN = 10;
    }

    final step = math.max(1, (stepN * mag).ceil());
    return [step * 4, step];
  }

  Widget _empty(ThemeClass t) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Center(
        child: Text(
          "Ma'lumot yo'q",
          style: AppTextStyles.style12.copyWith(color: t.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<ThemeClass>()!;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.statsResponse == null) return _empty(t);

        final cols = _columns(state);

        if (cols.isEmpty || cols.every((c) => c.total == 0)) {
          return _empty(t);
        }

        final unit = state.statisticsBool ? 'ta' : 'so‘m';
        final kind = _detect(cols);

        // Filiallar (id bo'yicha tartiblangan, barqaror ranglar uchun)
        final names = <int, String>{};
        final sums = <int, int>{};
        for (final c in cols) {
          for (final s in c.segs) {
            names[s.id] = s.name;
            sums[s.id] = (sums[s.id] ?? 0) + s.value;
          }
        }

        final ids = names.keys.where((id) => (sums[id] ?? 0) > 0).toList()
          ..sort();

        Color colorOf(int id) {
          final i = ids.indexOf(id);
          return _palette[(i < 0 ? 0 : i) % _palette.length];
        }

        final totals = cols.map((c) => c.total).toList();
        final maxTotal = totals.reduce(math.max);
        final nice = _nice(maxTotal);
        final niceMax = nice[0];
        final step = nice[1];

        var peakIndex = 0;
        for (var i = 1; i < totals.length; i++) {
          if (totals[i] > totals[peakIndex]) peakIndex = i;
        }

        final selected =
        (_selected != null && _selected! < cols.length) ? _selected : null;

        final chartHeight = 150.h;
        final labelStep = (kind != _Kind.hourly && cols.length <= 12)
            ? 1
            : (cols.length / 8).ceil().clamp(1, 24);
        final showAllValues = cols.length <= 12;

        final textColor = t.text;
        final gridColor = textColor.withValues(alpha: 0.12);
        final grandTotal = totals.fold<int>(0, (a, b) => a + b);

        return Column(
          children: [
            // ---------- Diagramma ----------
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Y o'qi
                SizedBox(
                  width: 32.w,
                  height: chartHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: List.generate(5, (i) {
                      return Positioned(
                        right: 4.w,
                        bottom: chartHeight * i / 4 - 6.h,
                        child: Text(
                          AllPechatBarChart.compact(step * i),
                          style: AppTextStyles.style10.copyWith(
                            color: textColor.withValues(alpha: 0.6),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: chartHeight,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _GridPainter(gridColor),
                              ),
                            ),

                            // Ustunlar
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: List.generate(cols.length, (i) {
                                final col = cols[i];
                                final isSel = i == selected;
                                final visible = col.segs
                                    .where((s) => s.value > 0)
                                    .toList();

                                return Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() {
                                      _selected = isSel ? null : i;
                                    }),
                                    child: Container(
                                      color: isSel
                                          ? textColor.withValues(alpha: 0.06)
                                          : Colors.transparent,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.w,
                                      ),
                                      alignment: Alignment.bottomCenter,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Birinchi filial pastda
                                          for (var k = visible.length - 1;
                                          k >= 0;
                                          k--)
                                            Container(
                                              width: double.infinity,
                                              height: chartHeight *
                                                  visible[k].value /
                                                  niceMax,
                                              decoration: BoxDecoration(
                                                color: colorOf(visible[k].id),
                                                borderRadius:
                                                k == visible.length - 1
                                                    ? BorderRadius.vertical(
                                                  top: Radius
                                                      .circular(
                                                    3.r,
                                                  ),
                                                )
                                                    : BorderRadius.zero,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),

                            // "Jami" chizig'i
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _LinePainter(
                                    totals: totals,
                                    maxValue: niceMax,
                                    color: _lineColor,
                                    ringColor: t.textColor,
                                    radius: 3.r,
                                    selected: selected,
                                    peak: peakIndex,
                                  ),
                                ),
                              ),
                            ),

                            // Qiymat yozuvlari
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                                  children: List.generate(cols.length, (i) {
                                    final show = totals[i] > 0 &&
                                        (showAllValues || i == peakIndex);
                                    final y =
                                        chartHeight * totals[i] / niceMax;

                                    return Expanded(
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          if (show)
                                            Positioned(
                                              left: -10,
                                              right: -10,
                                              bottom: y + 8.h,
                                              child: Text(
                                                AllPechatBarChart.compact(
                                                  totals[i],
                                                ),
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                softWrap: false,
                                                overflow:
                                                TextOverflow.visible,
                                                style: AppTextStyles.style10
                                                    .copyWith(
                                                  color: i == peakIndex
                                                      ? _lineColor
                                                      : textColor,
                                                  fontWeight: i == peakIndex
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 6.h),

                      // X o'qi
                      Row(
                        children: List.generate(cols.length, (i) {
                          final show = i % labelStep == 0 || i == peakIndex;
                          final bold = i == selected || i == peakIndex;

                          return Expanded(
                            child: Text(
                              show ? _shortLabel(cols[i].label, kind) : '',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: AppTextStyles.style10.copyWith(
                                color: bold
                                    ? textColor
                                    : textColor.withValues(alpha: 0.6),
                                fontWeight:
                                bold ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ---------- Tanlangan ustun tafsiloti ----------
            if (selected != null) ...[
              SizedBox(height: 10.h),
              _detail(cols[selected], colorOf, unit, t),
            ],

            SizedBox(height: 12.h),

            // ---------- Legenda ----------
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12.w,
              runSpacing: 6.h,
              children: [
                for (final id in ids)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 150.w),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 5.r,
                          backgroundColor: colorOf(id),
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            names[id] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.style10.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 14.w, height: 2, color: _lineColor),
                    SizedBox(width: 4.w),
                    Text(
                      'Jami',
                      style: AppTextStyles.style10.copyWith(color: textColor),
                    ),
                  ],
                ),
              ],
            ),

            Divider(height: 20.h, color: textColor.withValues(alpha: 0.1)),

            // ---------- Umumiy ----------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: _summary(
                    'Jami:',
                    '${AllPechatBarChart.spaced(grandTotal)} $unit',
                    t,
                  ),
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: _summary(
                    'Pik:',
                    '${_shortLabel(cols[peakIndex].label, kind)} '
                        '(${AllPechatBarChart.spaced(totals[peakIndex])} '
                        '$unit)',
                    t,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _detail(
      _Col col,
      Color Function(int id) colorOf,
      String unit,
      ThemeClass t,
      ) {
    final rows = col.segs.where((s) => s.value > 0).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: t.text.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            col.label,
            style: AppTextStyles.style12.copyWith(
              color: t.text,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6.h),
          for (final s in rows)
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                children: [
                  CircleAvatar(radius: 5.r, backgroundColor: colorOf(s.id)),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.style10.copyWith(color: t.text),
                    ),
                  ),
                  Text(
                    '${AllPechatBarChart.spaced(s.value)} $unit',
                    style: AppTextStyles.style10.copyWith(
                      color: t.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 10.h, color: t.text.withValues(alpha: 0.1)),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Jami',
                  style: AppTextStyles.style10.copyWith(color: t.text),
                ),
              ),
              Text(
                '${AllPechatBarChart.spaced(col.total)} $unit',
                style: AppTextStyles.style10.copyWith(
                  color: _lineColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summary(String title, String value, ThemeClass t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTextStyles.style12.copyWith(color: t.text)),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style12.copyWith(
              color: t.text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------- Setka ----------
class _GridPainter extends CustomPainter {
  final Color color;

  _GridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height - size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => old.color != color;
}

// ---------- "Jami" chizig'i ----------
class _LinePainter extends CustomPainter {
  final List<int> totals;
  final int maxValue;
  final Color color;
  final Color ringColor;
  final double radius;
  final int? selected;
  final int peak;

  _LinePainter({
    required this.totals,
    required this.maxValue,
    required this.color,
    required this.ringColor,
    required this.radius,
    required this.selected,
    required this.peak,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (totals.isEmpty || maxValue <= 0) return;

    final n = totals.length;
    final w = size.width / n;

    final points = List<Offset>.generate(n, (i) {
      final x = w * i + w / 2;
      final y = size.height - size.height * totals[i] / maxValue;
      return Offset(x, y);
    });

    final line = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, line);

    final fill = Paint()..color = color;
    final ring = Paint()..color = ringColor;

    for (var i = 0; i < points.length; i++) {
      final big = i == selected || i == peak;
      final r = big ? radius * 1.5 : radius;

      canvas.drawCircle(points[i], r + 1.5, ring);
      canvas.drawCircle(points[i], r, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.totals != totals ||
          old.maxValue != maxValue ||
          old.selected != selected ||
          old.color != color ||
          old.ringColor != ringColor;
}