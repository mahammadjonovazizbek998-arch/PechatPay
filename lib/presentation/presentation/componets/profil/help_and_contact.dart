import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pechat_pay/data/repository/auth.dart';
import 'package:pechat_pay/data/style/text_form_style.dart';
import 'package:pechat_pay/logon/profil/profil_cubit.dart';

import '../../../../data/get_it/get_it.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../list_tile.dart';

class HelpAndContact extends StatefulWidget {
  const HelpAndContact({super.key});

  @override
  State<HelpAndContact> createState() => _HelpAndContactState();
}

class _HelpAndContactState extends State<HelpAndContact> {
  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    sl<ProfilCubit>().contact();
  }

  AuthRepository authRepository = AuthRepository();
  double get shortestSide => MediaQuery.sizeOf(context).shortestSide;

  bool get isPhone => shortestSide < 600;

  bool get isSmallTablet => shortestSide >= 600 && shortestSide < 790;

  bool get isTablet => shortestSide >= 790;
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        backgroundColor: myTheme.globalBackgroundColor,
        title: Column(
          mainAxisAlignment: .start,
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Text(
              textAlign: .start,
              "Yordam va aloqa",
              style: AppTextStyles.style18.copyWith(
                fontWeight: .bold,
                color: myTheme.text,
              ),
            ),
            Text(
              textAlign: .start,
              "Texnik ko'mak & Dasturchilar",
              style: AppTextStyles.style10.copyWith(
                fontWeight: .w400,
                color: myTheme.text.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
      body:isPhone?isPhoneHelpAndContact():isPhone?isPhoneHelpAndContact():isSmallTabletHelpAndContact() ,
    );
  }
}
// ignore: camel_case_types
class isPhoneHelpAndContact extends StatefulWidget {
  const isPhoneHelpAndContact({super.key});

  @override
  State<isPhoneHelpAndContact> createState() => _isPhoneHelpAndContactState();
}

