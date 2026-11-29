import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:pechat_pay/logon/tasks/tasks_cubit.dart';
import 'package:pechat_pay/presentation/presentation/componets/smart_refresher_widget.dart';
import 'package:pechat_pay/presentation/presentation/componets/taxis/debts_of_operations.dart';
import 'package:pechat_pay/presentation/presentation/componets/taxis/repid_operations.dart';
import 'package:pechat_pay/presentation/presentation/componets/taxis/understand_the_debt.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../../data/repository/auth.dart';

import '../../../../data/style/text_form_style.dart';
import '../../../../data/style/text_style.dart';
import '../../../../data/theme/theme_class.dart';
import '../../../../logon/home/homle_cubit.dart';
import '../dialog/open_imges.dart';
import '../list_tile.dart';
import 'cash.dart';
import 'driver_add_edit.dart';
import 'history_of_operations.dart';
import 'lending.dart';

class IssuingASealPeges extends StatefulWidget {
  final Color color;
  final int id;
  final String? carNumber;

  const IssuingASealPeges({
    super.key,
    required this.color,
    required this.id,
    required this.carNumber,
  });

  @override
  State<IssuingASealPeges> createState() => _IssuingASealPegesState();
}

class _IssuingASealPegesState extends State<IssuingASealPeges> {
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
        title: Text(
          textAlign: .start,
          "Haydovchi Profili",
          style: AppTextStyles.style18.copyWith(
            fontWeight: .bold,
            color: myTheme.text,
          ),
        ),
      ),

      body: SafeArea(
        child: isPhone
            ? isPhoneIssuingAselPeges(
                color: widget.color,
                id: widget.id,
                carNumber: widget.carNumber,
              )
            : isSmallTablet
            ? isSmallTableteIssuingAselPeges(
                color: widget.color,
                id: widget.id,
                carNumber: widget.carNumber,
              )
            : isTabletTableteIssuingAselPeges(
                color: widget.color,
                id: widget.id,
                carNumber: widget.carNumber,
              ),
      ),
    );
  }
}

// ignore: camel_case_types
class isPhoneIssuingAselPeges extends StatefulWidget {
  final Color color;
  final int id;
  final String? carNumber;

  const isPhoneIssuingAselPeges({
    super.key,
    required this.color,
    required this.id,
    this.carNumber,
  });

  @override
  State<isPhoneIssuingAselPeges> createState() =>
      _isPhoneIssuingAselPegesState();
}

