// import 'package:flutter/material.dart';
// import 'package:widget_practice/SQFlite_local_data_base/noteModel/noteModel.dart';
//
// import '../database/database.dart';
//
// class UpdateNotesScreen extends StatefulWidget {
//   final NoteModel note;
//   const UpdateNotesScreen({super.key, required this.note});
//
//   @override
//   State<UpdateNotesScreen> createState() => _UpdateNotesScreenState();
// }
//
// class _UpdateNotesScreenState extends State<UpdateNotesScreen> {
//   final titleController=TextEditingController();
//   final bodyController=TextEditingController();
//   MyDb db=MyDb();
//   bool loading=false;
//
//   @override
//   void initState() {
//    titleController.text=widget.note.title;
//    bodyController.text=widget.note.body;
//     super.initState();
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Update Notes'),
//         centerTitle: true,
//       ),
//
//       body: ListView(
//         children: [
//           SizedBox(height: 20,),
//
//           Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 30,vertical: 15),
//             child: TextFormField(
//               controller: titleController,
//               decoration: InputDecoration(
//                 labelText: "Title",
//                 hintText: 'Title......',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//
//               ),
//             ),
//           ),
//           Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 30,vertical: 15),
//             child: TextFormField(
//               controller: bodyController,
//               maxLines: null,
//               keyboardType: TextInputType.multiline,
//               decoration: InputDecoration(
//                 labelText: "body",
//                 hintText: 'body.....',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//
//               ),
//             ),
//           ),
//           Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 30,vertical: 40),
//               child: ElevatedButton(
//
//                   onPressed: () async {
//                     if (titleController.text.isEmpty) return; // Basic check
//
//                     setState(() {
//                       loading = true; // Loading start
//                     });
//
//                     try {
//                       NoteModel note = NoteModel(
//                         id: widget.note.id,
//                         title: titleController.text,
//                         body: bodyController.text,
//                       );
//
//                       await db.updateNote(note);
//
//                       // Context check lazmi hai async gap ke baad
//                       if (mounted) {
//                         Navigator.pop(context);
//                       }
//                     } catch (e) {
//                       print("Error saving note: $e");
//                     } finally {
//                       if (mounted) {
//                         setState(() {
//                           loading = false; // Loading stop
//                         });
//                       }
//                     }
//                   },
//                   child:loading?Center(child: CircularProgressIndicator(),)
//                       : Text('Update Note')
//               )
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:widget_practice/model/noteModel/noteModel.dart';
import '../../../services/database/database.dart';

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
  static const textHint = Color(0x55FFFFFF);
}

class UpdateNotesScreen extends StatefulWidget {
  final NoteModel note;
  const UpdateNotesScreen({super.key, required this.note});

  @override
  State<UpdateNotesScreen> createState() => _UpdateNotesScreenState();
}

