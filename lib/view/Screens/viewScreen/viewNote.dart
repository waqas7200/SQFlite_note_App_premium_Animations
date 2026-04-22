// import 'package:flutter/material.dart';
//
// import '../noteModel/noteModel.dart';
//
// class ViewNoteScreen extends StatelessWidget {
//   final NoteModel note;
//
//   // Constructor mein note pass karna lazmi hai
//   const ViewNoteScreen({super.key, required this.note});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(note.title),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               note.title,
//               style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//             ),
//             const Divider(height: 30),
//             Card(
//               child: Text(
//                 note.body,
//                 style: const TextStyle(fontSize: 18),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../model/noteModel/noteModel.dart';

// ═══════════════════════════════════════════════
//  THEME CONSTANTS (same as all screens)
// ═══════════════════════════════════════════════
class _AppTheme {
  static const bg = Color(0xFF0A0015);
  static const violet = Color(0xFF7B2FFF);
  static const pink = Color(0xFFFF2D9B);
  static const cyan = Color(0xFF00D4FF);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xAAFFFFFF);
}

class ViewNoteScreen extends StatefulWidget {
  final NoteModel note;
  const ViewNoteScreen({super.key, required this.note});

  @override
  State<ViewNoteScreen> createState() => _ViewNoteScreenState();
}

class _ViewNoteScreenState extends State<ViewNoteScreen>
    with TickerProviderStateMixin {
  // ── Animation Controllers
  late AnimationController _bgController;
  late AnimationController _entranceController;

  late Animation<double> _orb1Angle;
  late Animation<double> _orb2Angle;

  late Animation<Offset> _headerSlide;
  late Animation<double> _headerFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _titleFade;
  late Animation<Offset> _dividerSlide;
  late Animation<double> _dividerFade;
  late Animation<Offset> _bodySlide;
  late Animation<double> _bodyFade;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    // Background orbs — continuous
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _orb1Angle = Tween<double>(begin: 0, end: 2 * math.pi)
        .animate(CurvedAnimation(parent: _bgController, curve: Curves.linear));
    _orb2Angle = Tween<double>(begin: 2 * math.pi, end: 0)
        .animate(CurvedAnimation(parent: _bgController, curve: Curves.linear));

    // Entrance — staggered
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic)));
    _headerFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn)));

    _titleSlide = Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.55, curve: Curves.easeOutCubic)));
    _titleFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeIn)));

    _dividerSlide = Tween<Offset>(begin: const Offset(-0.3, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.65, curve: Curves.easeOutCubic)));
    _dividerFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.6, curve: Curves.easeIn)));

    _bodySlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic)));
    _bodyFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.5, 0.85, curve: Curves.easeIn)));

    _entranceController.forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _AppTheme.bg,
      body: AnimatedBuilder(
        animation: Listenable.merge([_bgController, _entranceController]),
        builder: (context, _) {
          return Stack(
            children: [
              // ── Animated Background
              _buildBackground(size),

              // ── Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Header
                      SlideTransition(
                        position: _headerSlide,
                        child: FadeTransition(
                          opacity: _headerFade,
                          child: _buildHeader(context),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Title
                      SlideTransition(
                        position: _titleSlide,
                        child: FadeTransition(
                          opacity: _titleFade,
                          child: _buildTitle(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Divider
                      SlideTransition(
                        position: _dividerSlide,
                        child: FadeTransition(
                          opacity: _dividerFade,
                          child: _buildGradientDivider(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Body
                      Expanded(
                        child: SlideTransition(
                          position: _bodySlide,
                          child: FadeTransition(
                            opacity: _bodyFade,
                            child: _buildBodyCard(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BACKGROUND
  // ─────────────────────────────────────────────
  Widget _buildBackground(Size size) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A0015), Color(0xFF0D0028), Color(0xFF080020)],
            ),
          ),
        ),
        _buildOrb(size, _orb1Angle.value, size.width * 0.5, _AppTheme.violet, 130, 0.35),
        _buildOrb(size, _orb2Angle.value, size.width * 0.45, _AppTheme.pink, 110, 0.28),
        _buildOrb(size, _orb1Angle.value + math.pi * 0.6, size.width * 0.3, _AppTheme.cyan, 90, 0.18),
        CustomPaint(size: size, painter: _GridPainter()),
      ],
    );
  }

  Widget _buildOrb(Size size, double angle, double radius, Color color, double blur, double opacity) {
    final x = size.width / 2 + radius * math.cos(angle);
    final y = size.height / 2 + radius * math.sin(angle);
    return Positioned(
      left: x - blur,
      top: y - blur,
      child: Container(
        width: blur * 2,
        height: blur * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(opacity), color.withOpacity(0)],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  HEADER
  // ─────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: Colors.white.withOpacity(0.08),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: _AppTheme.textSecondary, size: 18),
          ),
        ),
        const SizedBox(width: 14),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.white, _AppTheme.pink, _AppTheme.cyan],
          ).createShader(bounds),
          child: const Text(
            'Note Dekho',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const Spacer(),
        const Text('👁️', style: TextStyle(fontSize: 24)),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  TITLE
  // ─────────────────────────────────────────────
  Widget _buildTitle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF1A0035),
        border: Border.all(color: _AppTheme.violet.withOpacity(0.3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _AppTheme.violet.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.title_rounded, color: _AppTheme.violet.withOpacity(0.8), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.note.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _AppTheme.textPrimary,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  GRADIENT DIVIDER
  // ─────────────────────────────────────────────
  Widget _buildGradientDivider() {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(1),
        gradient: const LinearGradient(
          colors: [
            _AppTheme.violet,
            _AppTheme.pink,
            _AppTheme.cyan,
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BODY CARD
  // ─────────────────────────────────────────────
  Widget _buildBodyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF1A0035),
        border: Border.all(color: _AppTheme.pink.withOpacity(0.2), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _AppTheme.pink.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Row(
            children: [
              Icon(Icons.notes_rounded, color: _AppTheme.pink.withOpacity(0.8), size: 16),
              const SizedBox(width: 6),
              Text(
                'Note',
                style: TextStyle(
                  color: _AppTheme.pink.withOpacity(0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Body text
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                widget.note.body.isEmpty ? 'Koi body nahi likhi...' : widget.note.body,
                style: TextStyle(
                  fontSize: 16,
                  color: widget.note.body.isEmpty
                      ? _AppTheme.textSecondary.withOpacity(0.4)
                      : _AppTheme.textSecondary,
                  height: 1.7,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  GRID PAINTER
// ═══════════════════════════════════════════════
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 0.5;
    const spacing = 45.0;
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