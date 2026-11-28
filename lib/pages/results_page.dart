import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import '../models/song.dart';
import '../models/room.dart';

class ResultsPage extends ConsumerStatefulWidget {
  final Room room;
  final Song song;
  final bool isWinner;
  final int myScore;
  final int opponentScore;
  final bool scoreAvailable;

  const ResultsPage({
    required this.room,
    required this.song,
    required this.isWinner,
    required this.myScore,
    required this.opponentScore,
    this.scoreAvailable = true,
    super.key,
  });

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage>
    with TickerProviderStateMixin {
  late AnimationController _celebrationController;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [widget.song.coverColorValue, const Color(0xFF0A0C14)],
              ),
            ),
          ),

          // Confetti/Particles for winner
          if (widget.scoreAvailable && widget.isWinner)
            _buildCelebrationEffect(),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Result Header
                  _buildResultHeader(),

                  const SizedBox(height: 32),

                  // Score Comparison
                  if (widget.scoreAvailable) _buildScoreComparison(),

                  if (widget.scoreAvailable) const SizedBox(height: 24),

                  // Detailed Scores
                  if (widget.scoreAvailable) _buildDetailedScores(),

                  if (widget.scoreAvailable) const SizedBox(height: 24),

                  // MMR Changes (if competitive)
                  if (widget.scoreAvailable &&
                      widget.room.type == RoomType.competitive())
                    _buildMMRChanges(),

                  if (widget.scoreAvailable) const SizedBox(height: 32),

                  // Action Buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultHeader() {
    return Column(
      children: [
        // Trophy/Crown Animation
        AnimatedBuilder(
          animation: _celebrationController,
          builder: (context, child) {
            return Transform.scale(
              scale: 0.8 + _celebrationController.value * 0.2,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: widget.isWinner
                        ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
                        : [const Color(0xFF9B7BFF), const Color(0xFF7A5DD6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (widget.isWinner
                                  ? const Color(0xFFFFD700)
                                  : const Color(0xFF9B7BFF))
                              .withValues(alpha: 0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  !widget.scoreAvailable
                      ? Icons.music_note_rounded
                      : widget.isWinner
                      ? Icons.emoji_events_rounded
                      : Icons.sports_esports_rounded,
                  size: 50,
                  color: Colors.white,
                ),
              ),
            );
          },
        ).animate().scale(
          delay: 200.ms,
          duration: 600.ms,
          curve: Curves.elasticOut,
        ),

        const SizedBox(height: 20),

        // Result Text
        Text(
          !widget.scoreAvailable
              ? 'PRACTICE COMPLETE'
              : widget.isWinner
              ? 'VICTORY!'
              : 'DEFEAT',
          style: TextStyle(
            fontSize: widget.scoreAvailable ? 36 : 26,
            fontWeight: FontWeight.w800,
            color: !widget.scoreAvailable
                ? const Color(0xFF9B7BFF)
                : widget.isWinner
                ? const Color(0xFFFFD700)
                : const Color(0xFFF44336),
            letterSpacing: 2,
            shadows: [
              Shadow(
                blurRadius: 20,
                color:
                    (!widget.scoreAvailable
                            ? const Color(0xFF9B7BFF)
                            : widget.isWinner
                            ? const Color(0xFFFFD700)
                            : const Color(0xFFF44336))
                        .withValues(alpha: 0.5),
                offset: const Offset(0, 0),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),

        const SizedBox(height: 8),

        Text(
          !widget.scoreAvailable
              ? 'No verified MIDI reference is available, so this session was not scored.'
              : widget.isWinner
              ? 'You crushed it!'
              : 'Good effort, keep practicing!',
          style: const TextStyle(fontSize: 16, color: Color(0xFF969BAA)),
        ).animate().fadeIn(delay: 500.ms),

        const SizedBox(height: 16),

        // Song Info
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF141722),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2D3345)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                    widget.song.coverUrl != null &&
                        widget.song.coverUrl!.isNotEmpty
                    ? Image.network(
                        widget.song.coverUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.song.coverColorValue,
                              widget.song.coverColorValue.withValues(
                                alpha: 0.5,
                              ),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.song.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    widget.song.artist,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF969BAA),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildScoreComparison() {
    return Row(
      children: [
        // My Score
        Expanded(
          child: _ScoreCard(
            label: 'YOU',
            score: widget.myScore,
            grade: _calculateGrade(widget.myScore),
            isWinner: widget.isWinner,
            isCurrentUser: true,
          ),
        ),

        const SizedBox(width: 16),

        // VS Divider
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF141722),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2D3345), width: 2),
          ),
          child: const Center(
            child: Text(
              'VS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF969BAA),
                letterSpacing: 1,
              ),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Opponent Score
        Expanded(
          child: _ScoreCard(
            label: 'OPPONENT',
            score: widget.opponentScore,
            grade: _calculateGrade(widget.opponentScore),
            isWinner: !widget.isWinner,
            isCurrentUser: false,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.3);
  }

  Widget _buildDetailedScores() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DETAILED BREAKDOWN',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF969BAA),
            ),
          ),
          const SizedBox(height: 16),

          _ScoreBar(
            label: 'Pitch Accuracy',
            value: 85,
            color: const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Timing Accuracy',
            value: 80,
            color: const Color(0xFF2196F3),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Stability Bonus',
            value: 50,
            color: const Color(0xFFFF9800),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Vibrato Bonus',
            value: 30,
            color: const Color(0xFF9B7BFF),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2);
  }

  Widget _buildMMRChanges() {
    final mmrChange = widget.isWinner ? 25 : -15;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RANK UPDATE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF969BAA),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B8E5C), Color(0xFF4A6B3D)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'CRK',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Croak III',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${mmrChange > 0 ? '+' : ''}$mmrChange MMR',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: mmrChange > 0
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFFF44336),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: mmrChange > 0
                                ? const Color(
                                    0xFF4CAF50,
                                  ).withValues(alpha: 0.15)
                                : const Color(
                                    0xFFF44336,
                                  ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            mmrChange > 0 ? 'Rank Up!' : 'Rank Protected',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: mmrChange > 0
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFFF44336),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.2);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: () {
              // Rematch
              Navigator.pop(context);
            },
            icon: const Icon(Icons.replay_rounded, size: 20),
            label: const Text('REMATCH'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF9B7BFF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () {
              // Back to lobby
              Navigator.pop(context);
            },
            icon: const Icon(Icons.home_rounded, size: 20),
            label: const Text('BACK TO LOBBY'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF2D3345)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1300.ms).slideY(begin: 0.2);
  }

  String _calculateGrade(int score) {
    if (score >= 95) return 'S';
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  Widget _buildCelebrationEffect() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _celebrationController,
        builder: (context, child) {
          return CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _CelebrationPainter(
              progress: _celebrationController.value,
            ),
          );
        },
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final String grade;
  final bool isWinner;
  final bool isCurrentUser;

  const _ScoreCard({
    required this.label,
    required this.score,
    required this.grade,
    required this.isWinner,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    final gradeColor = _getGradeColor(grade);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isWinner
              ? [
                  const Color(0xFFFFD700).withValues(alpha: 0.2),
                  const Color(0xFFFFA500).withValues(alpha: 0.1),
                ]
              : [const Color(0xFF141722), const Color(0xFF0A0C14)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWinner ? const Color(0xFFFFD700) : const Color(0xFF2D3345),
          width: isWinner ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF969BAA),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: isWinner ? const Color(0xFFFFD700) : Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: gradeColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'GRADE $grade',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: gradeColor,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'S':
        return const Color(0xFFFFD700);
      case 'A':
        return const Color(0xFF4CAF50);
      case 'B':
        return const Color(0xFF2196F3);
      case 'C':
        return const Color(0xFFFF9800);
      case 'D':
        return const Color(0xFFFF5722);
      default:
        return const Color(0xFFF44336);
    }
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _ScoreBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF969BAA)),
            ),
            Text(
              '$value%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            backgroundColor: const Color(0xFF2D3345),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  final double progress;

  _CelebrationPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final particleCount = 50;
    for (var i = 0; i < particleCount; i++) {
      final seed = i * 137.5;
      final x = (seed * 100) % size.width;
      final yStart = size.height + 50;
      final yEnd = -50;
      final y = yStart + (yEnd - yStart) * progress;
      final offset = sin(seed * 0.01 + progress * 10) * 100;

      final paint = Paint()
        ..color = [
          const Color(0xFFFFD700),
          const Color(0xFFFFA500),
          const Color(0xFF9B7BFF),
        ][i % 3].withValues(alpha: (1 - progress) * 0.8)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x + offset, y), 4 + (i % 4) * 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
