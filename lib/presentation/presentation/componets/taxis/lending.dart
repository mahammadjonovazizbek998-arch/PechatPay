import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/home/homle_cubit.dart';
import '../../../../logon/tasks/tasks_cubit.dart';
import '../dialog/debt_add_dialog.dart';

/// Eng kam va eng ko'p qarz summasi
const int _kMinDebt = 10000;
const int _kMaxDebt = 100000000; // 100 million

/// 50000 -> "50 000"
String _formatNumber(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

/// Faqat raqam qoldiradi, 100 000 000 dan oshirmaydi va probel bilan ajratadi.
/// Harf va belgilar (abc, -, ., ,) yozilmaydi, hammasi o'chirilsa maydon bo'sh qoladi.
class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');

    // Juda uzun kiritishdan himoya
    if (digits.length > 12) digits = digits.substring(0, 12);

    // int.parse boshidagi nollarni ham olib tashlaydi
    var value = int.parse(digits);
    if (value > _kMaxDebt) value = _kMaxDebt;

    final text = _formatNumber(value);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class DebtAddCard extends StatefulWidget {
  /// Haydovchi id si
  final int id;

  const DebtAddCard({super.key, required this.id});

  @override
  State<DebtAddCard> createState() => _DebtAddCardState();
}

class _DebtAddCardState extends State<DebtAddCard> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  static const List<int> _quickAmounts = [50000, 100000, 200000];

  bool _isRequesting = false;

  /// Tugma kamida bir marta bosilganmi (xato matni shundan keyin chiqadi)
  bool _submitted = false;

  @override
  void dispose() {
    _amountController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  int get _amount =>
      int.tryParse(_amountController.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  /// Summa to'g'rimi (10 000 dan kam emas)
  bool get _isValid => _amount >= _kMinDebt;

  /// Maydon tagida chiqadigan xato matni.
  /// Faqat tugma bosilgandan keyin chiqadi, shunga qadar null.
  String? get _errorText {
    if (!_submitted) return null;
    if (_amountController.text.isEmpty) return "Summani kiriting";
    if (_amount < _kMinDebt) {
      return "Eng kam summa: ${_formatNumber(_kMinDebt)} so'm";
    }
    return null;
  }

  void _addAmount(int value) {
    var total = _amount + value;
    if (total > _kMaxDebt) total = _kMaxDebt;
    final text = _formatNumber(total);
    setState(() {
      _amountController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _submit() {
    if (_isRequesting) return;

    // Tugma bosildi: endi xato matni ko'rinishi mumkin
    setState(() => _submitted = true);

    // Summa bo'sh yoki 10 000 dan kam bo'lsa, so'rov yuborilmaydi
    if (!_isValid) return;

    setState(() => _isRequesting = true);

    context.read<HomleCubit>().debts(
      widget.id,
      _amount,
      _commentController.text.trim(),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16.r),
    borderSide: BorderSide(color: color, width: 1.2),
  );

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    final borderColor = myTheme.text.withValues(alpha: 0.15);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
          margin: EdgeInsets.symmetric(vertical: 16.h),
          decoration: AppTextFormStyle.container(
            color: myTheme.unselctedCardColor.withValues(alpha: 0.7),
            borderColor: myTheme.text.withValues(alpha: 0.6),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sarlavha
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "BERILADIGAN SUMMA",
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

              // Summa maydoni
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [_ThousandsFormatter()],
                onChanged: (_) => setState(() {}),
                style: AppTextStyles.style16.copyWith(
                  color: myTheme.text,
                  fontWeight: FontWeight.w900,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: myTheme.cardColor,
                  // Bo'sh maydonda orqa fonda xira yozuv
                  hintText: "Summani kiriting",
                  hintStyle: AppTextStyles.style14.copyWith(
                    color: myTheme.text.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w500,
                  ),
                  errorText: _errorText,
                  errorStyle: AppTextStyles.style12.copyWith(
                    color: myTheme.logUot,
                  ),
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
                  enabledBorder: _border(borderColor),
                  focusedBorder: _border(myTheme.globalColor),
                  errorBorder: _border(myTheme.logUot),
                  focusedErrorBorder: _border(myTheme.logUot),
                ),
              ),
              SizedBox(height: 12.h),

              // Tezkor summalar
              Row(
                children: [
                  for (int i = 0; i < _quickAmounts.length; i++) ...[
                    Expanded(
                      child: SizedBox(
                        height: 40.h,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: myTheme.cardColor,
                            foregroundColor: myTheme.text,
                            side: BorderSide(color: borderColor, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: () => _addAmount(_quickAmounts[i]),
                          child: Text(
                            "+${_formatNumber(_quickAmounts[i])}",
                            style: AppTextStyles.style13.copyWith(
                              color: myTheme.text,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (i != _quickAmounts.length - 1) SizedBox(width: 8.w),
                  ],
                ],
              ),
              SizedBox(height: 16.h),

              // Izoh
              Text(
                "Izoh (ixtiyoriy)",
                style: AppTextStyles.style13.copyWith(
                  color: myTheme.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: _commentController,
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
                decoration: InputDecoration(
                  hintText: "Masalan: Yoqilg'i, ehtiyot qism...",
                  hintStyle: AppTextStyles.style14.copyWith(
                    color: myTheme.text.withValues(alpha: 0.4),
                  ),
                  filled: true,
                  fillColor: myTheme.cardColor,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  enabledBorder: _border(borderColor),
                  focusedBorder: _border(myTheme.globalColor),
                ),
              ),
            ],
          ),
        ),

        // Asosiy tugma
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: BlocConsumer<HomleCubit, HomleState>(
            listener: (context, homeState) {
              if (!_isRequesting) return;

              // Muvaffaqiyat: qarz yozildi
              if (homeState is HomleFinish &&
                  homeState.debtCreateResponse != null) {
                setState(() {
                  _isRequesting = false;
                  _submitted = false;
                  // Maydonlar tozalanadi, xato matni yo'qoladi
                  _amountController.clear();
                  _commentController.clear();
                });

                showDialog(
                  context: context,
                  builder: (_) => DebtAddDialog(
                    response: homeState.debtCreateResponse!,
                  ),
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
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  backgroundColor: myTheme.text,
                  foregroundColor: myTheme.cardColor,
                  disabledBackgroundColor: myTheme.text.withValues(alpha: 0.35),
                  disabledForegroundColor: myTheme.cardColor.withValues(
                    alpha: 0.7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                // Bosilganda summa tekshiriladi, xato bo'lsa matn chiqadi
                onPressed: _isRequesting ? null : _submit,
                child: _isRequesting
                    ? SizedBox(
                  height: 22.w,
                  width: 22.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: myTheme.cardColor,
                  ),
                )
                    : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 22.w),
                    SizedBox(width: 8.w),
                    Text(
                      "Yangi qarz yozish",
                      style: AppTextStyles.style14.copyWith(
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