
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/logon/home/homle_cubit.dart';
import 'package:pechat_pay/logon/login/login_cubit.dart';

import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';

class RejectionStampDialog extends StatefulWidget {
  const RejectionStampDialog({super.key});

  @override
  State<RejectionStampDialog> createState() => _RejectionStampDialogState();
}

class _RejectionStampDialogState extends State<RejectionStampDialog> {
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    String name(){
      final state=context.read<LoginCubit>().state;
      return state.token!.stampPauseHours.toString();
    }
    String  _openTimeText (){
      final state=context.read<HomleCubit>().state;
      final raw =   state.pechatCreateResponse?.data?.openTime ?? '';
      if (raw.isEmpty) return "—";

      // Matn ichidagi barcha sonlarni olamiz: "0 soat 59 daqiqa" -> [0, 59]
      final nums = RegExp(r'\d+')
          .allMatches(raw)
          .map((m) => int.parse(m.group(0)!))
          .toList();

      if (nums.length < 2) return raw; // kutilmagan format bo'lsa, o'zini ko'rsatamiz

      final hours = nums[0];
      final minutes = nums[1];

      if (hours == 0 && minutes == 0) return "1 daqiqadan kam";
      if (hours == 0) return "$minutes daqiqa";
      if (minutes == 0) return "$hours soat";
      return "$hours soat $minutes daqiqa";
    }
    return  AlertDialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 35.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      alignment: .center,
      icon: DecoratedBox(
        decoration: BoxDecoration(
          shape: .circle,border: BoxBorder.all(color: myTheme.rejectionStampDialog, width: 0.3),
          boxShadow: [
            BoxShadow(

              color: myTheme.rejectionStampDialog.withValues(alpha: 0.06),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: CircleAvatar(
          backgroundColor: myTheme.rejectionStampDialog.withValues(alpha: 0.06),
          radius: 32.r,
          child: Image.asset(
            "assets/img_27.png",
            width: 22.5.w,
            color: myTheme.rejectionStampDialog,
          ),
        ),
      ),
      title: Column(
        children: [
          Text(
            "Muhr berish cheklangan!",
            textAlign: .center,
            style: AppTextStyles.style18.copyWith(
              fontWeight: .bold,
              color: myTheme.text,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            textAlign: .center,
            "Ushbu haydovchi oxirgi ${name()} soat ichida muhr olgan.\nQoidalarga ko'ra takroriy muhr berish taqiqlanadi.",
            style: AppTextStyles.style12.copyWith(
              fontWeight: .w500,
              color: myTheme.unselctedColor,
            ),
          ),
        ],
      ),
      content: BlocBuilder<HomleCubit, HomleState>(
  builder: (context, state) {
    return Container(height: 130.h,
        decoration: AppTextFormStyle.container(
          color: myTheme.rejectionStampDialog.withValues(alpha: 0.06),
          borderColor: myTheme.rejectionStampDialog,
        ),
        padding: .symmetric(vertical: 14.h, horizontal: 14.w),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  textAlign: .center,
                  "Oxirgi muhr vaqti:",
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: .w500,
                    color: myTheme.unselctedColor,
                  ),
                ),
                Text(
                  textAlign: .center,
                  state.pechatCreateResponse!.data!.latestPechat.substring(0, state.pechatCreateResponse!.data!.latestPechat.length-3),
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: .bold,
                    color: myTheme.text,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  textAlign: .center,
                  "Filial:",
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: .w500,
                    color: myTheme.unselctedColor,
                  ),
                ),
                Text(
                  textAlign: .center,
                  context.read<LoginCubit>().state.token!.name,
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: .bold,
                    color: myTheme.text,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5.h),
            Divider(color: myTheme.unselctedColor.withValues(alpha: 0.3),),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  textAlign: .center,
                  "Qolgan kutish vaqti::",
                  style: AppTextStyles.style12.copyWith(
                    fontWeight: .w500,
                    color: myTheme.unselctedColor,
                  ),
                ),
                Container(
                  decoration: AppTextFormStyle.container(
                    color: myTheme.rejectionStampDialog,
                  ),
                  padding: .symmetric(vertical: 5.h, horizontal: 8.w),
                  child: Text(
                    _openTimeText(),
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.textColor,
                      fontWeight: .bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
  },
),
      actionsAlignment: .center,
      actions: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: 40.h,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: AppTextFormStyle.buttonStyle(
              background: myTheme.text,
              foreground: myTheme.textColor,
            ),
            child: Text("Davom etish", style: AppTextStyles.style14),
          ),
        ),
      ],
    );
  }
}