class _UpdateNotesScreenState extends State<UpdateNotesScreen>
    with TickerProviderStateMixin {
  // ── Controllers (original — untouched)
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  MyDb db = MyDb();
  bool loading = false;

  // ── Animation Controllers
  late AnimationController _bgController;
  late AnimationController _entranceController;
  late AnimationController _saveController;

  late Animation<double> _orb1Angle;
  late Animation<double> _orb2Angle;

  late Animation<Offset> _headerSlide;
  late Animation<double> _headerFade;
  late Animation<Offset> _titleFieldSlide;
  late Animation<double> _titleFieldFade;
  late Animation<Offset> _bodyFieldSlide;
  late Animation<double> _bodyFieldFade;
  late Animation<Offset> _btnSlide;
  late Animation<double> _btnFade;

  late Animation<double> _saveScale;

  // ─────────────────────────────────────────────
  //  initState (original logic + animations)
  // ─────────────────────────────────────────────
  @override
  void initState() {
    // original
    titleController.text = widget.note.title;
    bodyController.text = widget.note.body;
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    // Background orbs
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
      duration: const Duration(milliseconds: 900),
    );

    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic)));
    _headerFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn)));

    _titleFieldSlide = Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic)));
    _titleFieldFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.55, curve: Curves.easeIn)));

    _bodyFieldSlide = Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic)));
    _bodyFieldFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.7, curve: Curves.easeIn)));

    _btnSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic)));
    _btnFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 0.9, curve: Curves.easeIn)));

    // Save button press scale
    _saveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _saveScale = Tween<double>(begin: 1.0, end: 0.94)
        .animate(CurvedAnimation(parent: _saveController, curve: Curves.easeIn));

    _entranceController.forward();
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    _bgController.dispose();
    _entranceController.dispose();
    _saveController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  //  UPDATE LOGIC (original — untouched)
  // ─────────────────────────────────────────────
  Future<void> _updateNote() async {
    if (titleController.text.isEmpty) return;

    setState(() {
      loading = true;
    });

    try {
      NoteModel note = NoteModel(
        id: widget.note.id,
        title: titleController.text,
        body: bodyController.text,
      );

      await db.updateNote(note);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      print("Error saving note: $e");
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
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
        animation: Listenable.merge([_bgController, _entranceController, _saveController]),
        builder: (context, _) {
          return Stack(
            children: [
              // ── Animated Background
              _buildBackground(size),

              // ── Content
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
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

                    // Title Field
                    SlideTransition(
                      position: _titleFieldSlide,
                      child: FadeTransition(
                        opacity: _titleFieldFade,
                        child: _buildGlowField(
                          controller: titleController,
                          label: 'Title',
                          hint: 'Note ka title likho...',
                          icon: Icons.title_rounded,
                          accentColor: _AppTheme.violet,
                          maxLines: 1,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Body Field
                    SlideTransition(
                      position: _bodyFieldSlide,
                      child: FadeTransition(
                        opacity: _bodyFieldFade,
                        child: _buildGlowField(
                          controller: bodyController,
                          label: 'Body',
                          hint: 'Apni baat likho...',
                          icon: Icons.notes_rounded,
                          accentColor: _AppTheme.pink,
                          maxLines: null,
                          minLines: 8,
                          keyboardType: TextInputType.multiline,
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Update Button
                    SlideTransition(
                      position: _btnSlide,
                      child: FadeTransition(
                        opacity: _btnFade,
                        child: ScaleTransition(
                          scale: _saveScale,
                          child: _buildUpdateButton(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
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
            colors: [Colors.white, _AppTheme.cyan, _AppTheme.violet],
          ).createShader(bounds),
          child: const Text(
            'Note Update Karo',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const Spacer(),
        const Text('✏️', style: TextStyle(fontSize: 26)),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  GLOW TEXT FIELD
  // ─────────────────────────────────────────────
  Widget _buildGlowField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color accentColor,
    int? maxLines = 1,
    int? minLines,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        minLines: minLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: _AppTheme.textPrimary, fontSize: 15),
        cursorColor: accentColor,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(color: accentColor.withOpacity(0.8), fontSize: 13),
          hintStyle: const TextStyle(color: _AppTheme.textHint, fontSize: 13),
          prefixIcon: Icon(icon, color: accentColor.withOpacity(0.7), size: 20),
          filled: true,
          fillColor: const Color(0xFF1A0035),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: accentColor.withOpacity(0.25), width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: accentColor, width: 1.8),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  UPDATE BUTTON
  // ─────────────────────────────────────────────
  Widget _buildUpdateButton() {
    return GestureDetector(
      onTapDown: (_) => _saveController.forward(),
      onTapUp: (_) {
        _saveController.reverse();
        _updateNote();
      },
      onTapCancel: () => _saveController.reverse(),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [_AppTheme.cyan, _AppTheme.violet],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: _AppTheme.cyan.withOpacity(0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: _AppTheme.violet.withOpacity(0.3),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          )
              : const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.update_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                'Update Note',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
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