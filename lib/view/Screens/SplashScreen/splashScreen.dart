import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../HomeScreen/sqfLiteHomeSCReen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // --- Controllers ---
  late AnimationController _bgController;      // rotating gradient orbs
  late AnimationController _logoController;    // logo bounce + fade
  late AnimationController _particleController; // floating particles
  late AnimationController _textController;    // tagline slide-in
  late AnimationController _progressController; // bottom progress bar

  // --- Animations ---
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoRotate;
  late Animation<Offset> _taglineSlide;
  late Animation<double> _taglineOpacity;
  late Animation<double> _progress;
  late Animation<double> _orb1Rotate;
  late Animation<double> _orb2Rotate;

  @override
  void initState() {
    super.initState();

    // Background orbs — continuous rotation
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _orb1Rotate = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.linear),
    );
    _orb2Rotate = Tween<double>(begin: 2 * math.pi, end: 0).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.linear),
    );

    // Particles — continuous float
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Logo animation
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.95), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _logoRotate = Tween<double>(begin: -0.3, end: 0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    // Text animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.8),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic));

    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    // Progress bar
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Sequence the entrance animations
    _startAnimations();
  }

  Future<void> _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 700));
    _textController.forward();
    _progressController.forward();
    // Navigate after loading
    await Future.delayed(const Duration(milliseconds: 2800));
    Navigator.push(context, MaterialPageRoute(builder: (context)=>Sqflitehomescreen()));
  }

  @override
  void dispose() {
    _bgController.dispose();
    _logoController.dispose();
    _particleController.dispose();
    _textController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _bgController,
          _logoController,
          _textController,
          _progressController,
          _particleController,
        ]),
        builder: (context, _) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            // Deep midnight base
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A0015),
                  Color(0xFF0D0028),
                  Color(0xFF080020),
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ── Orb 1 — Electric Violet
                _buildOrb(
                  size: size,
                  angle: _orb1Rotate.value,
                  radius: size.width * 0.38,
                  offsetAngle: 0,
                  color: const Color(0xFF7B2FFF),
                  blur: 120,
                  opacity: 0.55,
                ),

                // ── Orb 2 — Hot Pink
                _buildOrb(
                  size: size,
                  angle: _orb2Rotate.value,
                  radius: size.width * 0.35,
                  offsetAngle: math.pi,
                  color: const Color(0xFFFF2D9B),
                  blur: 100,
                  opacity: 0.45,
                ),

                // ── Orb 3 — Cyan Teal (subtle)
                _buildOrb(
                  size: size,
                  angle: _orb1Rotate.value + math.pi / 2,
                  radius: size.width * 0.28,
                  offsetAngle: math.pi * 0.7,
                  color: const Color(0xFF00D4FF),
                  blur: 90,
                  opacity: 0.30,
                ),

                // ── Floating Particles
                ..._buildParticles(size),

                // ── Mesh grid overlay
                CustomPaint(
                  size: size,
                  painter: _GridPainter(),
                ),

                // ── Main Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // Logo card with glow
                    Transform.rotate(
                      angle: _logoRotate.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Opacity(
                          opacity: _logoOpacity.value.clamp(0.0, 1.0),
                          child: _buildLogoCard(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // App name
                    Opacity(
                      opacity: _logoOpacity.value.clamp(0.0, 1.0),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFB87FFF),
                            Color(0xFFFF6EC7),
                          ],
                        ).createShader(bounds),
                        child: const Text(
                          'NoteFlow',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.5,
                            height: 1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Tagline
                    SlideTransition(
                      position: _taglineSlide,
                      child: FadeTransition(
                        opacity: _taglineOpacity,
                        child: const Text(
                          'Apke khayal, hamesha mehfooz ✨',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xAAFFFFFF),
                            letterSpacing: 0.8,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Loading section
                    FadeTransition(
                      opacity: _taglineOpacity,
                      child: Column(
                        children: [
                          const Text(
                            'Loading your notes...',
                            style: TextStyle(
                              color: Color(0x88FFFFFF),
                              fontSize: 12,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Gradient progress bar
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: Stack(
                              children: [
                                // Track
                                Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                // Fill
                                FractionallySizedBox(
                                  widthFactor: _progress.value,
                                  child: Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF7B2FFF),
                                          Color(0xFFFF2D9B),
                                          Color(0xFF00D4FF),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF7B2FFF)
                                              .withOpacity(0.6),
                                          blurRadius: 8,
                                          offset: const Offset(0, 0),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Glowing orb
  Widget _buildOrb({
    required Size size,
    required double angle,
    required double radius,
    required double offsetAngle,
    required Color color,
    required double blur,
    required double opacity,
  }) {
    final x = size.width / 2 + radius * math.cos(angle + offsetAngle);
    final y = size.height / 2 + radius * math.sin(angle + offsetAngle);

    return Positioned(
      left: x - blur,
      top: y - blur,
      child: Container(
        width: blur * 2,
        height: blur * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(opacity),
              color.withOpacity(0.0),
            ],
          ),
        ),
      ),
    );
  }

  // ── Floating particles
  List<Widget> _buildParticles(Size size) {
    final particles = <Widget>[];
    final rand = math.Random(42);

    for (int i = 0; i < 20; i++) {
      final baseX = rand.nextDouble() * size.width;
      final baseY = rand.nextDouble() * size.height;
      final t = (_particleController.value + i * 0.05) % 1.0;
      final floatY = baseY - (t * 60);
      final fadeOpacity = math.sin(t * math.pi) * 0.6;
      final particleSize = rand.nextDouble() * 3 + 1;

      final colors = [
        const Color(0xFF7B2FFF),
        const Color(0xFFFF2D9B),
        const Color(0xFF00D4FF),
        Colors.white,
      ];

      particles.add(Positioned(
        left: baseX,
        top: floatY,
        child: Opacity(
          opacity: fadeOpacity.clamp(0.0, 1.0),
          child: Container(
            width: particleSize,
            height: particleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors[i % colors.length],
              boxShadow: [
                BoxShadow(
                  color: colors[i % colors.length].withOpacity(0.8),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ));
    }
    return particles;
  }

  // ── Logo card
  Widget _buildLogoCard() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7B2FFF),
            Color(0xFFFF2D9B),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B2FFF).withOpacity(0.6),
            blurRadius: 40,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: const Color(0xFFFF2D9B).withOpacity(0.4),
            blurRadius: 60,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '📝',
          style: TextStyle(fontSize: 48),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  GRID OVERLAY PAINTER
// ─────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 0.5;

    const spacing = 40.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}