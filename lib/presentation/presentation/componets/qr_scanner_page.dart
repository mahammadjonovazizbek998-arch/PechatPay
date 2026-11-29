import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pechat_pay/logon/bottom_navigation_bar/bottom_navigation_bar_cubit.dart';
import 'package:pechat_pay/presentation/presentation/componets/serarch_bar.dart';

import '../../../data/theme/theme_class.dart';

class QrScannerPage extends StatefulWidget {
  final bool isTablet;

  const QrScannerPage({super.key, this.isTablet = false});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage>
    with SingleTickerProviderStateMixin {
  static const int _tabIndex = 2;
  static const double _centerY =
      0.40; // ramka markazi (ekran balandligiga nisbatan)

  final MobileScannerController _controller = MobileScannerController(
    autoStart: false,
  );
  late final AnimationController _lineAnim;
  bool _topildi = false;

  @override
  void initState() {
    super.initState();
    _lineAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _controller.start();
  }

  @override
  void dispose() {
    _lineAnim.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _natija(String code) {
    if (_topildi) return;

    if (code.startsWith("id:")&& code.contains("carNumber:")){
      _topildi = true;
      Navigator.of(context).pop(code);
    }else{
      _topildi=false;
    }

    debugPrint('QR natija: $code');
    // Natija bilan nima qilishni shu yerda yozing.
    // Qayta skanerlash kerak bo'lsa: _topildi = false;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    return BlocListener<BottomNavigationBarCubit, dynamic>(
      listener: (context, state) {
        if (state.currentIndex == _tabIndex) {
          _controller.start();
        } else {
          _controller.stop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            final frame = 256.w.clamp(0.0, w * 0.8);
            final holeRect = Rect.fromCenter(
              center: Offset(w / 2, h * _centerY),
              width: frame,
              height: frame,
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Kamera
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    final code = capture.barcodes.firstOrNull?.rawValue;
                    if (code != null) _natija(code);
                  },
                ),

                // 2. Xira va qoraytirilgan fon (ramka ichi ochiq)
                Positioned.fill(
                  child: ClipPath(
                    clipper: _HoleClipper(holeRect, 16.r),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),

                // 3. Ramka burchaklari + yuguruvchi chiziq
                Positioned.fromRect(
                  rect: holeRect,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: Size(frame, frame),
                        painter: _CornerPainter(myTheme.globalColor),
                      ),
                      AnimatedBuilder(
                        animation: _lineAnim,
                        builder: (ctx, child) => Positioned(
                          top: 12.h + _lineAnim.value * (frame - 26.h),
                          left: 10.w,
                          right: 10.w,
                          child: Container(
                            height: 2.h,
                            decoration: BoxDecoration(
                              color: myTheme.globalColor,
                              boxShadow: [
                                BoxShadow(
                                  color: cs.primary.withValues(alpha: 0.7),
                                  blurRadius: 10.r,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. Ramka ostidagi pill
                Positioned(
                  top: holeRect.bottom + 16.h,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: BoxDecoration(
                              color: myTheme.globalColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "Kodni ramka ichiga to'g'rilang",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 5. Yuqori panel
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CircleButton(
                          icon: Icons.close,
                          onTap: () => Navigator.maybePop(context),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'QR Kodni skanerlash',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  "Haydovchi ilovasidagi QR kodni ko'rsating",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _CircleButton(
                          icon: Icons.search,
                          onTap: () => showSearch(
                            context: context,
                            delegate: SerarchBar(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 6. Pastki oq karta
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      18.h,
                      20.w,
                      18.h + MediaQuery.of(context).padding.bottom,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24.r),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                             widget.isTablet? "assets/verify.png":"assets/search-profile.png",
                              width: 20.w,
                              color: myTheme.globalColor,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                widget.isTablet?'QR skanerlanganda +1 muhr beriladi':"QR skanerlanganda  haydovchi profili ochiladi",
                                style: TextStyle(
                                  color: cs.onSurface,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                        widget.isTablet?  'Haydovchi hisobiga muhr avtomatik kiritiladi':"Tizim haydovchini tezkor aniqlaydi va uning shaxsiy hisob sahifasiga o'tadi",
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Yumaloq yarim shaffof tugma
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40.r,
          height: 40.r,
          child: Icon(icon, color: Colors.white, size: 20.r),
        ),
      ),
    );
  }
}

// Butun ekran minus yumaloq teshik (blur faqat teshikdan tashqarida)
class _HoleClipper extends CustomClipper<Path> {
  final Rect rect;
  final double radius;

  _HoleClipper(this.rect, this.radius);

  @override
  Path getClip(Size size) {
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
    );
  }

  @override
  bool shouldReclip(covariant _HoleClipper old) =>
      old.rect != rect || old.radius != radius;
}

// Burchakli ramka
class _CornerPainter extends CustomPainter {
  final Color color;

  _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.r
      ..strokeCap = StrokeCap.round;

    final len = 36.r;
    final r = 14.r;
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, h - len);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) => old.color != color;
}
