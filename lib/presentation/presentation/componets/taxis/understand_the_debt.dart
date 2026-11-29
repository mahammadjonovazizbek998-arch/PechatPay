import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/home/homle_cubit.dart';
import '../../../../logon/tasks/tasks_cubit.dart';
import '../dialog/debt_pay_dialog.dart';


/// "97000" -> "97 000" ko'rinishida probel bilan ajratadi.
/// Harf va belgilar yozilmaydi, hammasi o'chirilsa maydon bo'sh qoladi.
class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    if (digits.length > 12) digits = digits.substring(0, 12);

    final text = _format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

String _format(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

class DebtPayCard extends StatefulWidget {
  /// Haydovchining mavjud (qolgan) qarzi, so'm
  final int totalDebt;

  /// Haydovchi id si
  final int id;

  const DebtPayCard({super.key, required this.totalDebt, required this.id});

  @override
  State<DebtPayCard> createState() => _DebtPayCardState();
}

class _DebtPayCardState extends State<DebtPayCard> {
  late final TextEditingController _controller;

  static const List<int> _quickAmounts = [30000, 50000];

  bool _isRequesting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  /// Qarz miqdori yangilansa (to'lovdan keyin), maydon ham yangilanadi
  @override
  void didUpdateWidget(covariant DebtPayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalDebt != widget.totalDebt) {
      _setAmount(widget.totalDebt);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _amount =>
      int.tryParse(_controller.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  int get _remaining {
    final r = widget.totalDebt - _amount;
    return r < 0 ? 0 : r;
  }

  bool get _canSubmit =>
      !_isRequesting && _amount > 0 && _amount <= widget.totalDebt;

  void _setAmount(int value) {
    // Qarzdan oshib ketmasligi uchun cheklaymiz
    final v = value > widget.totalDebt ? widget.totalDebt : value;
    final text = v <= 0 ? '' : _format(v);
    setState(() {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _submit() {
    if (!_canSubmit) return;

    setState(() => _isRequesting = true);

    context.read<HomleCubit>().debtsPay(widget.id, _amount);
  }

  OutlineInputBorder _border(Color color, {double width = 1.2}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    final green = myTheme.phonColor;
    final borderColor = myTheme.text.withValues(alpha: 0.15);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 14.h),
        // 1. Ma'lumot banneri
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: AppTextFormStyle.container(
            color: green.withValues(alpha: 0.08),
            borderColor: green.withValues(alpha: 0.3),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: green.withValues(alpha: 0.15),
                ),
                child: Icon(Icons.check_rounded, size: 16.w, color: green),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  "To'lov eng birinchi olingan qarzlardan boshlab navbat bilan avtomatik yopiladi .",
                  style: AppTextStyles.style13.copyWith(color: myTheme.text),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // 2. To'lanadigan summa kartasi
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: AppTextFormStyle.container(
            color: myTheme.cardColor,
            shadow: true,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TO'LANADIGAN SUMMA",
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    "so'mda",
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.text.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _controller,
                enabled: !_isRequesting,
                keyboardType: TextInputType.number,
                inputFormatters: [_ThousandsFormatter()],
                onChanged: (v) {
                  final value =
                      int.tryParse(v.replaceAll(RegExp(r'\D'), '')) ?? 0;
                  if (value > widget.totalDebt) {
                    _setAmount(widget.totalDebt);
                  } else {
                    setState(() {});
                  }
                },
                style: AppTextStyles.style16.copyWith(
                  color: myTheme.text,
                  fontWeight: FontWeight.w900,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: myTheme.cardColor,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        "so'm",
                        style: AppTextStyles.style14.copyWith(
                          color: myTheme.text.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                  enabledBorder: _border(green, width: 1.6),
                  focusedBorder: _border(green, width: 1.8),
                  disabledBorder: _border(borderColor),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  for (final value in _quickAmounts) ...[
                    GestureDetector(
                      onTap: _isRequesting
                          ? null
                          : () => _setAmount(_amount + value),
                      child: Container(
                        height: 40.h,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        alignment: Alignment.center,
                        decoration: AppTextFormStyle.container(
                          color: myTheme.cardColor,
                          borderColor: borderColor,
                          shadow: true,
                        ),
                        child: Text(
                          "+${_format(value)}",
                          style: AppTextStyles.style13.copyWith(
                            color: myTheme.text,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  Expanded(
                    child: GestureDetector(
                      onTap: _isRequesting
                          ? null
                          : () => _setAmount(widget.totalDebt),
                      child: Container(
                        height: 40.h,
                        alignment: Alignment.center,
                        decoration: AppTextFormStyle.container(
                          color: green.withValues(alpha: 0.15),
                          borderColor: green.withValues(alpha: 0.4),
                        ),
                        child: Text(
                          "To'liq uzish (${_format(widget.totalDebt)})",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.style13.copyWith(
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // 3. Xulosa: mavjud qarz va qoldiq
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: AppTextFormStyle.container(
            color: myTheme.unselctedCardColor.withValues(alpha: 0.7),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "MAVJUD QARZ",
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.text.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "${_format(widget.totalDebt)} so'm",
                    style: AppTextStyles.style16.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "TO'LOVDAN KEYIN QOLDIQ",
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.text.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${_format(_remaining)} so'm",
                        style: AppTextStyles.style16.copyWith(
                          color: myTheme.text,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (_remaining == 0 && _amount > 0) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: green.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            "To'liq yopildi",
                            style: AppTextStyles.style10.copyWith(
                              color: green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // 4. Tasdiqlash tugmasi (debtsPay ga ulangan)
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: BlocConsumer<HomleCubit, HomleState>(
            listener: (context, homeState) {
              if (!_isRequesting) return;

              // Muvaffaqiyat: qarz to'landi
              if (homeState is HomleFinish &&
                  homeState.debtPayResponse != null) {
                setState(() => _isRequesting = false);

                showDialog(
                  context: context,
                  builder: (_) => DebtPayDialog(response: homeState.debtPayResponse!,),
                  barrierDismissible: false,
                ).then((_) {
                  if (context.mounted) {
                    // 1. Profil balansini yangilash
                    context.read<TasksCubit>().show(widget.id, 1, null);
                    // 2. Bosh sahifa ma'lumotlarini yangilash
                    context.read<HomleCubit>().historyHomePage(1);
                    // 3. Cubit state-dagi response-ni tozalash
                    context.read<HomleCubit>().resetPechatResponse();
                  }
                });
              }
              // Xato
              else if (homeState is HomeError) {
                setState(() => _isRequesting = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      homeState.tokenErorrModel.message,
                      style: AppTextStyles.style14.copyWith(
                        color: myTheme.textColor,
                      ),
                    ),
                    backgroundColor: myTheme.logUot,
                  ),
                );
              }
            },
            builder: (context, homeState) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: green.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                onPressed: _canSubmit ? _submit : null,
                child: _isRequesting
                    ? SizedBox(
                  height: 22.w,
                  width: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
                    : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 22.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Qarzni to'lashni tasdiqlash",
                      style: AppTextStyles.style14.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}