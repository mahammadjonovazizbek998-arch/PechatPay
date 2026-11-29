import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';
import 'package:pechat_pay/logon/theme/theme_cubit.dart';
import 'package:pechat_pay/presentation/presentation/main_home_peges.dart';
import 'package:pechat_pay/presentation/sin_in/sin_in.dart';

import 'data/get_it/get_it.dart';
import 'data/theme/theme_class.dart';
import 'logon/bottom_navigation_bar/bottom_navigation_bar_cubit.dart';
import 'logon/home/homle_cubit.dart';
import 'logon/login/login_cubit.dart';
import 'logon/profil/profil_cubit.dart';
import 'logon/tasks/tasks_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupServiceLocator();

  // Telefon portret holatida qoladi.
  // Planshet erkin aylanishi mumkin.
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final shortest = view.physicalSize.shortestSide / view.devicePixelRatio;

  if (shortest < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: sl<LoginCubit>()),
        BlocProvider.value(value: sl<ProfilCubit>()),
        BlocProvider.value(value: sl<TasksCubit>()),
        BlocProvider.value(value: sl<HomleCubit>()),
        BlocProvider.value(value: sl<BottomNavigationBarCubit>()),
        BlocProvider.value(value: sl<DashboardCubit>()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // Katta planshet uchun UI masshtabi.
  static const double _tabletScale = 1.25;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<List<ConnectivityResult>>? subscription;
  bool _isConnectivity = true;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    subscription = Connectivity().onConnectivityChanged.listen((result) {
      setState(() {
        _isConnectivity = !result.contains(ConnectivityResult.none);
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final shortestSide = size.shortestSide;

    final bool isPhone = shortestSide < 600;

    final Size designSize = isPhone
        ? const Size(390, 884)
        : Size(size.width / MyApp._tabletScale, size.height / MyApp._tabletScale);

    return ScreenUtilInit(
      designSize: designSize,
      minTextAdapt: false,
      splitScreenMode: false,
      builder: (context, child) {
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, state) {
            final bool isTheme = state.theme ?? true;

            return MaterialApp(
              debugShowCheckedModeBanner: false,

              builder: (context, child) {
                final mq = MediaQuery.of(context);

                return MediaQuery(
                  data: mq.copyWith(
                    textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.1),
                  ),
                  child: Stack(
                    children: [
                      child!,
                      if (!_isConnectivity)
                        const Positioned.fill(child: Network()),
                    ],
                  ),
                );
              },

              themeMode: isTheme ? ThemeMode.light : ThemeMode.dark,

              theme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.light,
                colorSchemeSeed: lightCustom.globalColor,
                scaffoldBackgroundColor: lightCustom.globalBackgroundColor,
                extensions: [lightCustom],
              ),

              darkTheme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                colorSchemeSeed: darkCustom.globalColor,
                scaffoldBackgroundColor: darkCustom.globalBackgroundColor,
                extensions: [darkCustom],
              ),

              home:_isConnectivity? BlocBuilder<ThemeCubit, ThemeState>(
                builder: (ctx, state) {
                  if (state is! ThemeFinish) {
                    return const CircularIndicator();
                  }

                  return BlocBuilder<LoginCubit, LoginState>(
                    builder: (context, stateToken) {
                      if (stateToken is LoginLoding &&
                          stateToken.token != null &&
                          stateToken.token!.token == '') {
                        return const CircularIndicator();
                      }

                      if (stateToken.token == null ||
                          stateToken.token?.token == '') {
                        return const SinIn();
                      }

                      return MainHomePeges(
                        // Bu parametrni qabul qilish uchun
                        // MainHomePeges konstruktorini ham
                        // o'zgartirish kerak bo'lishi mumkin.
                      );
                    },
                  );
                },
              ):Network(),
            );
          },
        );
      },
    );
  }
}

class CircularIndicator extends StatelessWidget {
  const CircularIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          color: myTheme.globalColor.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class Network extends StatefulWidget {
  const Network({super.key});

  @override
  State<Network> createState() => _NetworkState();
}

class _NetworkState extends State<Network>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Internet belgisi
                ScaleTransition(
                  scale: _animation,
                  child: Container(
                    width: 170.w,
                    height: 170.w,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(
                        alpha: 0.08,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 125.w,
                        height: 125.w,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(
                            alpha: 0.12,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.wifi_off_rounded,
                          size: 65.sp,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 38.h),

                // Sarlavha
                Text(
                  "Internet aloqasi mavjud emas",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23.sp,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),

                SizedBox(height: 14.h),

                // Izoh
                Text(
                  "PechatPay ilovasidan foydalanish uchun "
                      "internetga ulanishingiz kerak. "
                      "Wi-Fi yoki mobil internetni yoqing.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                    color: colors.onSurface.withValues(
                      alpha: 0.65,
                    ),
                  ),
                ),

                SizedBox(height: 32.h),

                // Holat
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9.w,
                        height: 9.w,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 9.w),
                      Text(
                        "Aloqa uzilgan",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 35.h),

                // Tavsiya
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: colors.primary,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Internetni yoqib qayta urinib ko'ring",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colors.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}