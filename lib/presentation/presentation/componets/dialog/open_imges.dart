import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/logon/tasks/tasks_cubit.dart';


import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';

class OpenImges extends StatefulWidget {
  const OpenImges({super.key});

  @override
  State<OpenImges> createState() => _OpenImgesState();
}

class _OpenImgesState extends State<OpenImges> {
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    final Color soft = myTheme.text.withValues(alpha: 0.05);

    return Dialog(
      backgroundColor: myTheme.textColor,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: BlocBuilder<TasksCubit, TasksState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- Sarlavha ----------
                Row(
                  children: [
                    Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        "Haydovchi fotosurati",
                        style: AppTextStyles.style14.copyWith(
                          color: myTheme.text,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: soft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 18.w,
                          color: myTheme.text,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // ---------- Rasm ----------
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: soft),

                        Image.file(state.image!, fit: BoxFit.cover),

                        Positioned(
                          right: 8.r,
                          bottom: 8.r,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check,
                                  size: 12.w,
                                  color: const Color(0xFF22C55E),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  "Tasdiqlangan",
                                  style: AppTextStyles.style12.copyWith(
                                    color: Colors.white,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: myTheme.globalColor,
                            foregroundColor: myTheme.textColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, size: 18.w),
                          label: Text(
                            "Yopish",
                            style: AppTextStyles.style14.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
    );
  }
}
