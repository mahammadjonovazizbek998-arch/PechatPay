
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart';
import 'package:pechat_pay/data/repository/auth.dart';

import '../../../../data/driver_model/debt_history_response.dart';
import '../../../../data/get_it/get_it.dart';
import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/tasks/tasks_cubit.dart';

class DebtsOfOperations extends StatelessWidget {
  final DebtHistoryItem item;

  const DebtsOfOperations({
    super.key,
    required this.item,
  });

  String money(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ' ',
    );
  }

  String dateTime(DateTime? date) {
    if (date == null) return '';

    String two(int value) => value.toString().padLeft(2, '0');

    return '${two(date.day)}-${two(date.month)}-${date.year}, '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return item.isPayment
        ? paymentCard(myTheme,context)
        : debtCard(myTheme,context);
  }

  // -------------------------------------------------------
  // TO'LOV OCHILGAN HOLAT
  // -------------------------------------------------------

  Widget paymentCard(ThemeClass myTheme,BuildContext context) {
    final payment = item.payment!;

    final remaining = payment.debts.fold<int>(
      0,
          (sum, debt) => sum + debt.remainingAmount,
    );

    final color = myTheme.phonColor;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: myTheme.textColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TO'LOV SARLAVHASI
          Row(
            children: [
              Container(
                width: 38.w,
                height: 38.h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.check,
                  color: color,
                  size: 22.w,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "To'lov #${payment.id}",
                      style: AppTextStyles.style14.copyWith(
                        color: myTheme.text,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${AuthRepository.formatDate(payment.createdAt??DateTime.now())} • '
                          '${payment.receivedBy}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.style10.copyWith(
                        color: myTheme.text.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                "${money(payment.amount)} so'm",
                style: AppTextStyles.style13.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          _line(myTheme),

          // FILIAL VA OPERATOR
          _sectionTitle('FILIAL & OPERATOR', myTheme),

          _infoBox(
            child: Text(
              payment.receivedBy.isEmpty
                  ? "Operator ma'lumoti mavjud emas"
                  : payment.receivedBy,
              style: AppTextStyles.style10.copyWith(
                color: myTheme.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            myTheme: myTheme,
          ),

          SizedBox(height: 12.h),

          // FIFO TAQSIMOTI
          _sectionTitle(
            'QARZLAR TAQSIMOTI',
            myTheme,
          ),

          SizedBox(height: 7.h),

          if (payment.debts.isEmpty)
            _infoBox(
              myTheme: myTheme,
              child: Text(
                "Ushbu to'lovga bog'langan qarzlar mavjud emas",
                style: AppTextStyles.style10.copyWith(
                  color: myTheme.text,
                ),
              ),
            ),

          ...payment.debts.map((debt) {
            return _allocationCard(
              id: debt.id,
              amount: debt.appliedAmount,
              remaining: debt.remainingAmount,
              status: debt.status,
              myTheme: myTheme,
              color: color,
            );
          }),

          SizedBox(height: 10.h),

          // QOLGAN QARZ
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "USHBU TO'LOVDAN KEYIN QARZLAR QOLDIG'I",
                    style: AppTextStyles.style10.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  "${money(remaining)} so'm",
                  style: AppTextStyles.style13.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 34.h,
            child: ElevatedButton(
              style: AppTextFormStyle.buttonStyleBorder(
button: true,
                padding: true,
                background: myTheme.unselctedColor.withValues(
                  alpha: 0.15,
                ),
                foreground: myTheme.text,
              ),
              onPressed: () {
                sl<TasksCubit>().onTap(

                  sl<TasksCubit>().state.value,
                    sl<TasksCubit>().    state.hidingData,
                    sl<TasksCubit>().   state.rapidOperations,
                    null,
                    sl<TasksCubit>(). state.type, sl<TasksCubit>().state.debt,
                    sl<TasksCubit>().state.isDebt
                );
              },
              child: Row(
                mainAxisSize: .min,
                children: [
                  Icon(
                    Icons.keyboard_arrow_up,
                    size: 18.w,
                    color: myTheme.text,
                  ),
                  Text(
                    " Yopish",
                    style: AppTextStyles.style14.copyWith(
                      color: myTheme.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // QARZ OCHILGAN HOLAT
  // -------------------------------------------------------

  Widget debtCard(ThemeClass myTheme,BuildContext context) {
    final debt = item.debt!;

    final color = debt.remainingAmount > 0
        ? myTheme.logUot
        : myTheme.phonColor;

    final status = debt.remainingAmount > 0
        ? "FAOL QARZ"
        : "TO'LIQ YOPILGAN";

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: myTheme.textColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // QARZ SARLAVHASI
          Row(
            children: [
              Container(
                width: 38.w,
                height: 38.h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.add,
                  color: color,
                  size: 22.w,
                ),
              ),
              SizedBox(width: 10.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Qarz #${debt.id}",
                          style: AppTextStyles.style14.copyWith(
                            color: myTheme.text,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: _badge(status, color, myTheme),
                        ),
                      ],
                    ),
                    Text(
                      '${AuthRepository.formatDate(debt.createdAt??DateTime.now())} • '
                          '${debt.createdBy}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.style10.copyWith(
                        color: myTheme.text.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 5.w),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(debt.remainingAmount),
                    style: AppTextStyles.style14.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "so'm",
                    style: AppTextStyles.style10.copyWith(
                      color: color,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 12.h),
          _line(myTheme),

          // QARZ SUMMALARI
          _sectionTitle('QARZ MA\'LUMOTLARI', myTheme),

          _infoBox(
            myTheme: myTheme,
            child: Column(
              children: [
                _amountRow(
                  "Berilgan summa",
                  debt.totalAmount,
                  myTheme,
                ),
                SizedBox(height: 7.h),
                _amountRow(
                  "To'langan summa",
                  debt.paidAmount,
                  myTheme,
                ),
                SizedBox(height: 7.h),
                _amountRow(
                  "Qolgan qarz",
                  debt.remainingAmount,
                  myTheme,
                  color: color,
                ),
              ],
            ),
          ),

          SizedBox(height: 12.h),

          // QARZGA QILINGAN TO'LOVLAR
          Row(
            children: [
              Expanded(
                child: _sectionTitle(
                  'USHBU QARZGA QILINGAN TO\'LOVLAR',
                  myTheme,
                ),
              ),
              _badge(
                "${debt.payments.length} ta to'lov",
                color,
                myTheme,
              ),
            ],
          ),

          SizedBox(height: 7.h),

          if (debt.payments.isEmpty)
            _infoBox(
              myTheme: myTheme,
              child: Text(
                "Hozircha to'lov amalga oshirilmagan",
                style: AppTextStyles.style10.copyWith(
                  color: myTheme.text,
                ),
              ),
            ),

          ...debt.payments.map((payment) {
            return _debtPaymentCard(
              payment: payment,
              myTheme: myTheme,
              color: color,
            );
          }),

          // IZOH
          if ((debt.note ?? '').trim().isNotEmpty) ...[
            SizedBox(height: 12.h),
            _sectionTitle('IZOH / MAQSAD', myTheme),
            _infoBox(
              myTheme: myTheme,
              child: Text(
                debt.note!,
                style: AppTextStyles.style10.copyWith(
                  color: myTheme.text,
                ),
              ),
            ),
          ],

          SizedBox(height: 10.h),

          // PASTKI HOLAT
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "QARZ HOLATI",
                    style: AppTextStyles.style10.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  status,
                  style: AppTextStyles.style10.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 34.h,
            child: ElevatedButton(
              style: AppTextFormStyle.buttonStyleBorder(
                button: true,
                padding: true,
                background: myTheme.unselctedColor.withValues(
                  alpha: 0.15,
                ),
                foreground: myTheme.text,
              ),
              onPressed: () {
                sl<TasksCubit>().onTap(

                    sl<TasksCubit>().state.value,
                    sl<TasksCubit>().    state.hidingData,
                    sl<TasksCubit>().   state.rapidOperations,
                    null,
                    sl<TasksCubit>(). state.type, sl<TasksCubit>().state.debt,
                    sl<TasksCubit>().state.isDebt
                );
              },
              child: Row(
                mainAxisSize: .min,
                children: [
                  Icon(
                    Icons.keyboard_arrow_up,
                    size: 18.w,
                    color: myTheme.text,
                  ),
                  Text(
                    " Yopish",
                    style: AppTextStyles.style14.copyWith(
                      color: myTheme.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // YORDAMCHI WIDGETLAR
  // -------------------------------------------------------

  Widget _allocationCard({
    required int id,
    required int amount,
    required int remaining,
    required String status,
    required ThemeClass myTheme,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 9.h,
      ),
      decoration: BoxDecoration(
        color: myTheme.unselctedColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: Row(
        children: [
          _numberBadge("#$id", color),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Qarz #$id ga",
                  style: AppTextStyles.style10.copyWith(
                    color: myTheme.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  remaining == 0
                      ? "To'liq yopildi"
                      : "${money(remaining)} so'm qoldiq",
                  style: AppTextStyles.style8.copyWith(
                    color: myTheme.text.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${money(amount)} so'm",
                style: AppTextStyles.style10.copyWith(
                  color: myTheme.text,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                status.isEmpty ? "To'landi" : status,
                style: AppTextStyles.style8.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _debtPaymentCard({
    required HistoryDebtPayment payment,
    required ThemeClass myTheme,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 9.h,
      ),
      decoration: BoxDecoration(
        color: myTheme.unselctedColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: Row(
        children: [
          _numberBadge(
            "#${payment.id}",
            color,
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "To'lov #${payment.id}",
                  style: AppTextStyles.style10.copyWith(
                    color: myTheme.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "${dateTime(payment.createdAt)} • "
                      "${payment.receivedBy}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.style8.copyWith(
                    color: myTheme.text.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 5.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${money(payment.appliedAmount)} so'm",
                style: AppTextStyles.style10.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Yopildi",
                style: AppTextStyles.style8.copyWith(
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, ThemeClass myTheme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        title,
        style: AppTextStyles.style10.copyWith(
          color: myTheme.text.withValues(alpha: 0.85),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoBox({
    required Widget child,
    required ThemeClass myTheme,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(9.w),
      decoration: BoxDecoration(
        color: myTheme.unselctedColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: child,
    );
  }

  Widget _amountRow(
      String title,
      int amount,
      ThemeClass myTheme, {
        Color? color,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.style10.copyWith(
            color: myTheme.text,
          ),
        ),
        Text(
          "${money(amount)} so'm",
          style: AppTextStyles.style10.copyWith(
            color: color ?? myTheme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _badge(
      String text,
      Color color,
      ThemeClass myTheme,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 7.w,
        vertical: 3.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        text,
        style: AppTextStyles.style8.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _numberBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(7.r),
      ),
      child: Text(
        text,
        style: AppTextStyles.style10.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _line(ThemeClass myTheme) {
    return Container(
      height: 1,
      color: myTheme.text.withValues(alpha: 0.08),
      margin: EdgeInsets.only(bottom: 10.h),
    );
  }
}