// ignore: camel_case_types
class _isPhoneIssuingAselPegesState extends State<isPhoneIssuingAselPeges> {
  AuthRepository authRepository = AuthRepository();
  late final RefreshController _refreshController;

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksCubit>().show(widget.id, 1, widget.carNumber);
    });
    _refreshController = RefreshController(initialRefresh: false);
  }



  bool isLoadingShown = false;
  Future<void> _onRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.showHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }
  Future<void> _debtsOnRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.debtsShowHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  Future<void> _debtsOnLoading() async {
    final cubit = context.read<TasksCubit>();
    final model = cubit.state.debtHistoryResponse;

    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }

    try {
      await cubit.debtsShowHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  Future<void> _onLoading() async {

    final cubit = context.read<TasksCubit>();
    final model = cubit.state.driverHistoryResponse;
    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }
    try {
      await cubit.showHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  String getInitials(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return "P";
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    } else if (parts.length == 1) {
      final name = parts[0];
      return name
          .substring(0, name.length >= 2 ? 2 : name.length)
          .toUpperCase();
    }
    return "P";
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return BlocConsumer<TasksCubit, TasksState>(
      builder: (context, state) {
        if (state is TasksError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.tokenErorrModel.message,
                  style: AppTextStyles.style12,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksCubit>().show(
                      widget.id,
                      1,
                      widget.carNumber,
                    );
                  },
                  child: const Text("Qayta urinish"),
                ),
              ],
            ),
          );
        }
        if (state is TasksLoding) {
          if (state.driverDetailData != null &&
              state.driverHistoryResponse == null) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else {
            return const SizedBox();
          }
        }
        else if (state is TasksFinish && state.driverDetailData != null|| state is TasksLightLoad) {
          return AppSmartRefresher(
            onLoading: () =>
            state.isDebt ? _debtsOnLoading() : _onLoading(),
            onRefresh: () =>
            state.isDebt ? _debtsOnRefresh() : _onRefresh(),
            controller: _refreshController,
            child: CustomScrollView(
              slivers: [
                // === 1. Haydovchi ma'lumotlari ===
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Container(
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTileWidget(
                                selected: Text(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  state.driverDetailData?.driver.name ?? "",
                                  style: AppTextStyles.style16.copyWith(
                                    color: myTheme.text,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                unselected: Text(
                                  AuthRepository.formatUzbekPhone(
                                    state.driverDetailData?.driver.phone ??
                                        "901234567",
                                  ),
                                  style: AppTextStyles.style12.copyWith(
                                    color: myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),
                                leading: null,
                                leading1: state.driverDetailData?.driver
                                    .avatarUrl ==
                                    null
                                    ? CircleAvatar(
                                  radius: 28.r,
                                  backgroundColor: widget.color,
                                  child: Text(
                                    getInitials(
                                      state.driverDetailData?.driver.name,
                                    ),
                                    style: AppTextStyles.style14.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: myTheme.textColor,
                                    ),
                                  ),
                                )
                                    : state is TasksLightLoad
                                    ? CircleAvatar(
                                  backgroundColor: myTheme.globalColor
                                      .withValues(alpha: 0.1),
                                  radius: 40.r,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: myTheme.globalColor,
                                    ),
                                  ),
                                )
                                    : state.image != null
                                    ? GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      requestFocus: false,
                                      builder: (context) {
                                        return OpenImges();
                                      },
                                    );
                                  },
                                  child: CircleAvatar(
                                    backgroundImage: FileImage(
                                      state.image!,
                                      scale: 1,
                                    ),
                                    radius: 40.r,
                                  ),
                                )
                                    : CircleAvatar(
                                  backgroundColor: myTheme
                                      .globalColor
                                      .withValues(alpha: 0.1),
                                  radius: 40.r,
                                  child: const Icon(
                                      Icons.person_2_outlined),
                                ),
                                trailing: GestureDetector(
                                  onTap: () {
                                    authRepository.callNumber(
                                      state.driverDetailData!.driver.phone,
                                    );
                                  },
                                  child: CircleAvatar(
                                    radius: 20.r,
                                    backgroundColor: myTheme.unselctedCardColor
                                        .withValues(alpha: 0.5),
                                    child: Image.asset(
                                      "assets/img_23.png",
                                      height: 17.h,
                                      width: 17.w,
                                      color: myTheme.globalColor,
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10.h,
                                  horizontal: 14.w,
                                ),
                                margin: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 6.h,
                                ),
                                decoration: AppTextFormStyle.container(
                                  color: myTheme.unselctedCardColor
                                      .withValues(alpha: 0.7),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16.w,
                                          color: myTheme.text,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          "Ro'yxatdan o'tgan:\n ${AuthRepository.formatDate(state.driverDetailData!.driver.createdAt!)}",
                                          style: AppTextStyles.style13.copyWith(
                                            color: myTheme.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      height: 28.h,
                                      width: 122.w,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                        BorderRadius.circular(8.r),
                                        border: Border.all(
                                          width: 2.w,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            alignment: Alignment.center,
                                            height: 28.h,
                                            width: 30.w,
                                            decoration: BoxDecoration(
                                              color: myTheme.unselctedColor
                                                  .withValues(alpha: 0.3),
                                              border: Border(
                                                right: BorderSide(
                                                  color: myTheme.unselctedColor,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              state.driverDetailData!.driver
                                                  .carNumber
                                                  .substring(0, 2),
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                color: myTheme.text,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            AuthRepository.formatUzbekCarNumber(
                                              state.driverDetailData!.driver
                                                  .carNumber,
                                            ),
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.text,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            textAlign: TextAlign.left,
                                            "uz",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.globalColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: SizedBox(
                                  height: 38.h,
                                  width: MediaQuery.of(context).size.width,
                                  child: ElevatedButton(
                                    style:
                                    AppTextFormStyle.buttonStyleBorder(
                                      background: myTheme.unselctedCardColor,
                                      foreground: myTheme.text,
                                    ),
                                    onPressed: () {
                                      final tasksCubit =
                                      context.read<TasksCubit>();
                                      final homleCubit =
                                      context.read<HomleCubit>();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DriverAddEdit(
                                            driverName: state
                                                .driverDetailData!
                                                .driver
                                                .name,
                                            driverPhoneNumber: state
                                                .driverDetailData!
                                                .driver
                                                .phone,
                                            licensePlate: state
                                                .driverDetailData!
                                                .driver
                                                .carNumber,
                                            id: widget.id,
                                            unpaidPechatsCount: state
                                                .driverDetailData!
                                                .driver
                                                .unpaidPechatsCount
                                                .toString(),
                                            unpaidPechatsSum: state
                                                .driverDetailData!
                                                .driver
                                                .unpaidPechatsSum
                                                .toString(),
                                          ),
                                        ),
                                      ).then((_) {
                                        tasksCubit.show(
                                          widget.id,
                                          1,
                                          widget.carNumber,
                                        );
                                        homleCubit.historyHomePage(1);
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit_outlined, size: 18.w),
                                        Text(
                                          " Haydovchini tahrirlash",
                                          style: AppTextStyles.style14,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 16.h, horizontal: 16.w),
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTileWidget2(
                                padding: true,
                                title: Text(
                                  "Muhrlar balansi",
                                  style: AppTextStyles.style14.copyWith(
                                    color: myTheme.text,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                subtitle: Text(
                                  "Haydovchining joriy hisobi",
                                  style: AppTextStyles.style10.copyWith(
                                    color:
                                    myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 36.r,
                                  horizontal: 36.r,
                                  assets: "assets/img_41.png",
                                  assetsColor: myTheme.globalColor,
                                  assetsHorizontal: 16.r,
                                  assetsVertical: 16.r,
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.globalColor
                                        .withValues(alpha: 0.5),
                                    color: myTheme.globalColor
                                        .withValues(alpha: 0.05),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Divider(
                                color: myTheme.text.withValues(alpha: 0.2),
                                height: 1.w,
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "QOLGAN MUHRLAR",
                                    style: AppTextStyles.style12.copyWith(
                                      color: myTheme.text
                                          .withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    "UMUMIY QIYMAT",
                                    style: AppTextStyles.style12.copyWith(
                                      color: myTheme.text
                                          .withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        state.driverDetailData!.driver
                                            .unpaidPechatsCount
                                            .toString(),
                                        style: AppTextStyles.style22.copyWith(
                                          color: myTheme.text,
                                        ),
                                      ),
                                      Text(
                                        " ta",
                                        style: AppTextStyles.style16.copyWith(
                                          color: myTheme.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        AuthRepository.formatSum(
                                          state.driverDetailData!.driver
                                              .unpaidPechatsSum
                                              .toString(),
                                        ),
                                        style: AppTextStyles.style22.copyWith(
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                      Text(
                                        " so'm",
                                        style: AppTextStyles.style16.copyWith(
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10.h,
                                  horizontal: 14.w,
                                ),
                                margin: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: AppTextFormStyle.container(
                                  color: myTheme.unselctedCardColor
                                      .withValues(alpha: 0.7),
                                ),
                                child: IntrinsicHeight(
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Jami berilgan",
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                color: myTheme.text
                                                    .withValues(alpha: 0.9),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              "${state.driverDetailData!.driver.totalPechatsCount} ta",
                                              style: AppTextStyles.style16
                                                  .copyWith(
                                                color: myTheme.text,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      VerticalDivider(
                                        color: myTheme.text
                                            .withValues(alpha: 0.2),
                                        width: 1.w,
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Naqdlashtirilgan",
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                color: myTheme.text
                                                    .withValues(alpha: 0.9),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              "${state.driverDetailData!.driver.paidPechatsCount} ta",
                                              style: AppTextStyles.style16
                                                  .copyWith(
                                                color: myTheme.text,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Divider(
                                color: myTheme.text.withValues(alpha: 0.2),
                                height: 1.w,
                              ),
                              SizedBox(height: 16.h),
                              ListTileWidget2(
                                padding: true,
                                title: Text(
                                  "Qarz balansi",
                                  style: AppTextStyles.style14.copyWith(
                                    color: myTheme.text,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                subtitle: Text(
                                  "To'lov holati hisoboti",
                                  style: AppTextStyles.style10.copyWith(
                                    color:
                                    myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 36.r,
                                  horizontal: 36.r,
                                  assets: "assets/dollar.png",
                                  assetsColor: myTheme.logUot,
                                  assetsHorizontal: 16.r,
                                  assetsVertical: 16.r,
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.logUot
                                        .withValues(alpha: 0.5),
                                    color: myTheme.logUot
                                        .withValues(alpha: 0.05),
                                  ),
                                ),
                                trailing: ContainerWidget(
                                  text: Text(
                                    state.driverDetailData?.debt
                                        .remainingAmount !=
                                        0
                                        ? "Qarzdorlik bor"
                                        : "Qarzdorlik yo'q",
                                    style: AppTextStyles.style10.copyWith(
                                      color: myTheme.logUot,
                                    ),
                                  ),
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.logUot
                                        .withValues(alpha: 0.5),
                                    color: myTheme.logUot
                                        .withValues(alpha: 0.05),
                                  ),
                                  vertical: 20.w,
                                  horizontal: 70.w,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                crossAxisAlignment:
                                CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.text
                                            .withValues(alpha: 0.5),
                                        color: myTheme.text
                                            .withValues(alpha: 0.1),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Olingan",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.text
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state.driverDetailData!.debt
                                                  .totalDebt
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                              color: myTheme.text,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.text
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.phonColor
                                            .withValues(alpha: 0.5),
                                        color: myTheme.phonColor
                                            .withValues(alpha: 0.1),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "To'langan",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.phonColor
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state.driverDetailData!.debt
                                                  .paidAmount
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                              color: myTheme.phonColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.phonColor
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.logUot
                                            .withValues(alpha: 0.5),
                                        color: myTheme.logUot
                                            .withValues(alpha: 0.1),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Qoldiq",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.logUot
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state.driverDetailData!.debt
                                                  .remainingAmount
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                              color: myTheme.logUot,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                              color: myTheme.logUot
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: BlocBuilder<TasksCubit, TasksState>(
                          builder: (context, state) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 16.w),
                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Tezkor operatsiyalar",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Bir bosishda muhr amali",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/flash.png",
                                      assetsColor: myTheme.phonColor,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration:
                                      AppTextFormStyle.container(
                                        borderColor: myTheme.phonColor
                                            .withValues(alpha: 0.5),
                                        color: myTheme.phonColor
                                            .withValues(alpha: 0.05),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 3.h,
                                      horizontal: 3.w,
                                    ),
                                    margin:
                                    EdgeInsets.symmetric(vertical: 10.h),
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style: AppTextFormStyle
                                                  .buttonStyleBorder(
                                                button: true,
                                                padding: true,
                                                background: state
                                                    .rapidOperations
                                                    ? myTheme
                                                    .unselctedCardColor
                                                    .withValues(
                                                    alpha: 0.6)
                                                    : myTheme.globalColor
                                                    .withValues(
                                                    alpha: 0.1),
                                                foreground: state
                                                    .rapidOperations
                                                    ? myTheme.text
                                                    : myTheme.globalColor,
                                              ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                  state.value,
                                                  state.hidingData,
                                                  false,
                                                  state.selectedIndex,
                                                  state.type,
                                                  state.debt,
                                                  state.isDebt,
                                                );
                                              },
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.add, size: 18.w),
                                                  Text(
                                                    " Muhr berish",
                                                    style: AppTextStyles
                                                        .style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style: AppTextFormStyle
                                                  .buttonStyleBorder(
                                                button: true,
                                                padding: true,
                                                background: !state
                                                    .rapidOperations
                                                    ? myTheme
                                                    .unselctedCardColor
                                                    .withValues(
                                                    alpha: 0.6)
                                                    : myTheme.globalColor
                                                    .withValues(
                                                    alpha: 0.1),
                                                foreground: !state
                                                    .rapidOperations
                                                    ? myTheme.text
                                                    : myTheme.globalColor,
                                              ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                  state.value,
                                                  state.hidingData,
                                                  true,
                                                  state.selectedIndex,
                                                  state.type,
                                                  state.debt,
                                                  state.isDebt,
                                                );
                                              },
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Image.asset(
                                                    "assets/img_24.png",
                                                    width: 16.w,
                                                    color: !state
                                                        .rapidOperations
                                                        ? myTheme.text
                                                        : myTheme
                                                        .globalColor,
                                                  ),
                                                  Text(
                                                    " Naqdlashtirish",
                                                    style: AppTextStyles
                                                        .style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  state.rapidOperations
                                      ? Cash(id: widget.id)
                                      : Repidoperations(id: widget.id),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: BlocBuilder<TasksCubit, TasksState>(
                          builder: (context, state) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 16.w),
                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Qarz operatsiyalari",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Berish va uzish amallari",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/money.png",
                                      assetsColor: myTheme.logUot,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration:
                                      AppTextFormStyle.container(
                                        borderColor: myTheme.logUot
                                            .withValues(alpha: 0.5),
                                        color: myTheme.logUot
                                            .withValues(alpha: 0.05),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 3.h,
                                      horizontal: 3.w,
                                    ),
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style: AppTextFormStyle
                                                  .buttonStyleBorder(
                                                button: true,
                                                padding: true,
                                                background: state.debt
                                                    ? myTheme
                                                    .unselctedCardColor
                                                    .withValues(
                                                    alpha: 0.6)
                                                    : myTheme.logUot
                                                    .withValues(
                                                    alpha: 0.1),
                                                foreground: state.debt
                                                    ? myTheme.text
                                                    : myTheme.logUot,
                                              ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                  state.value,
                                                  state.hidingData,
                                                  state.rapidOperations,
                                                  state.selectedIndex,
                                                  state.type,
                                                  false,
                                                  state.isDebt,
                                                );
                                              },
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.add, size: 18.w),
                                                  Text(
                                                    " Qarz berish",
                                                    style: AppTextStyles
                                                        .style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style: AppTextFormStyle
                                                  .buttonStyleBorder(
                                                button: true,
                                                padding: true,
                                                background: !state.debt
                                                    ? myTheme
                                                    .unselctedCardColor
                                                    .withValues(
                                                    alpha: 0.6)
                                                    : myTheme.phonColor
                                                    .withValues(
                                                    alpha: 0.1),
                                                foreground: !state.debt
                                                    ? myTheme.text
                                                    : myTheme.phonColor,
                                              ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                  state.value,
                                                  state.hidingData,
                                                  state.rapidOperations,
                                                  state.selectedIndex,
                                                  state.type,
                                                  true,
                                                  state.isDebt,
                                                );
                                              },
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      size: 18.w),
                                                  Text(
                                                    " Qarzni uzish",
                                                    style: AppTextStyles
                                                        .style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  state.debt
                                      ? DebtPayCard(
                                      totalDebt: state.driverDetailData!
                                          .debt.remainingAmount,
                                      id: widget.id)
                                      : DebtAddCard(id: widget.id),
                                  SizedBox(height: 9.h),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            ListTileWidget2(
                              padding: true,
                              title: Text(
                                "Operatsiyalar tarixi",
                                style: AppTextStyles.style14.copyWith(
                                  color: myTheme.text,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(
                                "Barcha harakatlar hisoboti",
                                style: AppTextStyles.style10.copyWith(
                                  color: myTheme.text.withValues(alpha: 0.9),
                                ),
                              ),
                              leading: ContainerWidget(
                                vertical: 36.r,
                                horizontal: 36.r,
                                assets: "assets/time-left.png",
                                assetsColor: myTheme.text,
                                assetsHorizontal: 16.r,
                                assetsVertical: 16.r,
                                boxDecoration: AppTextFormStyle.container(
                                  borderColor:
                                  myTheme.text.withValues(alpha: 0.5),
                                  color: myTheme.cardColor,
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            BlocBuilder<TasksCubit, TasksState>(
                              builder: (context, state) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 3.h,
                                    horizontal: 3.w,
                                  ),
                                  decoration: AppTextFormStyle.container(
                                    color: myTheme.cardColor
                                        .withValues(alpha: 0.7),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 48.h,
                                          child: ElevatedButton(
                                            style: AppTextFormStyle
                                                .buttonStyleBorder(
                                              button: true,
                                              padding: true,
                                              background: state.isDebt
                                                  ? myTheme.cardColor
                                                  .withValues(alpha: 0.6)
                                                  : myTheme.globalColor
                                                  .withValues(alpha: 0.1),
                                              foreground: state.isDebt
                                                  ? myTheme.text
                                                  : myTheme.globalColor,
                                            ),
                                            onPressed: () async{
                                           await   context
                                                  .read<TasksCubit>()
                                                  .onTap(
                                                state.value,
                                                state.hidingData,
                                                state.rapidOperations,
                                                null,
                                                state.type,
                                                state.debt,
                                                false,
                                              );
                                           _refreshController.refreshCompleted();
                                           _refreshController.resetNoData();
                                            },
                                            child: Row(
                                              mainAxisSize:
                                              MainAxisSize.min,
                                              children: [
                                                Icon(Icons.add, size: 18.w),
                                                Text(
                                                  " Muhr tarixi",
                                                  style:
                                                  AppTextStyles.style14,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: SizedBox(
                                          height: 48.h,
                                          child: ElevatedButton(
                                            style: AppTextFormStyle
                                                .buttonStyleBorder(
                                              button: true,
                                              padding: true,
                                              background: !state.isDebt
                                                  ? myTheme.cardColor
                                                  .withValues(alpha: 0.6)
                                                  : myTheme.logUot
                                                  .withValues(alpha: 0.1),
                                              foreground: !state.isDebt
                                                  ? myTheme.text
                                                  : myTheme.logUot,
                                            ),
                                            onPressed: () async{
                                              context
                                                  .read<TasksCubit>()
                                                  .onTap(
                                                state.value,
                                                state.hidingData,
                                                state.rapidOperations,
                                                null,
                                                state.type,
                                                state.debt,
                                                true,
                                              );
                                              _refreshController.refreshCompleted();
                                              _refreshController.resetNoData();
                                            },
                                            child: Row(
                                              mainAxisSize:
                                              MainAxisSize.min,
                                              children: [
                                                Icon(
                                                    Icons
                                                        .check_circle_outline,
                                                    size: 18.w),
                                                Text(
                                                  " Qarz tarixi",
                                                  style:
                                                  AppTextStyles.style14,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 8.h)),
                      state.isDebt
                          ?  SliverList.builder(
                        itemCount:
                        state.debtHistoryResponse?.data.length ?? 0,
                        itemBuilder: (context, index) {
                          final item =
                          state.debtHistoryResponse!.data[index];

                          // Sizdagi mavjud ochilgan holat
                          if (state.selectedIndex == index) {
                            return DebtsOfOperations(item: item,);
                          }

                          final isDebt = item.isDebt;
                          final debt = item.debt;
                          final payment = item.payment;

                          final title = isDebt
                              ? "Qarz #${debt!.id}"
                              : "To'lov #${payment!.id}";

                          final amount = isDebt
                              ? debt!.remainingAmount
                              : payment!.amount;

                          final color = isDebt
                              ?amount==0?myTheme.phonColor: myTheme.logUot
                              : myTheme.phonColor;

                          return Container(
                            margin: EdgeInsets.symmetric(vertical: 8.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: myTheme.textColor,
                              borderRadius: BorderRadius.circular(22.r),
                              border: isDebt
                                  ? Border.all(
                                color: myTheme.logUot.withValues(
                                  alpha: 0.2,
                                ),
                              )
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: 0.05,
                                  ),
                                  blurRadius: 3,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22.r),
                              onTap: () {
                                context.read<TasksCubit>().onTap(
                                  state.value,
                                  state.hidingData,
                                  state.rapidOperations,
                                  index,
                                  state.type,
                                  state.debt,
                                  state.isDebt,
                                );
                              },
                              child: Row(
                                children: [
                                  // Chapdagi icon
                                  Container(
                                    width: 52.w,
                                    height: 52.h,
                                    decoration: BoxDecoration(
                                      color: color.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        17.r,
                                      ),
                                      border: Border.all(
                                        color: color.withValues(
                                          alpha: 0.2,
                                        ),
                                      ),
                                    ),
                                    child: Icon(
                                      isDebt ? Icons.add : Icons.check,
                                      color: color,
                                      size: 23.w,
                                    ),
                                  ),

                                  SizedBox(width: 12.w),

                                  // Markaziy ma'lumotlar
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                title,
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: AppTextStyles
                                                    .style14
                                                    .copyWith(
                                                  color: myTheme.text,
                                                  fontWeight:
                                                  FontWeight.bold,
                                                ),
                                              ),
                                            ),

                                            SizedBox(width: 8.w),

                                            isDebt?      Flexible(
                                              child: Container(
                                                padding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: color.withValues(
                                                    alpha: 0.08,
                                                  ),
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                    6.r,
                                                  ),
                                                  border: Border.all(
                                                    color: color
                                                        .withValues(
                                                      alpha: 0.2,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(

                                                  amount==0?"To'liq yopilgan" :"Hozirgi qoldiq: ${AuthRepository.formatSum(amount.toString())}",

                                                  maxLines: 1,
                                                  overflow: TextOverflow
                                                      .ellipsis,
                                                  style: AppTextStyles
                                                      .style10
                                                      .copyWith(
                                                    color: color,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                  ),
                                                ),
                                              ),
                                            ):SizedBox.shrink(),
                                          ],
                                        ),

                                        SizedBox(height: 7.h),

                                        Text(
                                          AuthRepository.formatDate(
                                              item.createdAt??DateTime.now()
                                          ),

                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.style12
                                              .copyWith(
                                            color: myTheme.text
                                                .withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(width: 10.w),

                                  // O'ngdagi summa
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        isDebt? amount==0?"${AuthRepository.formatSum(debt!.totalAmount.toString())} so'm":   "${AuthRepository.formatSum(amount.toString())} so'm" :  "${AuthRepository.formatSum(amount.toString())} so'm",
                                        maxLines: 1,
                                        style: AppTextStyles.style14
                                            .copyWith(
                                          color: myTheme.text,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      isDebt? amount==0?SizedBox():   SizedBox(height: 5.h): SizedBox(height: 5.h),

                                      isDebt? amount==0?SizedBox(): Text(
                                        isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                        style: AppTextStyles.style10
                                            .copyWith(
                                          color: myTheme.text
                                              .withValues(alpha: 0.6),
                                        ),
                                      )  :Text(
                                        isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                        style: AppTextStyles.style10
                                            .copyWith(
                                          color: myTheme.text
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                          : SliverList.builder(
                        itemCount: state.driverHistoryResponse != null
                            ? state
                            .driverHistoryResponse!.data.length
                            : 0,
                        itemBuilder: (context, index) {
                          if (state.selectedIndex == index) {
                            return HistoryOfOperations();
                          } else {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 3.h,
                                horizontal: 3.w,
                              ),
                              margin: EdgeInsets.symmetric(
                                  vertical: 8.h),
                              decoration: AppTextFormStyle.container(
                                color: myTheme.textColor,
                                shadow: true,
                              ),
                              child: ListTileWidget(
                                widget: false,
                                icoBool: true,
                                onTap: () {
                                  context.read<TasksCubit>().onTap(
                                    state.value,
                                    state.hidingData,
                                    state.rapidOperations,
                                    index,
                                    state.type,
                                    state.debt,
                                    state.isDebt,
                                  );
                                },
                                color: myTheme.unselctedColor,
                                trailing: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.end,
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  mainAxisSize: .min,
                                  children: [
                                    Text(
                                      state
                                          .driverHistoryResponse!
                                          .data[index]
                                          .action ==
                                          "pay"
                                          ? "${state.driverHistoryResponse!.data[index].count} muhr"
                                          : "1 ta muhr",
                                      style: AppTextStyles.style14
                                          .copyWith(
                                        color: myTheme.phonColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      state
                                          .driverHistoryResponse!
                                          .data[index]
                                          .summa
                                          .toString(),
                                      style: AppTextStyles.style13
                                          .copyWith(
                                        color: myTheme.text,
                                      ),
                                    ),
                                  ],
                                ),
                                selected: Text(
                                  textAlign: TextAlign.start,
                                  state
                                      .driverHistoryResponse!
                                      .data[index]
                                      .action ==
                                      "pechat"
                                      ? "Muhr berildi"
                                      : "Naqdlashtirish",
                                  style: AppTextStyles.style14
                                      .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: myTheme.text,
                                  ),
                                ),
                                unselected: Text(
                                  textAlign: TextAlign.start,
                                  AuthRepository.formatDate(
                                    state.driverHistoryResponse!
                                        .data[index].createdAt!,
                                  ),
                                  style: AppTextStyles.style13
                                      .copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: myTheme.text
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 46.h,
                                  horizontal: 44.w,
                                  assets: state
                                      .driverHistoryResponse!
                                      .data[index]
                                      .action ==
                                      "pechat"
                                      ? "assets/money.png"
                                      : "assets/img_22.png",
                                  assetsHorizontal: 16.75,
                                  assetsVertical: 17.5,
                                  assetsColor: state
                                      .driverHistoryResponse!
                                      .data[index]
                                      .action ==
                                      "pechat"
                                      ? myTheme.phonColor
                                      : myTheme.globalColor,
                                  boxDecoration:
                                  AppTextFormStyle.container(
                                    color: state
                                        .driverHistoryResponse!
                                        .data[index]
                                        .action ==
                                        "pechat"
                                        ? myTheme.phonColor
                                        .withValues(alpha: 0.1)
                                        : myTheme.globalColor
                                        .withValues(alpha: 0.1),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: Text(
              "Ma'lumot topilmadi",
              style: AppTextStyles.style14.copyWith(color: myTheme.text),
            ),
          );
        }
      },
      listener: (BuildContext context, TasksState state) {
        if (state is TasksLoding && state.driverDetailData == null) {
          if (!isLoadingShown) {
            isLoadingShown = true;
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              useRootNavigator: true,
              builder: (_) => PopScope(
                canPop: false,
                child: Center(
                  child: CircularProgressIndicator(
                      color: myTheme.globalColor),
                ),
              ),
            ).then((_) => isLoadingShown = false);
          }
        } else {
          if (isLoadingShown) {
            Navigator.of(context, rootNavigator: true).pop();
            isLoadingShown = false;
          }
        }
      },
    );
  }
}

// ignore: camel_case_types
class isSmallTableteIssuingAselPeges extends StatefulWidget {
  final Color color;
  final int id;
  final String? carNumber;

  const isSmallTableteIssuingAselPeges({
    super.key,
    required this.id,
    required this.color,
    required this.carNumber,
  });

  @override
  State<isSmallTableteIssuingAselPeges> createState() =>
      _isSmallTableteIssuingAselPegesState();
}

// ignore: camel_case_types
class _isSmallTableteIssuingAselPegesState
    extends State<isSmallTableteIssuingAselPeges> {
  AuthRepository authRepository = AuthRepository();
  late final RefreshController _refreshController;

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksCubit>().show(widget.id, 1, widget.carNumber);
    });
    _refreshController = RefreshController(initialRefresh: false);
  }

  Future<void> _onRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.showHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  bool isLoadingShown = false;
  Future<void> _debtsOnRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.debtsShowHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }
  Future<void> _debtsOnLoading() async {
    final cubit = context.read<TasksCubit>();
    final model = cubit.state.debtHistoryResponse;

    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }

    try {
      await cubit.debtsShowHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }
  Future<void> _onLoading() async {
    final cubit = context.read<TasksCubit>();
    final model = cubit.state.driverHistoryResponse;
    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }

    try {
      await cubit.showHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  String getInitials(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return "P";
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    } else if (parts.length == 1) {
      final name = parts[0];
      return name
          .substring(0, name.length >= 2 ? 2 : name.length)
          .toUpperCase();
    }
    return "P";
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return BlocConsumer<TasksCubit, TasksState>(
      builder: (context, state) {
        if (state is TasksError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.tokenErorrModel.message,
                  style: AppTextStyles.style12,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksCubit>().show(
                      widget.id,
                      1,
                      widget.carNumber,
                    );
                  },
                  child: const Text("Qayta urinish"),
                ),
              ],
            ),
          );
        }
        if (state is TasksLoding) {
          if (state.driverDetailData != null &&
              state.driverHistoryResponse == null) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else {
            return SizedBox();
          }
        } else if (state is TasksFinish && state.driverDetailData != null||state is TasksLightLoad) {
          return AppSmartRefresher(
            onLoading: () =>state.isDebt?_debtsOnLoading():_onLoading(),
            onRefresh: () =>state.isDebt?_debtsOnRefresh(): _onRefresh(),
            controller: _refreshController,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: .symmetric(horizontal: 30.w),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Container(
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),

                          child: Column(
                            mainAxisSize: .min,
                            children: [
                              ListTileWidget(
                                selected: Text(
                                  maxLines: 1,
                                  overflow: .ellipsis,
                                  state.driverDetailData?.driver.name ?? "",
                                  style: AppTextStyles.style16.copyWith(
                                    color: myTheme.text,
                                    fontWeight: .w900,
                                  ),
                                ),
                                unselected: Text(
                                  AuthRepository.formatUzbekPhone(
                                    state.driverDetailData?.driver.phone ??
                                        "901234567",
                                  ),
                                  style: AppTextStyles.style12.copyWith(
                                    color: myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),

                                leading: null,
                                leading1:
                                    state.driverDetailData?.driver.avatarUrl ==
                                        null
                                    ? CircleAvatar(
                                        radius: 28.r,
                                        backgroundColor: widget.color,
                                        child: Text(
                                          getInitials(
                                            state.driverDetailData?.driver.name,
                                          ),
                                          style: AppTextStyles.style14.copyWith(
                                            fontWeight: .bold,
                                            color: myTheme.textColor,
                                          ),
                                        ),
                                      )
                                    : state is TasksLightLoad
                                    ? CircleAvatar(
                                        backgroundColor: myTheme.globalColor
                                            .withValues(alpha: 0.1),
                                        radius: 40.r,
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: myTheme.globalColor,
                                          ),
                                        ),
                                      )
                                    : state.image != null
                                    ? GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            barrierDismissible: false,
                                            requestFocus: false,
                                            builder: (context) {
                                              return OpenImges();
                                            },
                                          );
                                        },
                                        child: CircleAvatar(
                                          backgroundImage: FileImage(
                                            state.image!,
                                            scale: 1,
                                          ),
                                          radius: 40.r,
                                        ),
                                      )
                                    : CircleAvatar(
                                        backgroundColor: myTheme.globalColor
                                            .withValues(alpha: 0.1),
                                        radius: 40.r,
                                        child: Icon(Icons.person_2_outlined),
                                      ),
                                trailing: GestureDetector(
                                  onTap: () {
                                    authRepository.callNumber(
                                      state.driverDetailData!.driver.phone,
                                    );
                                  },
                                  child: CircleAvatar(
                                    radius: 20.r,
                                    backgroundColor: myTheme.unselctedCardColor
                                        .withValues(alpha: 0.5),
                                    child: Image.asset(
                                      "assets/img_23.png",
                                      height: 17.h,
                                      width: 17.w,
                                      color: myTheme.globalColor,
                                    ),
                                  ),
                                ),
                              ),

                              Container(
                                padding: .symmetric(
                                  vertical: 10.h,
                                  horizontal: 14.w,
                                ),
                                margin: .symmetric(
                                  horizontal: 16.w,
                                  vertical: 6.h,
                                ),
                                decoration: AppTextFormStyle.container(
                                  color: myTheme.unselctedCardColor.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: .spaceBetween,
                                  crossAxisAlignment: .center,
                                  children: [
                                    Row(
                                      mainAxisSize: .min,
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16.w,
                                          color: myTheme.text,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          "Ro'yxatdan o'tgan:\n ${AuthRepository.formatDate(state.driverDetailData!.driver.createdAt!)}",
                                          style: AppTextStyles.style13.copyWith(
                                            color: myTheme.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      height: 28.h,
                                      width: 122.w,
                                      decoration: BoxDecoration(
                                        borderRadius: .circular(8.r),
                                        border: .all(
                                          width: 2.w,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: .spaceBetween,
                                        children: [
                                          Container(
                                            alignment: .center,
                                            height: 28.h,
                                            width: 30.w,
                                            decoration: BoxDecoration(
                                              color: myTheme.unselctedColor
                                                  .withValues(alpha: 0.3),
                                              border: .fromLTRB(
                                                right: BorderSide(
                                                  color: myTheme.unselctedColor,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              state
                                                  .driverDetailData!
                                                  .driver
                                                  .carNumber
                                                  .substring(0, 2),
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                    color: myTheme.text,
                                                    fontWeight: .bold,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            AuthRepository.formatUzbekCarNumber(
                                              state
                                                  .driverDetailData!
                                                  .driver
                                                  .carNumber,
                                            ),
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.text,
                                                  fontWeight: .bold,
                                                ),
                                          ),
                                          Text(
                                            textAlign: .left,
                                            "uz",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.globalColor,
                                                  fontWeight: .bold,
                                                ),
                                          ),
                                          SizedBox(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Padding(
                                padding: .symmetric(horizontal: 16.w),
                                child: SizedBox(
                                  height: 38.h,
                                  width: MediaQuery.of(context).size.width,
                                  child: ElevatedButton(
                                    style: AppTextFormStyle.buttonStyleBorder(
                                      background: myTheme.unselctedCardColor,
                                      foreground: myTheme.text,
                                    ),
                                    onPressed: () {
                                      final tasksCubit = context
                                          .read<TasksCubit>();
                                      final homleCubit = context
                                          .read<HomleCubit>();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DriverAddEdit(
                                            driverName: state
                                                .driverDetailData!
                                                .driver
                                                .name,
                                            driverPhoneNumber: state
                                                .driverDetailData!
                                                .driver
                                                .phone,
                                            licensePlate: state
                                                .driverDetailData!
                                                .driver
                                                .carNumber,
                                            id: widget.id,
                                            unpaidPechatsCount: state
                                                .driverDetailData!
                                                .driver
                                                .unpaidPechatsCount
                                                .toString(),
                                            unpaidPechatsSum: state
                                                .driverDetailData!
                                                .driver
                                                .unpaidPechatsSum
                                                .toString(),
                                          ),
                                        ),
                                      ).then((_) {
                                        // Tahrirlash tugagandan so'ng ma'lumotlarni yangilaymiz
                                        tasksCubit.show(
                                          widget.id,
                                          1,
                                          widget.carNumber,
                                        );
                                        homleCubit.historyHomePage(1);
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: .min,
                                      children: [
                                        Icon(Icons.edit_outlined, size: 18.w),
                                        Text(
                                          " Haydovchini tahrirlash",
                                          style: AppTextStyles.style14,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      SliverToBoxAdapter(
                        child: Container(
                          padding: .symmetric(vertical: 16.h, horizontal: 16.w),
                          decoration: AppTextFormStyle.container(
                            color: myTheme.cardColor,
                            shadow: true,
                          ),

                          child: Column(
                            mainAxisSize: .min,
                            children: [
                              ListTileWidget2(
                                padding: true,
                                title: Text(
                                  "Muhrlar balansi",
                                  style: AppTextStyles.style14.copyWith(
                                    color: myTheme.text,
                                    fontWeight: .w900,
                                  ),
                                ),
                                subtitle: Text(
                                  "Haydovchining joriy hisobi",
                                  style: AppTextStyles.style10.copyWith(
                                    color: myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 36.r,
                                  horizontal: 36.r,
                                  assets: "assets/img_41.png",
                                  assetsColor: myTheme.globalColor,
                                  assetsHorizontal: 16.r,
                                  assetsVertical: 16.r,
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.globalColor.withValues(
                                      alpha: 0.5,
                                    ),
                                    color: myTheme.globalColor.withValues(
                                      alpha: 0.05,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h,),
                              Divider(
                                color: myTheme.text.withValues(alpha: 0.2),
                                height: 1.w,
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Text(
                                    "QOLGAN MUHRLAR",
                                    style: AppTextStyles.style12.copyWith(
                                      color: myTheme.text.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontWeight: .w500,
                                    ),
                                  ),
                                  Text(
                                    "UMUMIY QIYMAT",
                                    style: AppTextStyles.style12.copyWith(
                                      color: myTheme.text.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontWeight: .w500,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                crossAxisAlignment: .end,
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        state
                                            .driverDetailData!
                                            .driver
                                            .unpaidPechatsCount
                                            .toString(),
                                        style: AppTextStyles.style22.copyWith(
                                          color: myTheme.text,
                                        ),
                                      ),
                                      Text(
                                        " ta",
                                        style: AppTextStyles.style16.copyWith(
                                          color: myTheme.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        AuthRepository.formatSum(
                                          state
                                              .driverDetailData!
                                              .driver
                                              .unpaidPechatsSum
                                              .toString(),
                                        ),
                                        style: AppTextStyles.style22.copyWith(
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                      Text(
                                        " so'm",
                                        style: AppTextStyles.style16.copyWith(
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: .symmetric(
                                  vertical: 10.h,
                                  horizontal: 14.w,
                                ),
                                margin: .symmetric(vertical: 10.h),
                                decoration: AppTextFormStyle.container(
                                  color: myTheme.unselctedCardColor.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                child: IntrinsicHeight(
                                  child: Row(
                                    mainAxisAlignment: .spaceAround,
                                    crossAxisAlignment: .center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: .center,
                                          mainAxisAlignment: .center,
                                          children: [
                                            Text(
                                              "Jami berilgan",
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                    color: myTheme.text
                                                        .withValues(alpha: 0.9),
                                                    fontWeight: .w500,
                                                  ),
                                            ),
                                            Text(
                                              "${state.driverDetailData!.driver.totalPechatsCount} ta",
                                              style: AppTextStyles.style16
                                                  .copyWith(
                                                    color: myTheme.text,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      VerticalDivider(
                                        color: myTheme.text.withValues(
                                          alpha: 0.2,
                                        ),
                                        width: 1.w,
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: .center,
                                          mainAxisAlignment: .center,
                                          children: [
                                            Text(
                                              "Naqdlashtirilgan",
                                              style: AppTextStyles.style12
                                                  .copyWith(
                                                    color: myTheme.text
                                                        .withValues(alpha: 0.9),
                                                    fontWeight: .w500,
                                                  ),
                                            ),
                                            Text(
                                              "${state.driverDetailData!.driver.paidPechatsCount} ta",
                                              style: AppTextStyles.style16
                                                  .copyWith(
                                                    color: myTheme.text,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 6.h,),
                              Divider(
                                color: myTheme.text.withValues(alpha: 0.2),
                                height: 1.w,
                              ),
                              SizedBox(height: 16.h),
                              ListTileWidget2(
                                padding: true,
                                title: Text(
                                  "Qarz balansi",
                                  style: AppTextStyles.style14.copyWith(
                                    color: myTheme.text,
                                    fontWeight: .w900,
                                  ),
                                ),
                                subtitle: Text(
                                  "To'lov holati hisoboti",
                                  style: AppTextStyles.style10.copyWith(
                                    color: myTheme.text.withValues(alpha: 0.9),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 36.r,
                                  horizontal: 36.r,
                                  assets: "assets/dollar.png",
                                  assetsColor: myTheme.logUot,
                                  assetsHorizontal: 16.r,
                                  assetsVertical: 16.r,
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.logUot.withValues(
                                      alpha: 0.5,
                                    ),
                                    color: myTheme.logUot.withValues(
                                      alpha: 0.05,
                                    ),
                                  ),
                                ),
                                trailing: ContainerWidget(
                                  text: Text(
                                    state
                                                .driverDetailData
                                                ?.debt
                                                .remainingAmount !=
                                            0
                                        ? "Qarzdorlik bor"
                                        : "Qarzdorlik yo'q",
                                    style: AppTextStyles.style10.copyWith(
                                      color: myTheme.logUot,
                                    ),
                                  ),
                                  boxDecoration: AppTextFormStyle.container(
                                    borderColor: myTheme.logUot.withValues(
                                      alpha: 0.5,
                                    ),
                                    color: myTheme.logUot.withValues(
                                      alpha: 0.05,
                                    ),
                                  ),
                                  vertical: 20.w,
                                  horizontal: 70.w,
                                ),
                              ),
                              SizedBox(height: 16.h,),
                              Row(
                                mainAxisAlignment: .spaceBetween,
                                crossAxisAlignment: .center,
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: .symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.text.withValues(
                                          alpha: 0.5,
                                        ),
                                        color: myTheme.text.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: .min,
                                        mainAxisAlignment: .center,
                                        crossAxisAlignment: .center,
                                        children: [
                                          Text(
                                            "Olingan",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.text
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state
                                                  .driverDetailData!
                                                  .debt
                                                  .totalDebt
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                                  color: myTheme.text,
                                                  fontWeight: .bold,
                                                ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.text
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Container(
                                      padding: .symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.phonColor
                                            .withValues(alpha: 0.5),
                                        color: myTheme.phonColor.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: .min,
                                        mainAxisAlignment: .center,
                                        crossAxisAlignment: .center,
                                        children: [
                                          Text(
                                            "To'langan",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.phonColor
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state
                                                  .driverDetailData!
                                                  .debt
                                                  .paidAmount
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                                  color: myTheme.phonColor,
                                                  fontWeight: .bold,
                                                ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.phonColor
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Container(
                                      padding: .symmetric(
                                        vertical: 14.w,
                                        horizontal: 8.h,
                                      ),
                                      decoration: AppTextFormStyle.container(
                                        borderColor: myTheme.logUot.withValues(
                                          alpha: 0.5,
                                        ),
                                        color: myTheme.logUot.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: .min,
                                        mainAxisAlignment: .center,
                                        crossAxisAlignment: .center,
                                        children: [
                                          Text(
                                            "Qoldiq",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.logUot
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                          Text(
                                            AuthRepository.formatSum(
                                              state
                                                  .driverDetailData!
                                                  .debt
                                                  .remainingAmount
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style13
                                                .copyWith(
                                                  color: myTheme.logUot,
                                                  fontWeight: .bold,
                                                ),
                                          ),
                                          Text(
                                            "so'm",
                                            style: AppTextStyles.style12
                                                .copyWith(
                                                  color: myTheme.logUot
                                                      .withValues(alpha: 0.9),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h,),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      SliverToBoxAdapter(
                        child: BlocBuilder<TasksCubit, TasksState>(
                          builder: (context, state) {
                            return Container(
                              padding: .symmetric(
                                vertical: 16.h,
                                horizontal: 16.w,
                              ),

                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),

                              child: Column(
                                mainAxisSize: .min,
                                children: <Widget>[
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Tezkor operatsiyalar",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: .w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Bir bosishda muhr amali",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text.withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/flash.png",
                                      assetsColor: myTheme.phonColor,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration: AppTextFormStyle.container(
                                        borderColor: myTheme.phonColor.withValues(
                                          alpha: 0.5,
                                        ),
                                        color: myTheme.phonColor.withValues(
                                          alpha: 0.05,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: .symmetric(
                                      vertical: 3.h,
                                      horizontal: 3.w,
                                    ),
                                    margin: .symmetric(vertical: 10.h),
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style:
                                                  AppTextFormStyle.buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background:
                                                        state.rapidOperations
                                                        ? myTheme
                                                              .unselctedCardColor
                                                              .withValues(
                                                                alpha: 0.6,
                                                              )
                                                        : myTheme.globalColor
                                                              .withValues(
                                                                alpha: 0.1,
                                                              ),
                                                    foreground:
                                                        state.rapidOperations
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      false,
                                                      state.selectedIndex,
                                                      state.type,
                                                      state.debt,state.isDebt
                                                    );
                                              },
                                              child: Row(
                                                mainAxisSize: .min,
                                                children: [
                                                  Icon(Icons.add, size: 18.w),
                                                  Text(
                                                    " Muhr berish",
                                                    style:
                                                        AppTextStyles.style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style:
                                                  AppTextFormStyle.buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background:
                                                        !state.rapidOperations
                                                        ? myTheme
                                                              .unselctedCardColor
                                                              .withValues(
                                                                alpha: 0.6,
                                                              )
                                                        : myTheme.globalColor
                                                              .withValues(
                                                                alpha: 0.1,
                                                              ),
                                                    foreground:
                                                        !state.rapidOperations
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      true,
                                                      state.selectedIndex,
                                                      state.type,
                                                      state.debt,
                                                    state.isDebt
                                                    );
                                              },
                                              child: Row(
                                                mainAxisSize: .min,
                                                children: [
                                                  Image.asset(
                                                    "assets/img_24.png",
                                                    width: 16.w,
                                                    color:
                                                        !state.rapidOperations
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),

                                                  Text(
                                                    " Naqdlashtirish",
                                                    style:
                                                        AppTextStyles.style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  state.rapidOperations
                                      ? Cash(id: widget.id)
                                      : Repidoperations(id: widget.id),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      SliverToBoxAdapter(
                        child: BlocBuilder<TasksCubit, TasksState>(
                          builder: (context, state) {
                            return Container(
                              padding: .symmetric(
                                vertical: 16.h,
                                horizontal: 16.w,
                              ),

                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),

                              child: Column(
                                mainAxisSize: .min,
                                children: <Widget>[
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Qarz operatsiyalari",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: .w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Berish va uzish amallari",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text.withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/money.png",
                                      assetsColor: myTheme.logUot,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration: AppTextFormStyle.container(
                                        borderColor: myTheme.logUot.withValues(
                                          alpha: 0.5,
                                        ),
                                        color: myTheme.logUot.withValues(
                                          alpha: 0.05,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h,),
                                  Container(
                                    padding: .symmetric(
                                      vertical: 3.h,
                                      horizontal: 3.w,
                                    ),

                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style:
                                                  AppTextFormStyle.buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background:
                                                        state.debt
                                                        ? myTheme
                                                              .unselctedCardColor
                                                              .withValues(
                                                                alpha: 0.6,
                                                              )
                                                        : myTheme.logUot
                                                              .withValues(
                                                                alpha: 0.1,
                                                              ),
                                                    foreground:
                                                        state.debt
                                                        ? myTheme.text
                                                        : myTheme.logUot,
                                                  ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state.rapidOperations,
                                                      state.selectedIndex,
                                                      state.type,
                                                      false,
                                                    state.isDebt
                                                    );
                                              },
                                              child: Row(
                                                mainAxisSize: .min,
                                                children: [
                                                  Icon(Icons.add, size: 18.w),
                                                  Text(
                                                    " Qarz berish",
                                                    style:
                                                        AppTextStyles.style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                            height: 48.h,
                                            child: ElevatedButton(
                                              style:
                                                  AppTextFormStyle.buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background:
                                                        !state.debt
                                                        ? myTheme
                                                              .unselctedCardColor
                                                              .withValues(
                                                                alpha: 0.6,
                                                              )
                                                        : myTheme.phonColor
                                                              .withValues(
                                                                alpha: 0.1,
                                                              ),
                                                    foreground:
                                                        !state.debt
                                                        ? myTheme.text
                                                        : myTheme.phonColor,
                                                  ),
                                              onPressed: () {
                                                context
                                                    .read<TasksCubit>()
                                                    .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state.rapidOperations,
                                                      state.selectedIndex,
                                                      state.type,
                                                      true,
                                                    state.isDebt
                                                    );
                                              },
                                              child: Row(
                                                mainAxisSize: .min,
                                                children: [
                                                  Icon(Icons.check_circle_outline, size: 18.w),

                                                  Text(
                                                    " Qarzni uzish",
                                                    style:
                                                        AppTextStyles.style14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  state.debt
                                      ? DebtPayCard(totalDebt: state.driverDetailData!.debt.remainingAmount, id: widget.id)
                                      : DebtAddCard(id: widget.id),
                                  SizedBox(height: 9.h,),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                      SliverToBoxAdapter(
                        child: Column(children: [
                          ListTileWidget2(
                          padding: true,
                          title: Text(
                            "Operatsiyalar tarixi",
                            style: AppTextStyles.style14.copyWith(
                              color: myTheme.text,
                              fontWeight: .w900,
                            ),
                          ),
                          subtitle: Text(
                            "Barcha harakatlar hisoboti",
                            style: AppTextStyles.style10.copyWith(
                              color: myTheme.text.withValues(alpha: 0.9),
                            ),
                          ),
                          leading: ContainerWidget(
                            vertical: 36.r,
                            horizontal: 36.r,
                            assets: "assets/time-left.png",
                            assetsColor: myTheme.text,
                            assetsHorizontal: 16.r,
                            assetsVertical: 16.r,
                            boxDecoration: AppTextFormStyle.container(
                              borderColor: myTheme.text.withValues(
                                alpha: 0.5,
                              ),
                              color: myTheme.cardColor,
                            ),
                          ),
                        ),
                          SizedBox(height: 16.h,),
                          BlocBuilder<TasksCubit, TasksState>(
                            builder: (context, state) {
                              return   Container(
                                padding: .symmetric(
                                  vertical: 3.h,
                                  horizontal: 3.w,
                                ),

                                decoration: AppTextFormStyle.container(
                                  color: myTheme.cardColor
                                      .withValues(alpha: 0.7),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 48.h,
                                        child: ElevatedButton(
                                          style:
                                          AppTextFormStyle.buttonStyleBorder(
                                            button: true,
                                            padding: true,
                                            background:
                                            state.isDebt
                                                ? myTheme
                                                .cardColor
                                                .withValues(
                                              alpha: 0.6,
                                            )
                                                : myTheme.globalColor
                                                .withValues(
                                              alpha: 0.1,
                                            ),
                                            foreground:
                                            state.isDebt
                                                ? myTheme.text
                                                : myTheme.globalColor,
                                          ),
                                          onPressed: ()async {
                                            await context
                                                .read<TasksCubit>()
                                                .onTap(
                                                state.value,
                                                state.hidingData,
                                                state.rapidOperations,
                                                null,
                                                state.type,
                                                state.debt,
                                              false
                                            );
                                            _refreshController.refreshCompleted();
                                            _refreshController.resetNoData();
                                          },
                                          child: Row(
                                            mainAxisSize: .min,
                                            children: [
                                              Icon(Icons.add, size: 18.w),
                                              Text(
                                                " Qarz berish",
                                                style:
                                                AppTextStyles.style14,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: SizedBox(
                                        height: 48.h,
                                        child: ElevatedButton(
                                          style:
                                          AppTextFormStyle.buttonStyleBorder(
                                            button: true,
                                            padding: true,
                                            background:
                                            !state.isDebt
                                                ? myTheme
                                                .cardColor
                                                .withValues(
                                              alpha: 0.6,
                                            )
                                                : myTheme.logUot
                                                .withValues(
                                              alpha: 0.1,
                                            ),
                                            foreground:
                                            !state.isDebt
                                                ? myTheme.text
                                                : myTheme.logUot,
                                          ),
                                          onPressed: ()async {
                                         await   context
                                                .read<TasksCubit>()
                                                .onTap(
                                                state.value,
                                                state.hidingData,
                                                state.rapidOperations,
                                               null,
                                                state.type,
                                                state.debt,
                                               true
                                            );
                                         _refreshController.refreshCompleted();
                                         _refreshController.resetNoData();
                                          },
                                          child: Row(
                                            mainAxisSize: .min,
                                            children: [
                                              Icon(Icons.check_circle_outline, size: 18.w),

                                              Text(
                                                " Qarzni uzish",
                                                style:
                                                AppTextStyles.style14,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        ],
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: 8.h)),

                   state.isDebt?
                   SliverList.builder(
                     itemCount:
                     state.debtHistoryResponse?.data.length ?? 0,
                     itemBuilder: (context, index) {
                       final item =
                       state.debtHistoryResponse!.data[index];

                       // Sizdagi mavjud ochilgan holat
                       if (state.selectedIndex == index) {
                         return DebtsOfOperations(item: item,);
                       }

                       final isDebt = item.isDebt;
                       final debt = item.debt;
                       final payment = item.payment;

                       final title = isDebt
                           ? "Qarz #${debt!.id}"
                           : "To'lov #${payment!.id}";

                       final amount = isDebt
                           ? debt!.remainingAmount
                           : payment!.amount;

                       final color = isDebt
                           ?amount==0?myTheme.phonColor: myTheme.logUot
                           : myTheme.phonColor;

                       return Container(
                         margin: EdgeInsets.symmetric(vertical: 8.h),
                         padding: EdgeInsets.symmetric(
                           horizontal: 12.w,
                           vertical: 12.h,
                         ),
                         decoration: BoxDecoration(
                           color: myTheme.textColor,
                           borderRadius: BorderRadius.circular(22.r),
                           border: isDebt
                               ? Border.all(
                             color: myTheme.logUot.withValues(
                               alpha: 0.2,
                             ),
                           )
                               : null,
                           boxShadow: [
                             BoxShadow(
                               color: Colors.black.withValues(
                                 alpha: 0.05,
                               ),
                               blurRadius: 3,
                               offset: const Offset(0, 2),
                             ),
                           ],
                         ),
                         child: InkWell(
                           borderRadius: BorderRadius.circular(22.r),
                           onTap: () {
                             context.read<TasksCubit>().onTap(
                               state.value,
                               state.hidingData,
                               state.rapidOperations,
                               index,
                               state.type,
                               state.debt,
                               state.isDebt,
                             );
                           },
                           child: Row(
                             children: [
                               // Chapdagi icon
                               Container(
                                 width: 52.w,
                                 height: 52.h,
                                 decoration: BoxDecoration(
                                   color: color.withValues(
                                     alpha: 0.08,
                                   ),
                                   borderRadius: BorderRadius.circular(
                                     17.r,
                                   ),
                                   border: Border.all(
                                     color: color.withValues(
                                       alpha: 0.2,
                                     ),
                                   ),
                                 ),
                                 child: Icon(
                                   isDebt ? Icons.add : Icons.check,
                                   color: color,
                                   size: 23.w,
                                 ),
                               ),

                               SizedBox(width: 12.w),

                               // Markaziy ma'lumotlar
                               Expanded(
                                 child: Column(
                                   crossAxisAlignment:
                                   CrossAxisAlignment.start,
                                   children: [
                                     Row(
                                       children: [
                                         Flexible(
                                           child: Text(
                                             title,
                                             maxLines: 1,
                                             overflow:
                                             TextOverflow.ellipsis,
                                             style: AppTextStyles
                                                 .style14
                                                 .copyWith(
                                               color: myTheme.text,
                                               fontWeight:
                                               FontWeight.bold,
                                             ),
                                           ),
                                         ),

                                         SizedBox(width: 8.w),

                                         isDebt?      Flexible(
                                           child: Container(
                                             padding:
                                             EdgeInsets.symmetric(
                                               horizontal: 8.w,
                                               vertical: 3.h,
                                             ),
                                             decoration: BoxDecoration(
                                               color: color.withValues(
                                                 alpha: 0.08,
                                               ),
                                               borderRadius:
                                               BorderRadius.circular(
                                                 6.r,
                                               ),
                                               border: Border.all(
                                                 color: color
                                                     .withValues(
                                                   alpha: 0.2,
                                                 ),
                                               ),
                                             ),
                                             child: Text(

                                                   amount==0?"To'liq yopilgan" :"Hozirgi qoldiq: ${AuthRepository.formatSum(amount.toString())}",

                                               maxLines: 1,
                                               overflow: TextOverflow
                                                   .ellipsis,
                                               style: AppTextStyles
                                                   .style10
                                                   .copyWith(
                                                 color: color,
                                                 fontWeight:
                                                 FontWeight
                                                     .bold,
                                               ),
                                             ),
                                           ),
                                         ):SizedBox.shrink(),
                                       ],
                                     ),

                                     SizedBox(height: 7.h),

                                     Text(
                                         AuthRepository.formatDate(
                                          item.createdAt??DateTime.now()
                                         ),

                                       maxLines: 1,
                                       overflow: TextOverflow.ellipsis,
                                       style: AppTextStyles.style12
                                           .copyWith(
                                         color: myTheme.text
                                             .withValues(
                                           alpha: 0.75,
                                         ),
                                       ),
                                     ),
                                   ],
                                 ),
                               ),

                               SizedBox(width: 10.w),

                               // O'ngdagi summa
                               Column(
                                 crossAxisAlignment:
                                 CrossAxisAlignment.end,
                                 mainAxisAlignment:
                                 MainAxisAlignment.center,
                                 children: [
                                   Text(
                               isDebt? amount==0?"${AuthRepository.formatSum(debt!.totalAmount.toString())} so'm":   "${AuthRepository.formatSum(amount.toString())} so'm" :  "${AuthRepository.formatSum(amount.toString())} so'm",
                                     maxLines: 1,
                                     style: AppTextStyles.style14
                                         .copyWith(
                                       color: myTheme.text,
                                       fontWeight: FontWeight.bold,
                                     ),
                                   ),

                                   isDebt? amount==0?SizedBox():   SizedBox(height: 5.h): SizedBox(height: 5.h),

                                   isDebt? amount==0?SizedBox(): Text(
                                     isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                     style: AppTextStyles.style10
                                         .copyWith(
                                       color: myTheme.text
                                           .withValues(alpha: 0.6),
                                     ),
                                   )  :Text(
                                     isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                     style: AppTextStyles.style10
                                         .copyWith(
                                       color: myTheme.text
                                           .withValues(alpha: 0.6),
                                     ),
                                   ),
                                 ],
                               ),
                             ],
                           ),
                         ),
                       );
                     },
                   )  :
                   SliverList.builder(
                        itemCount: state.driverHistoryResponse != null
                            ? state.driverHistoryResponse!.data.length
                            : 0,
                        itemBuilder: (context, index) {
                          if (state.selectedIndex == index) {
                            return HistoryOfOperations();
                          } else {
                            return Container(
                              padding: .symmetric(
                                vertical: 3.h,
                                horizontal: 3.w,
                              ),
                              margin: .symmetric(vertical: 8.h),
                              decoration: AppTextFormStyle.container(
                                color: myTheme.textColor,
                                shadow: true,
                              ),
                              child: ListTileWidget(
                                widget: false,
                                icoBool: true,

                                onTap: () {
                                  context.read<TasksCubit>().onTap(
                                    state.value,
                                    state.hidingData,
                                    state.rapidOperations,
                                    index,
                                    state.type,
                                    state.debt,
                                      state.isDebt
                                  );
                                },

                                color: myTheme.unselctedColor,
                                trailing: Column(
                                  crossAxisAlignment: .end,
                                  mainAxisAlignment: .center,
                                  children: [
                                    Text(
                                      state
                                                  .driverHistoryResponse!
                                                  .data[index]
                                                  .action ==
                                              "pay"
                                          ? "${state.driverHistoryResponse!.data[index].count} muhr"
                                          : "1 ta muhr",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.phonColor,
                                        fontWeight: .bold,
                                      ),
                                    ),
                                    Text(
                                      state
                                          .driverHistoryResponse!
                                          .data[index]
                                          .summa
                                          .toString(),
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                      ),
                                    ),
                                  ],
                                ),
                                selected: Text(
                                  textAlign: .start,
                                  state
                                              .driverHistoryResponse!
                                              .data[index]
                                              .action ==
                                          "pechat"
                                      ? "Muhr berildi"
                                      : "Naqdlashtirish",
                                  style: AppTextStyles.style14.copyWith(
                                    fontWeight: .bold,
                                    color: myTheme.text,
                                  ),
                                ),
                                unselected: Text(
                                  textAlign: .start,
                                  AuthRepository.formatDate(
                                    state
                                        .driverHistoryResponse!
                                        .data[index]
                                        .createdAt!,
                                  ),
                                  style: AppTextStyles.style13.copyWith(
                                    fontWeight: .w500,
                                    color: myTheme.text.withValues(alpha: 0.8),
                                  ),
                                ),
                                leading: ContainerWidget(
                                  vertical: 46.h,
                                  horizontal: 44.w,
                                  assets:
                                      state
                                              .driverHistoryResponse!
                                              .data[index]
                                              .action ==
                                          "pechat"
                                      ? "assets/money.png"
                                      : "assets/img_22.png",
                                  assetsHorizontal: 16.75,
                                  assetsVertical: 17.5,
                                  assetsColor:
                                      state
                                              .driverHistoryResponse!
                                              .data[index]
                                              .action ==
                                          "pechat"
                                      ? myTheme.phonColor
                                      : myTheme.globalColor,
                                  boxDecoration: AppTextFormStyle.container(
                                    color:
                                        state
                                                .driverHistoryResponse!
                                                .data[index]
                                                .action ==
                                            "pechat"
                                        ? myTheme.phonColor.withValues(
                                            alpha: 0.1,
                                          )
                                        : myTheme.globalColor.withValues(
                                            alpha: 0.1,
                                          ),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: Text(
              "Ma'lumot topilmadi",
              style: AppTextStyles.style14.copyWith(color: myTheme.text),
            ),
          );
        }
      },
      listener: (BuildContext context, TasksState state) {
        if (state is TasksLoding && state.driverDetailData == null) {
          if (!isLoadingShown) {
            isLoadingShown = true;
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              useRootNavigator: true,
              builder: (_) => PopScope(
                canPop: false,
                child: Center(
                  child: CircularProgressIndicator(color: myTheme.globalColor),
                ),
              ),
            ).then((_) => isLoadingShown = false);
          }
        } else {
          if (isLoadingShown) {
            Navigator.of(context, rootNavigator: true).pop();
            isLoadingShown = false;
          }
        }
      },
    );
  }
}
// ignore: camel_case_types
class isTabletTableteIssuingAselPeges extends StatefulWidget {
  final Color color;
  final int id;
  final String? carNumber;

  const isTabletTableteIssuingAselPeges({
    super.key,
    required this.color,
    required this.id,
    required this.carNumber,
  });

  @override
  State<isTabletTableteIssuingAselPeges> createState() =>
      _isTabletTableteIssuingAselPegesState();
}

// ignore: camel_case_types
class _isTabletTableteIssuingAselPegesState
    extends State<isTabletTableteIssuingAselPeges> {
  AuthRepository authRepository = AuthRepository();
  late final RefreshController _refreshController;

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksCubit>().show(widget.id, 1, widget.carNumber);
    });
    _refreshController = RefreshController(initialRefresh: false);
  }

  Future<void> _onRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.showHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  Future<void> _debtsOnRefresh() async {
    try {
      final cubit = context.read<TasksCubit>();
      await cubit.debtsShowHistory(widget.id, 1);
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  Future<void> _debtsOnLoading() async {
    final cubit = context.read<TasksCubit>();
    final model = cubit.state.debtHistoryResponse;

    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }

    try {
      await cubit.debtsShowHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  bool isLoadingShown = false;

  Future<void> _onLoading() async {
    final cubit = context.read<TasksCubit>();
    final model = cubit.state.driverHistoryResponse;

    if (model == null || model.meta.lastPage <= model.meta.currentPage) {
      _refreshController.loadNoData();
      return;
    }

    try {
      await cubit.showHistory(widget.id, model.meta.currentPage + 1);
      _refreshController.loadComplete();
    } catch (_) {
      _refreshController.loadFailed();
    }
  }

  String getInitials(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return "P";
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    } else if (parts.length == 1) {
      final name = parts[0];
      return name
          .substring(0, name.length >= 2 ? 2 : name.length)
          .toUpperCase();
    }
    return "P";
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return BlocConsumer<TasksCubit, TasksState>(
      builder: (context, state) {
        if (state is TasksError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.tokenErorrModel.message,
                  style: AppTextStyles.style12,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksCubit>().show(
                      widget.id,
                      1,
                      widget.carNumber,
                    );
                  },
                  child: const Text("Qayta urinish"),
                ),
              ],
            ),
          );
        }
        if (state is TasksLoding) {
          if (state.driverDetailData != null &&
              state.driverHistoryResponse == null) {
            return Center(
              child: CircularProgressIndicator(color: myTheme.globalColor),
            );
          } else {
            return const SizedBox();
          }
        } else
          if (state is TasksFinish && state.driverDetailData != null|| state is TasksLightLoad) {
          return Row(
            children: [
              // ===================== CHAP USTUN =====================
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.only(left: 16.w, right: 8.w),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          // 1. Haydovchi ma'lumotlari
                          SliverToBoxAdapter(
                            child: Container(
                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTileWidget(
                                    selected: Text(
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      state.driverDetailData?.driver.name ?? "",
                                      style: AppTextStyles.style16.copyWith(
                                        color: myTheme.text,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    unselected: Text(
                                      AuthRepository.formatUzbekPhone(
                                        state.driverDetailData?.driver.phone ??
                                            "901234567",
                                      ),
                                      style: AppTextStyles.style12.copyWith(
                                        color: myTheme.text.withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: null,
                                    leading1: state.driverDetailData?.driver
                                        .avatarUrl ==
                                        null
                                        ? CircleAvatar(
                                      radius: 28.r,
                                      backgroundColor: widget.color,
                                      child: Text(
                                        getInitials(
                                          state.driverDetailData?.driver
                                              .name,
                                        ),
                                        style: AppTextStyles.style14
                                            .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: myTheme.textColor,
                                        ),
                                      ),
                                    )
                                        : state is TasksLightLoad
                                        ? CircleAvatar(
                                      backgroundColor: myTheme
                                          .globalColor
                                          .withValues(alpha: 0.1),
                                      radius: 40.r,
                                      child: Center(
                                        child:
                                        CircularProgressIndicator(
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                    )
                                        : state.image != null
                                        ? GestureDetector(
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          barrierDismissible:
                                          false,
                                          requestFocus: false,
                                          builder: (context) {
                                            return OpenImges();
                                          },
                                        );
                                      },
                                      child: CircleAvatar(
                                        backgroundImage:
                                        FileImage(
                                          state.image!,
                                          scale: 1,
                                        ),
                                        radius: 40.r,
                                      ),
                                    )
                                        : CircleAvatar(
                                      backgroundColor: myTheme
                                          .globalColor
                                          .withValues(alpha: 0.1),
                                      radius: 40.r,
                                      child: const Icon(
                                          Icons.person_2_outlined),
                                    ),
                                    trailing: GestureDetector(
                                      onTap: () {
                                        authRepository.callNumber(
                                          state.driverDetailData!.driver.phone,
                                        );
                                      },
                                      child: CircleAvatar(
                                        radius: 22.r,
                                        backgroundColor: myTheme
                                            .unselctedCardColor
                                            .withValues(alpha: 0.5),
                                        child: Image.asset(
                                          "assets/img_23.png",
                                          height: 17.h,
                                          width: 17.w,
                                          color: myTheme.globalColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: 14.w,
                                    ),
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.calendar_today_outlined,
                                                size: 16.w,
                                                color: myTheme.text,
                                              ),
                                              SizedBox(width: 6.w),
                                              Flexible(
                                                child: Column( mainAxisAlignment: .center,mainAxisSize: .min,crossAxisAlignment: .start,
                                                  children: [
                                                    Flexible(
                                                      child: Text(maxLines: 1,overflow: .ellipsis,
                                                        "Ro'yxatdan o'tgan:\n",
                                                        style: AppTextStyles.style13
                                                            .copyWith(
                                                          color: myTheme.text,
                                                        ),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: Text(maxLines: 1,overflow: .ellipsis,
                                                        AuthRepository.formatDate(state.driverDetailData!.driver.createdAt!),
                                                        style: AppTextStyles.style13
                                                            .copyWith(
                                                          color: myTheme.text,
                                                        ),
                                                      ),
                                                    ),
                                                  ],

                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Flexible(
                                          child: Container(
                                            height: 28.h,
                                            width: 122.w,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                              BorderRadius.circular(8.r),
                                              border: Border.all(
                                                width: 2.w,
                                                color: myTheme.text,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                              children: [
                                                Container(
                                                  alignment: Alignment.center,
                                                  height: 28.h,
                                                  width: 30.w,
                                                  decoration: BoxDecoration(
                                                    color: myTheme.unselctedColor
                                                        .withValues(alpha: 0.3),
                                                    border: Border(
                                                      right: BorderSide(
                                                        color: myTheme
                                                            .unselctedColor,
                                                      ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    state.driverDetailData!
                                                        .driver.carNumber
                                                        .substring(0, 2),
                                                    style: AppTextStyles.style12
                                                        .copyWith(
                                                      color: myTheme.text,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  AuthRepository
                                                      .formatUzbekCarNumber(
                                                    state.driverDetailData!
                                                        .driver.carNumber,
                                                  ),
                                                  style: AppTextStyles.style12
                                                      .copyWith(
                                                    color: myTheme.text,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  "uz",
                                                  style: AppTextStyles.style12
                                                      .copyWith(
                                                    color: myTheme.globalColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16.w),
                                    child: SizedBox(
                                      height: 38.h,
                                      width:
                                      MediaQuery.of(context).size.width,
                                      child: ElevatedButton(
                                        style: AppTextFormStyle
                                            .buttonStyleBorder(
                                          background:
                                          myTheme.unselctedCardColor,
                                          foreground: myTheme.text,
                                        ),
                                        onPressed: () {
                                          final tasksCubit =
                                          context.read<TasksCubit>();
                                          final homleCubit =
                                          context.read<HomleCubit>();
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => DriverAddEdit(
                                                driverName: state
                                                    .driverDetailData!
                                                    .driver
                                                    .name,
                                                driverPhoneNumber: state
                                                    .driverDetailData!
                                                    .driver
                                                    .phone,
                                                licensePlate: state
                                                    .driverDetailData!
                                                    .driver
                                                    .carNumber,
                                                id: widget.id,
                                                unpaidPechatsCount: state
                                                    .driverDetailData!
                                                    .driver
                                                    .unpaidPechatsCount
                                                    .toString(),
                                                unpaidPechatsSum: state
                                                    .driverDetailData!
                                                    .driver
                                                    .unpaidPechatsSum
                                                    .toString(),
                                              ),
                                            ),
                                          ).then((_) {
                                            tasksCubit.show(
                                              widget.id,
                                              1,
                                              widget.carNumber,
                                            );
                                            homleCubit.historyHomePage(1);
                                          });
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.edit_outlined,
                                                size: 18.w),
                                            Text(
                                              " Haydovchini tahrirlash",
                                              style: AppTextStyles.style14,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                ],
                              ),
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: 14.h)),

                          // 2. Muhrlar balansi + Qarz balansi
                          SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 16.w),
                              decoration: AppTextFormStyle.container(
                                color: myTheme.cardColor,
                                shadow: true,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Muhrlar balansi",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Haydovchining joriy hisobi",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/img_41.png",
                                      assetsColor: myTheme.globalColor,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration:
                                      AppTextFormStyle.container(
                                        borderColor: myTheme.globalColor
                                            .withValues(alpha: 0.5),
                                        color: myTheme.globalColor
                                            .withValues(alpha: 0.05),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Divider(
                                    color: myTheme.text.withValues(alpha: 0.2),
                                    height: 1.w,
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "QOLGAN MUHRLAR",
                                        style: AppTextStyles.style12.copyWith(
                                          color: myTheme.text
                                              .withValues(alpha: 0.9),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        "UMUMIY QIYMAT",
                                        style: AppTextStyles.style12.copyWith(
                                          color: myTheme.text
                                              .withValues(alpha: 0.9),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            state.driverDetailData!.driver
                                                .unpaidPechatsCount
                                                .toString(),
                                            style: AppTextStyles.style22
                                                .copyWith(color: myTheme.text),
                                          ),
                                          Text(
                                            " ta",
                                            style: AppTextStyles.style16
                                                .copyWith(color: myTheme.text),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            AuthRepository.formatSum(
                                              state.driverDetailData!.driver
                                                  .unpaidPechatsSum
                                                  .toString(),
                                            ),
                                            style: AppTextStyles.style22
                                                .copyWith(
                                              color: myTheme.globalColor,
                                            ),
                                          ),
                                          Text(
                                            " so'm",
                                            style: AppTextStyles.style16
                                                .copyWith(
                                              color: myTheme.globalColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: 14.w,
                                    ),
                                    margin: EdgeInsets.symmetric(
                                        vertical: 10.h),
                                    decoration: AppTextFormStyle.container(
                                      color: myTheme.unselctedCardColor
                                          .withValues(alpha: 0.7),
                                    ),
                                    child: IntrinsicHeight(
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Jami berilgan",
                                                  style: AppTextStyles.style12
                                                      .copyWith(
                                                    color: myTheme.text
                                                        .withValues(
                                                        alpha: 0.9),
                                                    fontWeight:
                                                    FontWeight.w500,
                                                  ),
                                                ),
                                                Text(
                                                  "${state.driverDetailData!.driver.totalPechatsCount} ta",
                                                  style: AppTextStyles.style16
                                                      .copyWith(
                                                    color: myTheme.text,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          VerticalDivider(
                                            color: myTheme.text
                                                .withValues(alpha: 0.2),
                                            width: 1.w,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Naqdlashtirilgan",
                                                  style: AppTextStyles.style12
                                                      .copyWith(
                                                    color: myTheme.text
                                                        .withValues(
                                                        alpha: 0.9),
                                                    fontWeight:
                                                    FontWeight.w500,
                                                  ),
                                                ),
                                                Text(
                                                  "${state.driverDetailData!.driver.paidPechatsCount} ta",
                                                  style: AppTextStyles.style16
                                                      .copyWith(
                                                    color: myTheme.text,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Divider(
                                    color: myTheme.text.withValues(alpha: 0.2),
                                    height: 1.w,
                                  ),
                                  SizedBox(height: 16.h),
                                  ListTileWidget2(
                                    padding: true,
                                    title: Text(
                                      "Qarz balansi",
                                      style: AppTextStyles.style14.copyWith(
                                        color: myTheme.text,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "To'lov holati hisoboti",
                                      style: AppTextStyles.style10.copyWith(
                                        color: myTheme.text
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                    leading: ContainerWidget(
                                      vertical: 36.r,
                                      horizontal: 36.r,
                                      assets: "assets/dollar.png",
                                      assetsColor: myTheme.logUot,
                                      assetsHorizontal: 16.r,
                                      assetsVertical: 16.r,
                                      boxDecoration:
                                      AppTextFormStyle.container(
                                        borderColor: myTheme.logUot
                                            .withValues(alpha: 0.5),
                                        color: myTheme.logUot
                                            .withValues(alpha: 0.05),
                                      ),
                                    ),
                                    trailing: ContainerWidget(
                                      text: Text(
                                        state.driverDetailData?.debt
                                            .remainingAmount !=
                                            0
                                            ? "Qarzdorlik bor"
                                            : "Qarzdorlik yo'q",
                                        style: AppTextStyles.style10.copyWith(
                                          color: myTheme.logUot,
                                        ),
                                      ),
                                      boxDecoration:
                                      AppTextFormStyle.container(
                                        borderColor: myTheme.logUot
                                            .withValues(alpha: 0.5),
                                        color: myTheme.logUot
                                            .withValues(alpha: 0.05),
                                      ),
                                      vertical: 20.w,
                                      horizontal: 70.w,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 14.w,
                                            horizontal: 8.h,
                                          ),
                                          decoration:
                                          AppTextFormStyle.container(
                                            borderColor: myTheme.text
                                                .withValues(alpha: 0.5),
                                            color: myTheme.text
                                                .withValues(alpha: 0.1),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Olingan",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.text
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                              Text(
                                                AuthRepository.formatSum(
                                                  state.driverDetailData!
                                                      .debt.totalDebt
                                                      .toString(),
                                                ),
                                                style: AppTextStyles.style13
                                                    .copyWith(
                                                  color: myTheme.text,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "so'm",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.text
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 14.w,
                                            horizontal: 8.h,
                                          ),
                                          decoration:
                                          AppTextFormStyle.container(
                                            borderColor: myTheme.phonColor
                                                .withValues(alpha: 0.5),
                                            color: myTheme.phonColor
                                                .withValues(alpha: 0.1),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "To'langan",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.phonColor
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                              Text(
                                                AuthRepository.formatSum(
                                                  state.driverDetailData!
                                                      .debt.paidAmount
                                                      .toString(),
                                                ),
                                                style: AppTextStyles.style13
                                                    .copyWith(
                                                  color: myTheme.phonColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "so'm",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.phonColor
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 14.w,
                                            horizontal: 8.h,
                                          ),
                                          decoration:
                                          AppTextFormStyle.container(
                                            borderColor: myTheme.logUot
                                                .withValues(alpha: 0.5),
                                            color: myTheme.logUot
                                                .withValues(alpha: 0.1),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Qoldiq",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.logUot
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                              Text(
                                                AuthRepository.formatSum(
                                                  state.driverDetailData!
                                                      .debt.remainingAmount
                                                      .toString(),
                                                ),
                                                style: AppTextStyles.style13
                                                    .copyWith(
                                                  color: myTheme.logUot,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "so'm",
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.logUot
                                                      .withValues(alpha: 0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: 14.h)),

                          // 3. Tezkor operatsiyalar (Muhr)
                          SliverToBoxAdapter(
                            child: BlocBuilder<TasksCubit, TasksState>(
                              builder: (context, state) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16.h, horizontal: 16.w),
                                  decoration: AppTextFormStyle.container(
                                    color: myTheme.cardColor,
                                    shadow: true,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      ListTileWidget2(
                                        padding: true,
                                        title: Text(
                                          "Tezkor operatsiyalar",
                                          style: AppTextStyles.style14
                                              .copyWith(
                                            color: myTheme.text,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "Bir bosishda muhr amali",
                                          style: AppTextStyles.style10
                                              .copyWith(
                                            color: myTheme.text
                                                .withValues(alpha: 0.9),
                                          ),
                                        ),
                                        leading: ContainerWidget(
                                          vertical: 36.r,
                                          horizontal: 36.r,
                                          assets: "assets/flash.png",
                                          assetsColor: myTheme.phonColor,
                                          assetsHorizontal: 16.r,
                                          assetsVertical: 16.r,
                                          boxDecoration:
                                          AppTextFormStyle.container(
                                            borderColor: myTheme.phonColor
                                                .withValues(alpha: 0.5),
                                            color: myTheme.phonColor
                                                .withValues(alpha: 0.05),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 3.h,
                                          horizontal: 3.w,
                                        ),
                                        margin: EdgeInsets.symmetric(
                                            vertical: 10.h),
                                        decoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.unselctedCardColor
                                              .withValues(alpha: 0.7),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: state
                                                        .rapidOperations
                                                        ? myTheme
                                                        .unselctedCardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.globalColor
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: state
                                                        .rapidOperations
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),
                                                  onPressed: () {
                                                    context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      false,
                                                      state
                                                          .selectedIndex,
                                                      state.type,
                                                      state.debt,
                                                      state.isDebt,
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.add,
                                                          size: 18.w),
                                                      Text(
                                                        " Muhr berish",
                                                        style: AppTextStyles
                                                            .style14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: !state
                                                        .rapidOperations
                                                        ? myTheme
                                                        .unselctedCardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.globalColor
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: !state
                                                        .rapidOperations
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),
                                                  onPressed: () {
                                                    context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      true,
                                                      state
                                                          .selectedIndex,
                                                      state.type,
                                                      state.debt,
                                                      state.isDebt,
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Image.asset(
                                                        "assets/img_24.png",
                                                        width: 16.w,
                                                        color: !state
                                                            .rapidOperations
                                                            ? myTheme.text
                                                            : myTheme
                                                            .globalColor,
                                                      ),
                                                      Flexible(
                                                        child: Text(maxLines: 1,overflow: .ellipsis,
                                                          " Naqdlashtirish",
                                                          style: AppTextStyles
                                                              .style14,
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
                                      state.rapidOperations
                                          ? Cash(id: widget.id)
                                          : Repidoperations(id: widget.id),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: 14.h)),

                          // 4. Qarz operatsiyalari
                          SliverToBoxAdapter(
                            child: BlocBuilder<TasksCubit, TasksState>(
                              builder: (context, state) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16.h, horizontal: 16.w),
                                  decoration: AppTextFormStyle.container(
                                    color: myTheme.cardColor,
                                    shadow: true,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      ListTileWidget2(
                                        padding: true,
                                        title: Text(
                                          "Qarz operatsiyalari",
                                          style: AppTextStyles.style14
                                              .copyWith(
                                            color: myTheme.text,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "Berish va uzish amallari",
                                          style: AppTextStyles.style10
                                              .copyWith(
                                            color: myTheme.text
                                                .withValues(alpha: 0.9),
                                          ),
                                        ),
                                        leading: ContainerWidget(
                                          vertical: 36.r,
                                          horizontal: 36.r,
                                          assets: "assets/money.png",
                                          assetsColor: myTheme.logUot,
                                          assetsHorizontal: 16.r,
                                          assetsVertical: 16.r,
                                          boxDecoration:
                                          AppTextFormStyle.container(
                                            borderColor: myTheme.logUot
                                                .withValues(alpha: 0.5),
                                            color: myTheme.logUot
                                                .withValues(alpha: 0.05),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 3.h,
                                          horizontal: 3.w,
                                        ),
                                        decoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.unselctedCardColor
                                              .withValues(alpha: 0.7),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: state.debt
                                                        ? myTheme
                                                        .unselctedCardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.logUot
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: state.debt
                                                        ? myTheme.text
                                                        : myTheme.logUot,
                                                  ),
                                                  onPressed: () {
                                                    context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state
                                                          .rapidOperations,
                                                      state
                                                          .selectedIndex,
                                                      state.type,
                                                      false,
                                                      state.isDebt,
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.add,
                                                          size: 18.w),
                                                      Text(
                                                        " Qarz berish",
                                                        style: AppTextStyles
                                                            .style14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: !state.debt
                                                        ? myTheme
                                                        .unselctedCardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.phonColor
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: !state.debt
                                                        ? myTheme.text
                                                        : myTheme.phonColor,
                                                  ),
                                                  onPressed: () {
                                                    context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state
                                                          .rapidOperations,
                                                      state
                                                          .selectedIndex,
                                                      state.type,
                                                      true,
                                                      state.isDebt,
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                          Icons
                                                              .check_circle_outline,
                                                          size: 18.w),
                                                      Text(
                                                        " Qarzni uzish",
                                                        style: AppTextStyles
                                                            .style14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      state.debt
                                          ? DebtPayCard(
                                          totalDebt: state
                                              .driverDetailData!
                                              .debt
                                              .remainingAmount,
                                          id: widget.id)
                                          : DebtAddCard(id: widget.id),
                                      SizedBox(height: 9.h),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===================== O‘NG USTUN (Tarix) =====================
              Expanded(
                child: AppSmartRefresher(
                  onLoading: () =>
                  state.isDebt ? _debtsOnLoading() : _onLoading(),
                  onRefresh: () =>
                  state.isDebt ? _debtsOnRefresh() : _onRefresh(),
                  controller: _refreshController,
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.only(right: 16.w, left: 8.w),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            // Sarlavha + toggle
                            SliverToBoxAdapter(
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Operatsiyalar tarixi",
                                        style: AppTextStyles.style16.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      Text(
                                        "OXIRGI HARAKATLAR",
                                        style: AppTextStyles.style10.copyWith(
                                          color: myTheme.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12.h),
                                  BlocBuilder<TasksCubit, TasksState>(
                                    builder: (context, state) {
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 3.h,
                                          horizontal: 3.w,
                                        ),
                                        decoration:
                                        AppTextFormStyle.container(
                                          color: myTheme.cardColor
                                              .withValues(alpha: 0.7),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: state.isDebt
                                                        ? myTheme.cardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.globalColor
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: state.isDebt
                                                        ? myTheme.text
                                                        : myTheme.globalColor,
                                                  ),
                                                  onPressed: () async{
                                                  await  context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state
                                                          .rapidOperations,
                                                      null,
                                                      state.type,
                                                      state.debt,
                                                      false,
                                                    );
                                                  _refreshController.refreshCompleted();
                                                  _refreshController.resetNoData();
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.add,
                                                          size: 18.w),
                                                      Text(
                                                        " Muhr tarixi",
                                                        style: AppTextStyles
                                                            .style14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: SizedBox(
                                                height: 48.h,
                                                child: ElevatedButton(
                                                  style: AppTextFormStyle
                                                      .buttonStyleBorder(
                                                    button: true,
                                                    padding: true,
                                                    background: !state.isDebt
                                                        ? myTheme.cardColor
                                                        .withValues(
                                                        alpha: 0.6)
                                                        : myTheme.logUot
                                                        .withValues(
                                                        alpha: 0.1),
                                                    foreground: !state.isDebt
                                                        ? myTheme.text
                                                        : myTheme.logUot,
                                                  ),
                                                  onPressed: () async{
                                                   await context
                                                        .read<TasksCubit>()
                                                        .onTap(
                                                      state.value,
                                                      state.hidingData,
                                                      state
                                                          .rapidOperations,
                                                      null,
                                                      state.type,
                                                      state.debt,
                                                      true,
                                                    );
                                                   _refreshController.refreshCompleted();
                                                   _refreshController.resetNoData();
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                          Icons
                                                              .check_circle_outline,
                                                          size: 18.w),
                                                      Text(
                                                        " Qarz tarixi",
                                                        style: AppTextStyles
                                                            .style14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 12.h),
                                ],
                              ),
                            ),

                            // Tarix listi
                            state.isDebt
                                ? SliverList.builder(
                              itemCount:
                              state.debtHistoryResponse?.data.length ?? 0,
                              itemBuilder: (context, index) {
                                final item =
                                state.debtHistoryResponse!.data[index];

                                // Sizdagi mavjud ochilgan holat
                                if (state.selectedIndex == index) {
                                  return DebtsOfOperations(item: item,);
                                }

                                final isDebt = item.isDebt;
                                final debt = item.debt;
                                final payment = item.payment;

                                final title = isDebt
                                    ? "Qarz #${debt!.id}"
                                    : "To'lov #${payment!.id}";

                                final amount = isDebt
                                    ? debt!.remainingAmount
                                    : payment!.amount;

                                final color = isDebt
                                    ?amount==0?myTheme.phonColor: myTheme.logUot
                                    : myTheme.phonColor;

                                return Container(
                                  margin: EdgeInsets.symmetric(vertical: 8.h),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: myTheme.textColor,
                                    borderRadius: BorderRadius.circular(22.r),
                                    border: isDebt
                                        ? Border.all(
                                      color: myTheme.logUot.withValues(
                                        alpha: 0.2,
                                      ),
                                    )
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 3,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(22.r),
                                    onTap: () {
                                      context.read<TasksCubit>().onTap(
                                        state.value,
                                        state.hidingData,
                                        state.rapidOperations,
                                        index,
                                        state.type,
                                        state.debt,
                                        state.isDebt,
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        // Chapdagi icon
                                        Container(
                                          width: 52.w,
                                          height: 52.h,
                                          decoration: BoxDecoration(
                                            color: color.withValues(
                                              alpha: 0.08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              17.r,
                                            ),
                                            border: Border.all(
                                              color: color.withValues(
                                                alpha: 0.2,
                                              ),
                                            ),
                                          ),
                                          child: Icon(
                                            isDebt ? Icons.add : Icons.check,
                                            color: color,
                                            size: 23.w,
                                          ),
                                        ),

                                        SizedBox(width: 12.w),

                                        // Markaziy ma'lumotlar
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      title,
                                                      maxLines: 1,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                      style: AppTextStyles
                                                          .style14
                                                          .copyWith(
                                                        color: myTheme.text,
                                                        fontWeight:
                                                        FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),

                                                  SizedBox(width: 8.w),

                                                  isDebt?      Flexible(
                                                    child: Container(
                                                      padding:
                                                      EdgeInsets.symmetric(
                                                        horizontal: 8.w,
                                                        vertical: 3.h,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: color.withValues(
                                                          alpha: 0.08,
                                                        ),
                                                        borderRadius:
                                                        BorderRadius.circular(
                                                          6.r,
                                                        ),
                                                        border: Border.all(
                                                          color: color
                                                              .withValues(
                                                            alpha: 0.2,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Text(

                                                        amount==0?"To'liq yopilgan" :"Hozirgi qoldiq: ${AuthRepository.formatSum(amount.toString())}",

                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: AppTextStyles
                                                            .style10
                                                            .copyWith(
                                                          color: color,
                                                          fontWeight:
                                                          FontWeight
                                                              .bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ):SizedBox.shrink(),
                                                ],
                                              ),

                                              SizedBox(height: 7.h),

                                              Text(
                                                AuthRepository.formatDate(
                                                    item.createdAt??DateTime.now()
                                                ),

                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextStyles.style12
                                                    .copyWith(
                                                  color: myTheme.text
                                                      .withValues(
                                                    alpha: 0.75,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(width: 10.w),

                                        // O'ngdagi summa
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              isDebt? amount==0?"${AuthRepository.formatSum(debt!.totalAmount.toString())} so'm":   "${AuthRepository.formatSum(amount.toString())} so'm" :  "${AuthRepository.formatSum(amount.toString())} so'm",
                                              maxLines: 1,
                                              style: AppTextStyles.style14
                                                  .copyWith(
                                                color: myTheme.text,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            isDebt? amount==0?SizedBox():   SizedBox(height: 5.h): SizedBox(height: 5.h),

                                            isDebt? amount==0?SizedBox(): Text(
                                              isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                              style: AppTextStyles.style10
                                                  .copyWith(
                                                color: myTheme.text
                                                    .withValues(alpha: 0.6),
                                              ),
                                            )  :Text(
                                              isDebt ? amount==0?"":"Qoldiq" : "To'lov",
                                              style: AppTextStyles.style10
                                                  .copyWith(
                                                color: myTheme.text
                                                    .withValues(alpha: 0.6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            )
                                : SliverList.builder(
                              itemCount: state.driverHistoryResponse !=
                                  null
                                  ? state.driverHistoryResponse!.data
                                  .length
                                  : 0,
                              itemBuilder: (context, index) {
                                if (state.selectedIndex == index) {
                                  return HistoryOfOperations();
                                } else {
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 3.h,
                                      horizontal: 3.w,
                                    ),
                                    margin: EdgeInsets.symmetric(
                                        vertical: 5.h),
                                    decoration:
                                    AppTextFormStyle.container(
                                      color: myTheme.textColor,
                                      shadow: true,
                                    ),
                                    child: ListTileWidget(
                                      widget: false,
                                      icoBool: true,
                                      onTap: () {
                                        context
                                            .read<TasksCubit>()
                                            .onTap(
                                          state.value,
                                          state.hidingData,
                                          state.rapidOperations,
                                          index,
                                          state.type,
                                          state.debt,
                                          state.isDebt,
                                        );
                                      },
                                      color: myTheme.unselctedColor,
                                      trailing: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            state
                                                .driverHistoryResponse!
                                                .data[index]
                                                .action ==
                                                "pay"
                                                ? "${state.driverHistoryResponse!.data[index].count} muhr"
                                                : "1 ta muhr",
                                            style: AppTextStyles
                                                .style14
                                                .copyWith(
                                              color: myTheme.phonColor,
                                              fontWeight:
                                              FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            state
                                                .driverHistoryResponse!
                                                .data[index]
                                                .summa
                                                .toString(),
                                            style: AppTextStyles
                                                .style14
                                                .copyWith(
                                              color: myTheme.text,
                                            ),
                                          ),
                                        ],
                                      ),
                                      selected: Text(
                                        textAlign: TextAlign.start,
                                        state
                                            .driverHistoryResponse!
                                            .data[index]
                                            .action ==
                                            "pechat"
                                            ? "Muhr berildi"
                                            : "Naqdlashtirish",
                                        style: AppTextStyles.style14
                                            .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: myTheme.text,
                                        ),
                                      ),
                                      unselected: Text(
                                        textAlign: TextAlign.start,
                                        AuthRepository.formatDate(
                                          state
                                              .driverHistoryResponse!
                                              .data[index]
                                              .createdAt!,
                                        ),
                                        style: AppTextStyles.style13
                                            .copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: myTheme.text
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                      leading: ContainerWidget(
                                        vertical: 46.h,
                                        horizontal: 44.w,
                                        assets: state
                                            .driverHistoryResponse!
                                            .data[index]
                                            .action ==
                                            "pechat"
                                            ? "assets/money.png"
                                            : "assets/img_22.png",
                                        assetsHorizontal: 16.75,
                                        assetsVertical: 17.5,
                                        assetsColor: state
                                            .driverHistoryResponse!
                                            .data[index]
                                            .action ==
                                            "pechat"
                                            ? myTheme.phonColor
                                            : myTheme.globalColor,
                                        boxDecoration:
                                        AppTextFormStyle.container(
                                          color: state
                                              .driverHistoryResponse!
                                              .data[index]
                                              .action ==
                                              "pechat"
                                              ? myTheme.phonColor
                                              .withValues(
                                              alpha: 0.1)
                                              : myTheme.globalColor
                                              .withValues(
                                              alpha: 0.1),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        } else {
          return Center(
            child: Text(
              "Ma'lumot topilmadi",
              style: AppTextStyles.style14.copyWith(color: myTheme.text),
            ),
          );
        }
      },
      listener: (BuildContext context, TasksState state) {
        if (state is TasksLoding && state.driverDetailData == null) {
          if (!isLoadingShown) {
            isLoadingShown = true;
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              useRootNavigator: true,
              builder: (_) => PopScope(
                canPop: false,
                child: Center(
                  child: CircularProgressIndicator(
                      color: myTheme.globalColor),
                ),
              ),
            ).then((_) => isLoadingShown = false);
          }
        } else {
          if (isLoadingShown) {
            Navigator.of(context, rootNavigator: true).pop();
            isLoadingShown = false;
          }
        }
      },
    );
  }
}