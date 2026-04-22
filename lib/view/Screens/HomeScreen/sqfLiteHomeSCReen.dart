// import 'package:flutter/material.dart';
// import 'package:widget_practice/SQFlite_local_data_base/database/database.dart';
// import 'package:widget_practice/SQFlite_local_data_base/noteModel/noteModel.dart';
//
// import '../addNotes_Screen/addNotes_Screen.dart';
// import '../editNote/editote.dart';
// import '../viewNote/viewNote.dart';
// class Sqflitehomescreen extends StatefulWidget {
//   const Sqflitehomescreen({super.key});
//
//   @override
//   State<Sqflitehomescreen> createState() => _SqflitehomescreenState();
// }
//
// class _SqflitehomescreenState extends State<Sqflitehomescreen> {
//   MyDb  db=MyDb();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Local DataBase'),
//         centerTitle: true,
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: (){
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                   builder: (context)=>AddnotesScreen()));
//         },
//         child: Icon(
//           Icons.add,color: Colors.blue,
//         ),),
//       body: FutureBuilder(
//         future: db.getNote(),
//         builder: (context,snapshot) {
//           if(snapshot.hasData && snapshot.data!=null)
//             {
//               List<NoteModel>notes=snapshot.data!;
//               return ListView(
//                 children: [
//                   for(var note in notes)
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Card(
//                         child: ListTile(
//                           onTap: () {
//                             // Navigator ke zariye dusri screen par bhejain aur note ka data pass karein
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => ViewNoteScreen(note: note),
//                               ),
//                             );
//                           },
//                           title: Text(note.title),
//                           subtitle: Text(note.body),
//
//                           trailing: Row(
//                             mainAxisSize: MainAxisSize.min, // Yeh lazmi hai
//                             children: [
//                               // Edit Button
//                               IconButton(
//                                 onPressed: () {
//                               Navigator.push(context, MaterialPageRoute(
//                                   builder:(context )=>UpdateNotesScreen(note: note,)
//                               ));
//
//                                 },
//                                 icon: const Icon(Icons.edit, color: Colors.blue),
//                               ),
//                               // Delete Button
//                               IconButton(
//                                 onPressed: () async {
//                                   await db.deleteNote(note);
//                                   setState(() {}); // UI refresh karne ke liye
//                                 },
//                                 icon: const Icon(Icons.delete, color: Colors.red),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     )
//                 ],
//               );
//             }
//          return Center(child: Row(children: [
//            //icon
//            //text
//            Text('no data ')
//          ],),);
//         }
//       )
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:widget_practice/services/database/database.dart';
import 'package:widget_practice/model/noteModel/noteModel.dart';
import '../addNoteScreen/addNotes_Screen.dart';
import '../UpdateNoteScreen/editote.dart';
import '../viewScreen/viewNote.dart';

// ═══════════════════════════════════════════════
//  THEME CONSTANTS
// ═══════════════════════════════════════════════
class _AppTheme {
  static const bg = Color(0xFF0A0015);
  static const surface = Color(0xFF130028);
  static const card = Color(0xFF1A0035);
  static const violet = Color(0xFF7B2FFF);
  static const pink = Color(0xFFFF2D9B);
  static const cyan = Color(0xFF00D4FF);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xAAFFFFFF);
  static const textHint = Color(0x55FFFFFF);

  static const gradient = LinearGradient(
    colors: [violet, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientFull = LinearGradient(
    colors: [violet, pink, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ═══════════════════════════════════════════════
//  MAIN HOME SCREEN
// ═══════════════════════════════════════════════
class Sqflitehomescreen extends StatefulWidget {
  const Sqflitehomescreen({super.key});

  @override
  State<Sqflitehomescreen> createState() => _SqflitehomescreenState();
}

class _SqflitehomescreenState extends State<Sqflitehomescreen>
    with TickerProviderStateMixin {
  // ── DB
  final MyDb _db = MyDb();
  List<NoteModel> _notes = [];
  bool _isLoading = true;

  // ── Animation Controllers
  late AnimationController _bgController;     // Rotating orbs
  late AnimationController _fabController;    // FAB pulse
  late AnimationController _headerController; // Header entrance
  late AnimationController _deleteController; // Delete shake

  late Animation<double> _orb1Angle;
  late Animation<double> _orb2Angle;
  late Animation<double> _fabPulse;
  late Animation<Offset> _headerSlide;
  late Animation<double> _headerFade;

  // Track which note is being deleted for animation
  int? _deletingNoteId;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadNotes();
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

    // FAB pulse
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _fabPulse = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );

    // Header entrance
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic));

    _headerFade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _headerController, curve: Curves.easeIn));

    // Delete controller (for shake effect)
    _deleteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _headerController.forward();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    final notes = await _db.getNote();
    if (mounted) {
      setState(() {
        _notes = notes ?? [];
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteNote(NoteModel note) async {
    setState(() => _deletingNoteId = note.id);
    await Future.delayed(const Duration(milliseconds: 350)); // Wait for exit anim
    await _db.deleteNote(note);
    await _loadNotes();
    setState(() => _deletingNoteId = null);
  }

  Future<void> _navigateAndRefresh(Widget screen) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => screen,
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: FadeTransition(opacity: anim, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
    _loadNotes(); // Refresh on return
  }

  @override
  void dispose() {
    _bgController.dispose();
    _fabController.dispose();
    _headerController.dispose();
    _deleteController.dispose();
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
        animation: Listenable.merge([_bgController, _fabController]),
        builder: (context, _) {
          return Stack(
            children: [
              // ── Animated Background
              _buildBackground(size),

              // ── Content
              SafeArea(
                child: Column(
                  children: [
                    // Header
                    SlideTransition(
                      position: _headerSlide,
                      child: FadeTransition(
                        opacity: _headerFade,
                        child: _buildHeader(),
                      ),
                    ),

                    // Note count chip
                    if (!_isLoading)
                      FadeTransition(
                        opacity: _headerFade,
                        child: _buildCountChip(),
                      ),

                    const SizedBox(height: 8),

                    // Notes list
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),

              // ── FAB
              Positioned(
                bottom: 28,
                right: 24,
                child: Transform.scale(
                  scale: _fabPulse.value,
                  child: _buildFAB(),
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
        // Base gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A0015), Color(0xFF0D0028), Color(0xFF080020)],
            ),
          ),
        ),
        // Orb 1 — Violet
        _buildOrb(
          size: size,
          angle: _orb1Angle.value,
          radius: size.width * 0.5,
          color: _AppTheme.violet,
          blur: 130,
          opacity: 0.35,
        ),
        // Orb 2 — Pink
        _buildOrb(
          size: size,
          angle: _orb2Angle.value,
          radius: size.width * 0.45,
          color: _AppTheme.pink,
          blur: 110,
          opacity: 0.28,
        ),
        // Orb 3 — Cyan
        _buildOrb(
          size: size,
          angle: _orb1Angle.value + math.pi * 0.6,
          radius: size.width * 0.3,
          color: _AppTheme.cyan,
          blur: 90,
          opacity: 0.18,
        ),
        // Grid mesh
        CustomPaint(size: size, painter: _GridPainter()),
      ],
    );
  }

  Widget _buildOrb({
    required Size size,
    required double angle,
    required double radius,
    required Color color,
    required double blur,
    required double opacity,
  }) {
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
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          // Logo icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [_AppTheme.violet, _AppTheme.pink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: _AppTheme.violet.withOpacity(0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text('📝', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          // Title
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.white, _AppTheme.violet, _AppTheme.pink],
            ).createShader(bounds),
            child: const Text(
              'NoteFlow',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Spacer(),
          // Refresh button
          GestureDetector(
            onTap: _loadNotes,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: _AppTheme.textSecondary, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  COUNT CHIP
  // ─────────────────────────────────────────────
  Widget _buildCountChip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  _AppTheme.violet.withOpacity(0.3),
                  _AppTheme.pink.withOpacity(0.3),
                ],
              ),
              border: Border.all(
                color: _AppTheme.violet.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.notes_rounded,
                    color: _AppTheme.violet, size: 14),
                const SizedBox(width: 6),
                Text(
                  '${_notes.length} Notes',
                  style: const TextStyle(
                    color: _AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BODY
  // ─────────────────────────────────────────────
  Widget _buildBody() {
    if (_isLoading) return _buildLoading();
    if (_notes.isEmpty) return _buildEmptyState();
    return _buildNotesList();
  }

  // Loading shimmer
  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (_, i) => _ShimmerCard(delay: i * 100),
    );
  }

  // Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated empty icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.1),
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    _AppTheme.violet.withOpacity(0.2),
                    _AppTheme.pink.withOpacity(0.2),
                  ],
                ),
                border: Border.all(
                  color: _AppTheme.violet.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: const Center(
                child: Text('📭', style: TextStyle(fontSize: 42)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [_AppTheme.violet, _AppTheme.pink],
            ).createShader(b),
            child: const Text(
              'Empty !',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Click on bottom add(+) button and Add Notes ✨',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _AppTheme.textHint,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // Notes list
  Widget _buildNotesList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: _notes.length,
      itemBuilder: (context, index) {
        final note = _notes[index];
        final isDeleting = _deletingNoteId == note.id;

        return _AnimatedNoteCard(
          key: ValueKey(note.id),
          note: note,
          index: index,
          isDeleting: isDeleting,
          onTap: () => _navigateAndRefresh(ViewNoteScreen(note: note)),
          onEdit: () => _navigateAndRefresh(UpdateNotesScreen(note: note)),
          onDelete: () => _deleteNote(note),
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  //  FAB
  // ─────────────────────────────────────────────
  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _navigateAndRefresh(AddnotesScreen()),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [_AppTheme.violet, _AppTheme.pink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: _AppTheme.violet.withOpacity(0.6),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: _AppTheme.pink.withOpacity(0.4),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  ANIMATED NOTE CARD
// ═══════════════════════════════════════════════
class _AnimatedNoteCard extends StatefulWidget {
  final NoteModel note;
  final int index;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimatedNoteCard({
    super.key,
    required this.note,
    required this.index,
    required this.isDeleting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_AnimatedNoteCard> createState() => _AnimatedNoteCardState();
}

class _AnimatedNoteCardState extends State<_AnimatedNoteCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _scale;
  bool _isPressed = false;

  // Gradient colors per card (cycles through)
  static const _cardAccents = [
    [Color(0xFF7B2FFF), Color(0xFFFF2D9B)],
    [Color(0xFFFF2D9B), Color(0xFF00D4FF)],
    [Color(0xFF00D4FF), Color(0xFF7B2FFF)],
    [Color(0xFF7B2FFF), Color(0xFF00D4FF)],
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Stagger based on index
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> get _accentColors =>
      _cardAccents[widget.index % _cardAccents.length];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: ScaleTransition(
              scale: _scale,
              child: AnimatedOpacity(
                opacity: widget.isDeleting ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: AnimatedScale(
                  scale: widget.isDeleting ? 0.85 : (_isPressed ? 0.97 : 1.0),
                  duration: const Duration(milliseconds: 200),
                  child: _buildCard(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF1A0035),
          border: Border.all(
            color: _accentColors[0].withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _accentColors[0].withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Left accent bar
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _accentColors,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // Card content
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                child: Row(
                  children: [
                    // Text content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            widget.note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _AppTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Body preview
                          Text(
                            widget.note.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _AppTheme.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action buttons
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ActionBtn(
                          icon: Icons.edit_rounded,
                          color: _AppTheme.cyan,
                          onTap: widget.onEdit,
                        ),
                        const SizedBox(height: 4),
                        _ActionBtn(
                          icon: Icons.delete_rounded,
                          color: _AppTheme.pink,
                          onTap: widget.onDelete,
                        ),
                      ],
                    ),
                  ],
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
//  ACTION BUTTON
// ═══════════════════════════════════════════════
class _ActionBtn extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 0.8).animate(
        CurvedAnimation(parent: _c, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _c.forward(),
        onTapUp: (_) {
          _c.reverse();
          widget.onTap();
        },
        onTapCancel: () => _c.reverse(),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: widget.color.withOpacity(0.12),
          ),
          child: Icon(widget.icon, color: widget.color, size: 17),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
//  SHIMMER LOADING CARD
// ═══════════════════════════════════════════════
class _ShimmerCard extends StatefulWidget {
  final int delay;
  const _ShimmerCard({required this.delay});

  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _shimmer = Tween<double>(begin: -1.5, end: 1.5)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment(_shimmer.value - 1, 0),
            end: Alignment(_shimmer.value + 1, 0),
            colors: [
              const Color(0xFF1A0035),
              const Color(0xFF2A1050),
              const Color(0xFF1A0035),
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