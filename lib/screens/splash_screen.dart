import 'package:flutter/material.dart';

import '../routes/app_routing.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _appTitle = 'Trainer Box';

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late final Animation<double> _slide = _step(0.0, 0.35, Curves.easeOutCubic);
  late final Animation<double> _open = _step(0.4, 0.7, Curves.easeInOut);
  late final Animation<double> _shine = _step(0.55, 0.85, Curves.easeOut);

  Animation<double> _step(double start, double end, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: curve),
      );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Cek token di SharedPreferences sambil animasi berjalan
    final tokenCheck = api.hasToken().catchError((_) => false);
    try {
      await _controller.forward().orCancel;
    } on TickerCanceled {
      return;
    }
    final loggedIn = await tokenCheck;
    if (!mounted) return;
    Navigator.pushReplacementNamed(
        context, loggedIn ? AppRouting.main : AppRouting.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF17324D),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: Offset(-width * (1 - _slide.value), 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [_box(), _buddy()],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Opacity(
                opacity: _shine.value.clamp(0.0, 1.0),
                child: const Text(
                  _appTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _box() {
    final shine = _shine.value.clamp(0.0, 1.0);

    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 20,
            child: Opacity(
              opacity: shine,
              child: Container(
                width: 180,
                height: 140,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                      colors: [Color(0xCCFFE29A), Color(0x00FFE29A)]),
                ),
              ),
            ),
          ),
          Positioned(
            top: 70 - 55 * shine,
            child: Opacity(
              opacity: shine,
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.star, color: Color(0xFFFFD166), size: 24),
                  SizedBox(width: 12),
                  Icon(Icons.auto_awesome, color: Colors.white, size: 44),
                  SizedBox(width: 12),
                  Icon(Icons.star, color: Color(0xFFFFD166), size: 24),
                ],
              ),
            ),
          ),
          Positioned(
            top: 115,
            child: Container(
              width: 150,
              height: 85,
              decoration: const BoxDecoration(
                color: Color(0xFF2A9D8F),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: const Center(
                child: Icon(Icons.bolt, color: Color(0xFFFFD166), size: 40),
              ),
            ),
          ),
          Positioned(
            top: 85,
            child: Transform.translate(
              offset: Offset(0, -12 * _open.value),
              child: Transform.rotate(
                angle: -0.6 * _open.value,
                alignment: Alignment.bottomLeft,
                child: Container(
                  width: 166,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF48BFB0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Maskot buatan sendiri
  Widget _buddy() {
    final jump = 4 * _open.value * (1 - _open.value);

    Widget eye() => Container(
          width: 10,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF17324D),
            borderRadius: BorderRadius.circular(5),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Transform.translate(
        offset: Offset(0, -24 * jump),
        child: Container(
          width: 80,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD166),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [eye(), const SizedBox(width: 18), eye()],
              ),
              const SizedBox(height: 6),
              const Icon(Icons.keyboard_arrow_down,
                  color: Color(0xFF17324D), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
