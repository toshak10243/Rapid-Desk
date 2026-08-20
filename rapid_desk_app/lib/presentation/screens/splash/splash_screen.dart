import 'dart:math';
import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../main/main_screen.dart';
import '../hod/hod_main_screen.dart';
import '../admin/admin_main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/api_service.dart';

class SplashScreen extends StatefulWidget {
  final bool isLoggedIn;

  const SplashScreen({super.key, required this.isLoggedIn});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Controllers ──
  late AnimationController _logoController;
  late AnimationController _brandController;
  late AnimationController _taglineController;
  late AnimationController _particleController;

  // ── Animations ──
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _logoSlideUp;
  late Animation<double> _brandFade;
  late Animation<double> _taglineFade;

  // ── Particles ──
  final List<_SubtleParticle> _particles = [];

  @override
  void initState() {
    super.initState();
    _generateParticles();
    _setupAnimations();
    _navigateToNextScreen();
  }

  void _generateParticles() {
    final rng = Random();
    for (int i = 0; i < 12; i++) {
      _particles.add(_SubtleParticle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: rng.nextDouble() * 1.5 + 0.5,
        speed: rng.nextDouble() * 0.05 + 0.02,
        opacity: rng.nextDouble() * 0.08 + 0.03,
        delay: rng.nextDouble(),
      ));
    }
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _logoSlideUp = Tween<double>(begin: 12, end: 0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );

    _brandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _brandFade = CurvedAnimation(
      parent: _brandController,
      curve: Curves.easeOut,
    );

    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _taglineFade = CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeIn,
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _logoController.forward().then((_) {
      if (mounted) _brandController.forward();
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _taglineController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _brandController.dispose();
    _taglineController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;

    if (ApiService.scannedLocationName != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  color: Color(0xFF2563EB), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Verified Area: ${ApiService.scannedLocationName}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          duration: const Duration(seconds: 4),
        ),
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final role = prefs.getString('role');

    Widget nextScreen;

    if (!isLoggedIn) {
      nextScreen = const LoginScreen();
    } else {
      if (role == "ADMIN") {
        nextScreen = const AdminTicketSearchScreen();
      } else if (role == "HOD") {
        nextScreen = const HODMainScreen();
      } else {
        nextScreen = const MainScreen();
      }
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              height: 350,
              width: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEFF6FF).withOpacity(0.8),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              height: 250,
              width: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEFF6FF).withOpacity(0.6),
              ),
            ),
          ),
          CustomPaint(
            size: size,
            painter: _DottedPatternPainter(),
          ),
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) {
              return CustomPaint(
                size: size,
                painter: _SubtleParticlePainter(
                  particles: _particles,
                  progress: _particleController.value,
                ),
              );
            },
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _logoController,
                    builder: (_, child) {
                      return FadeTransition(
                        opacity: _logoFade,
                        child: Transform.translate(
                          offset: Offset(0, _logoSlideUp.value),
                          child: ScaleTransition(
                            scale: _logoScale,
                            alignment: Alignment.center,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFF38BDF8).withOpacity(0.12),
                                const Color(0xFF38BDF8).withOpacity(0.03),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                        Image.asset(
                          'assets/images/rapid_logo.png',
                          width: 140,
                          height: 140,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: _brandFade,
                    child: const Text(
                      'Rapid Desk',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        letterSpacing: 1.2,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: _taglineFade,
                    child: const Text(
                      'Support  •  Track  •  Resolve',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w400,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1).withOpacity(0.4)
      ..style = PaintingStyle.fill;

    const dotSize = 2.0;
    const spacing = 24.0;

    for (double x = 40; x < 160; x += spacing) {
      for (double y = 60; y < 140; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize / 2, paint);
      }
    }

    for (double x = size.width - 160; x < size.width - 40; x += spacing) {
      for (double y = size.height - 140; y < size.height - 60; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _SubtleParticle {
  final double x, y, size, speed, opacity, delay;
  const _SubtleParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.delay,
  });
}

class _SubtleParticlePainter extends CustomPainter {
  final List<_SubtleParticle> particles;
  final double progress;

  const _SubtleParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress * p.speed + p.delay) % 1.0);
      final dy = p.y - t * 0.08;

      final currentY = ((dy % 1.0) + 1.0) % 1.0 * size.height;
      final currentX = p.x * size.width;

      final paint = Paint()
        ..color = const Color(0xFF2563EB).withOpacity(p.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(currentX, currentY), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_SubtleParticlePainter old) => true;
}
