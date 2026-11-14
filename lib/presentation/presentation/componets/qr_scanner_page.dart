import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pechat_pay/logon/bottom_navigation_bar/bottom_navigation_bar_cubit.dart';
import 'package:pechat_pay/presentation/presentation/componets/serarch_bar.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage>
    with SingleTickerProviderStateMixin {
  static const int _tabIndex = 2; // skaner tabining indeksi

  final MobileScannerController _controller =
  MobileScannerController(autoStart: false);
  late final AnimationController _lineAnim;
  bool _topildi = false;

  @override
  void initState() {
    super.initState();
    _lineAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Agar sahifa shu tabda ochilgan bo'lsa, kamerani yoqamiz
    if (context.read<BottomNavigationBarCubit>().state.currentIndex ==
        _tabIndex) {
      _controller.start();
    }
  }

  @override
  void dispose() {
    _lineAnim.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _natija(String code) {
    if (_topildi) return;
    _topildi = true;
    debugPrint('QR natija: $code');
    print("salm  $code");
    // Bu yerda natija bilan nima qilishni yozasiz
    // Qayta skanerlash kerak bo'lsa: _topildi = false;
  }


  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocListener<BottomNavigationBarCubit, dynamic>(
      listener: (context, state) {
        if (state.currentIndex == _tabIndex) {
          _controller.start();
        } else {
          _controller.stop();
        }
      },
      child: Scaffold(
        appBar: context.read<BottomNavigationBarCubit>().state.currentIndex !=
            _tabIndex
            ? AppBar(title: const Text('QR Kodni skanerlash'))
            : null,
        body: Column(
          children: [
            // Kamera qismi: qolgan joyni egallaydi
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final frame =
                    (c.maxWidth * 0.65).clamp(0.0, c.maxHeight * 0.55);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        MobileScanner(
                          controller: _controller,
                          onDetect: (capture) {
                            final code =
                                capture.barcodes.firstOrNull?.rawValue;
                            if (code != null) _natija(code);
                          },
                        ),

                        // Pastki qorayish
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                        ),

                        // "Skaner faol"
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Chip(
                              avatar: Icon(Icons.circle,
                                  size: 10, color: cs.primary),
                              label: const Text('Skaner faol'),
                              backgroundColor:
                              Colors.black.withValues(alpha: 0.45),
                              labelStyle: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),

                        // Ramka + chiziq
                        Center(
                          child: SizedBox(
                            width: frame,
                            height: frame,
                            child: Stack(
                              children: [
                                CustomPaint(
                                  size: Size(frame, frame),
                                  painter: _CornerPainter(cs.primary),
                                ),
                                AnimatedBuilder(
                                  animation: _lineAnim,
                                  builder: (_, __) => Positioned(
                                    top: _lineAnim.value * (frame - 2),
                                    left: 8,
                                    right: 8,
                                    child: Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: cs.primary,
                                        boxShadow: [
                                          BoxShadow(
                                            color: cs.primary
                                                .withValues(alpha: 0.6),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Matn va tugmalar
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "QR kodni ramka ichiga to'g'rilang",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 13),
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
            ),

            // Pastdagi karta
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card.filled(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () {
                    // Avtomobil raqami bo'yicha qidirish sahifasiga o'tish
                  },
                  leading: CircleAvatar(
                    backgroundColor: cs.primaryContainer,
                    child: Icon(Icons.directions_car_outlined,
                        color: cs.onPrimaryContainer),
                  ),
                  title: const Text(
                    "Avtomobil raqami bo'yicha qidirish",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    "Kamerada muammo bo'lsa yoki QR eskirgan bo'lsa",
                    style: TextStyle(fontSize: 11, color: cs.primary),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                onLongPress: (){
                  // Navigator.push o'rniga shuni yozasiz:
                  showSearch(
                    context: context,
                    delegate: SerarchBar(),
                  );
                },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const len = 36.0;
    const r = 14.0;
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