// ignore: camel_case_types
class _isPhoneHelpAndContactState extends State<isPhoneHelpAndContact> {
  AuthRepository authRepository = AuthRepository();
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return SafeArea(
      child: BlocBuilder<ProfilCubit, ProfilState>(
        builder: (context, state) {
          if (state is ProfilLoding) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else if (state is ProfilFinish && state.contact == null) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else if (state is ProfilError) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: .symmetric(horizontal: 16.h),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.globalColor,
                            shadow: true,
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 0.h,
                                right: 0.w,
                                child: Image.asset(
                                  "assets/img_8.png",
                                  width: 91.67.w,
                                  height: 80.33.h,
                                ),
                              ),
                              Padding(
                                padding: .symmetric(vertical: 16.h),
                                child: ListTileWidget(
                                  color: myTheme.unselctedColor,
                                  selected: Text(
                                    textAlign: .start,
                                    "PechatPay Dev Team",
                                    style: AppTextStyles.style16.copyWith(
                                      fontWeight: .bold,
                                      color: myTheme.textColor,
                                    ),
                                  ),
                                  unselected: Text(
                                    textAlign: .start,
                                    "Tizim xatoliklari va yangi takliflar bo'yicha to'g'ridan-to'g'ri bog'laning.",
                                    style: AppTextStyles.style12.copyWith(
                                      fontWeight: .w500,
                                      color: myTheme.textColor.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                  leading: ContainerWidget(
                                    vertical: 50.h,
                                    horizontal: 48.w,
                                    assets: "assets/img_9.png",
                                    assetsHorizontal: 19.75.w,
                                    assetsVertical: 20.5.h,
                                    assetsColor: myTheme.textColor,
                                    boxDecoration: AppTextFormStyle.container(
                                      borderColor: myTheme.textColor,
                                      color: myTheme.globalColor.withValues(
                                        alpha: 0.01,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_10.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " DASTURCHI BILAN TO'G'RIDAN-TO'G'RI ALOQA",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              if (state.contact!.data.telegram != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.openLink(
                                          state.contact!.data.telegram
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        " Shaxsiy chat",
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telegaram raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/telegram.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.phone != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.callNumber(
                                          state.contact!.data.phone
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        AuthRepository.formatUzbekPhone(
                                          state.contact!.data.phone
                                              .toString(),
                                        ),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telfon raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_12.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.phonColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.phonColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.email != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.sendEmail(
                                          to: state.contact!.data.email.toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        state.contact!.data.email.toString(),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Texnik hujjatlar va takliflar",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_13.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_14.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " TIZIM PARAMETRLARI",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  mainAxisAlignment: .spaceBetween,
                                  children: [
                                    Text(
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                      textAlign: .start,
                                      "Dastur versiyasi",
                                      style: AppTextStyles.style13.copyWith(
                                        fontWeight: .w500,
                                        color: myTheme.text.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      textAlign: .start,
                                      "v1.0.4 (Build 240)",
                                      style: AppTextStyles.style14.copyWith(
                                        fontWeight: .bold,
                                        color: myTheme.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                    ],
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
// ignore: camel_case_types
class isSmallTabletHelpAndContact extends StatefulWidget {
  const isSmallTabletHelpAndContact({super.key});

  @override
  State<isSmallTabletHelpAndContact> createState() => _isSmallTabletHelpAndContactState();
}

// ignore: camel_case_types
class _isSmallTabletHelpAndContactState extends State<isSmallTabletHelpAndContact> {
  AuthRepository authRepository = AuthRepository();
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return SafeArea(
      child: BlocBuilder<ProfilCubit, ProfilState>(
        builder: (context, state) {
          if (state is ProfilLoding) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else if (state is ProfilFinish && state.contact == null) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else if (state is ProfilError) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: .symmetric(horizontal: 30.w),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.globalColor,
                            shadow: true,
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 0.h,
                                right: 0.w,
                                child: Image.asset(
                                  "assets/img_8.png",
                                  width: 91.67.w,
                                  height: 80.33.h,
                                ),
                              ),
                              Padding(
                                padding: .symmetric(vertical: 16.h),
                                child: ListTileWidget(
                                  color: myTheme.unselctedColor,
                                  selected: Text(
                                    textAlign: .start,
                                    "PechatPay Dev Team",
                                    style: AppTextStyles.style16.copyWith(
                                      fontWeight: .bold,
                                      color: myTheme.textColor,
                                    ),
                                  ),
                                  unselected: Text(
                                    textAlign: .start,
                                    "Tizim xatoliklari va yangi takliflar bo'yicha to'g'ridan-to'g'ri bog'laning.",
                                    style: AppTextStyles.style12.copyWith(
                                      fontWeight: .w500,
                                      color: myTheme.textColor.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                  leading: ContainerWidget(
                                    vertical: 50.h,
                                    horizontal: 48.w,
                                    assets: "assets/img_9.png",
                                    assetsHorizontal: 19.75.w,
                                    assetsVertical: 20.5.h,
                                    assetsColor: myTheme.textColor,
                                    boxDecoration: AppTextFormStyle.container(
                                      borderColor: myTheme.textColor,
                                      color: myTheme.globalColor.withValues(
                                        alpha: 0.01,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_10.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " DASTURCHI BILAN TO'G'RIDAN-TO'G'RI ALOQA",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              if (state.contact!.data.telegram != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.openLink(
                                          state.contact!.data.telegram
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        " Shaxsiy chat",
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telegaram raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/telegram.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.phone != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.callNumber(
                                          state.contact!.data.phone
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        AuthRepository.formatUzbekPhone(
                                          state.contact!.data.phone
                                              .toString(),
                                        ),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telfon raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_12.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.phonColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.phonColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.email != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.sendEmail(
                                          to: state.contact!.data.email.toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        state.contact!.data.email.toString(),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Texnik hujjatlar va takliflar",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_13.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_14.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " TIZIM PARAMETRLARI",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  mainAxisAlignment: .spaceBetween,
                                  children: [
                                    Text(
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                      textAlign: .start,
                                      "Dastur versiyasi",
                                      style: AppTextStyles.style13.copyWith(
                                        fontWeight: .w500,
                                        color: myTheme.text.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      textAlign: .start,
                                      "v1.0.4 (Build 240)",
                                      style: AppTextStyles.style14.copyWith(
                                        fontWeight: .bold,
                                        color: myTheme.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                    ],
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

// ignore: camel_case_types
class isTabletHelpAndContact extends StatefulWidget {
  const isTabletHelpAndContact({super.key});

  @override
  State<isTabletHelpAndContact> createState() => _isTabletHelpAndContactState();
}

// ignore: camel_case_types
class _isTabletHelpAndContactState extends State<isTabletHelpAndContact> {
  AuthRepository authRepository = AuthRepository();
  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return SafeArea(
      child: BlocBuilder<ProfilCubit, ProfilState>(
        builder: (context, state) {
          if (state is ProfilLoding) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else if (state is ProfilFinish && state.contact == null) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else if (state is ProfilError) {
            return Center(
              child: Text(
                "Ma'lumot topilmadi",
                style: AppTextStyles.style14.copyWith(color: myTheme.text),
              ),
            );
          } else {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: .symmetric(horizontal: 40.w),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.globalColor,
                            shadow: true,
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 0.h,
                                right: 0.w,
                                child: Image.asset(
                                  "assets/img_8.png",
                                  width: 91.67.w,
                                  height: 80.33.h,
                                ),
                              ),
                              Padding(
                                padding: .symmetric(vertical: 16.h),
                                child: ListTileWidget(
                                  color: myTheme.unselctedColor,
                                  selected: Text(
                                    textAlign: .start,
                                    "PechatPay Dev Team",
                                    style: AppTextStyles.style16.copyWith(
                                      fontWeight: .bold,
                                      color: myTheme.textColor,
                                    ),
                                  ),
                                  unselected: Text(
                                    textAlign: .start,
                                    "Tizim xatoliklari va yangi takliflar bo'yicha to'g'ridan-to'g'ri bog'laning.",
                                    style: AppTextStyles.style12.copyWith(
                                      fontWeight: .w500,
                                      color: myTheme.textColor.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                  leading: ContainerWidget(
                                    vertical: 50.h,
                                    horizontal: 48.w,
                                    assets: "assets/img_9.png",
                                    assetsHorizontal: 19.75.w,
                                    assetsVertical: 20.5.h,
                                    assetsColor: myTheme.textColor,
                                    boxDecoration: AppTextFormStyle.container(
                                      borderColor: myTheme.textColor,
                                      color: myTheme.globalColor.withValues(
                                        alpha: 0.01,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_10.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " DASTURCHI BILAN TO'G'RIDAN-TO'G'RI ALOQA",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              if (state.contact!.data.telegram != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.openLink(
                                          state.contact!.data.telegram
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        "Shaxsiy chat",
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telegaram raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/telegram.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.phone != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.callNumber(
                                          state.contact!.data.phone
                                              .toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        AuthRepository.formatUzbekPhone(
                                          state.contact!.data.phone
                                              .toString(),
                                        ),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Telfon raqam orqali bog'laning",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_12.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.phonColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.phonColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                              if (state.contact!.data.email != null) ...[
                                Padding(
                                  padding: .symmetric(horizontal: 12.w),
                                  child: DecoratedBox(
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.globalBackgroundColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: ListTileWidget(
                                      peding: true,
                                      color: myTheme.unselctedColor,
                                      onTap: () {
                                        authRepository.sendEmail(
                                          to: state.contact!.data.email.toString(),
                                        );
                                      },

                                      selected: Text(
                                        textAlign: .start,
                                        state.contact!.data.email.toString(),
                                        style: AppTextStyles.style14.copyWith(
                                          fontWeight: .bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                        textAlign: .start,
                                        "Texnik hujjatlar va takliflar",
                                        style: AppTextStyles.style13.copyWith(
                                          fontWeight: .w500,
                                          color: myTheme.text.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: "assets/img_13.png",
                                        assetsHorizontal: 16.75.w,
                                        assetsVertical: 17.5.h,
                                        assetsColor: myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.globalColor
                                              .withValues(alpha: 0.09),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            children: [
                              SizedBox(height: 16.h),

                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/img_14.png",
                                      width: 13.w,
                                    ),
                                    Text(
                                      " TIZIM PARAMETRLARI",
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Padding(
                                padding: .symmetric(horizontal: 12.w),
                                child: Row(
                                  mainAxisAlignment: .spaceBetween,
                                  children: [
                                    Text(
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                      textAlign: .start,
                                      "Dastur versiyasi",
                                      style: AppTextStyles.style13.copyWith(
                                        fontWeight: .w500,
                                        color: myTheme.text.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      textAlign: .start,
                                      "v1.0.4 (Build 240)",
                                      style: AppTextStyles.style14.copyWith(
                                        fontWeight: .bold,
                                        color: myTheme.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                    ],
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

