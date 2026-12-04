import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match.dart';
import '../models/rank.dart';
import '../models/room.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../providers/user_provider.dart';
import '../services/supabase_service.dart';
import '../widgets/common/rank_badge.dart';
import 'singing_page.dart';

class ResultsPage extends ConsumerStatefulWidget {
  final Room? room;
  final Song song;
  final String? matchId;
  final bool isWinner;
  final int myScore;
  final int opponentScore;
  final ScoreBreakdown? breakdown;
  final bool scoreAvailable;

  const ResultsPage({
    this.room,
    required this.song,
    this.matchId,
    required this.isWinner,
    required this.myScore,
    required this.opponentScore,
    this.breakdown,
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
    final currentUser = ref.watch(currentUserProvider);
    final matchAsync = widget.matchId != null
        ? ref.watch(matchStreamProvider(widget.matchId!))
        : null;
    final match = matchAsync?.asData?.value;
    final matchScoresAsync = widget.matchId != null
        ? ref.watch(matchScoresProvider(widget.matchId!))
        : null;
    final matchScores = matchScoresAsync?.asData?.value ?? const <Score>[];

    final isCompetitive = widget.room?.isCompetitive ?? false;
    final isSolo = widget.room == null || !isCompetitive;

    var resolvedOpponentScore = widget.opponentScore;
    if (match != null && currentUser != null && matchScores.isNotEmpty) {
      final opponentId =
          match.playerA == currentUser.id ? match.playerB : match.playerA;
      final opponentMatches =
          matchScores.where((s) => s.userId == opponentId).toList();
      if (opponentMatches.isNotEmpty) {
        resolvedOpponentScore = opponentMatches.last.totalScore;
      }
    }

    final resolvedIsWinner = isSolo
        ? widget.myScore >= 60
        : (match != null && match.isFinished && currentUser != null)
            ? match.winnerId == currentUser.id
            : widget.isWinner;

    final int? resolvedMmrDelta =
        (match != null && currentUser != null)
            ? (match.playerA == currentUser.id
                ? match.mmrDeltaA
                : match.mmrDeltaB)
            : null;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [widget.song.coverColorValue, const Color(0xFF0A0C14)],
              ),
            ),
          ),

          if (widget.scoreAvailable && resolvedIsWinner)
            _buildCelebrationEffect(),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildResultHeader(
                    isSolo: isSolo,
                    isWinner: resolvedIsWinner,
                    isWaitingOpponent:
                        isCompetitive && match != null && !match.isFinished,
                  ),
                  const SizedBox(height: 32),

                  if (widget.scoreAvailable)
                    isSolo
                        ? _ScoreCard(
                            label: 'YOUR SCORE',
                            score: widget.myScore,
                            grade: _calculateGrade(widget.myScore),
                            isWinner: resolvedIsWinner,
                            isCurrentUser: true,
                          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2)
                        : _buildScoreComparison(
                            isWinner: resolvedIsWinner,
                            opponentScore: resolvedOpponentScore,
                          ),

                  if (widget.scoreAvailable) const SizedBox(height: 24),

                  if (widget.scoreAvailable) _buildDetailedScores(),

                  if (widget.scoreAvailable) const SizedBox(height: 24),

                  if (widget.scoreAvailable && isCompetitive)
                    _buildMMRChanges(
                      mmrDelta: resolvedMmrDelta,
                      isWinner: resolvedIsWinner,
                    ),

                  if (widget.scoreAvailable) const SizedBox(height: 32),

                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultHeader({
    required bool isSolo,
    required bool isWinner,
    required bool isWaitingOpponent,
  }) {
    final title = !widget.scoreAvailable
        ? 'PRACTICE COMPLETE'
        : isSolo
            ? 'PERFORMANCE COMPLETE'
            : isWaitingOpponent
                ? 'SCORE SUBMITTED'
                : isWinner
                    ? 'VICTORY!'
                    : 'DEFEAT';

    final subtitle = !widget.scoreAvailable
        ? 'Session completed without scoring.'
        : isSolo
            ? (widget.myScore >= 80
                ? 'Awesome vocals! Saved to your local history.'
                : 'Nice practice! Saved to your local history.')
            : isWaitingOpponent
                ? 'Waiting for opponent to finish...'
                : isWinner
                    ? 'You crushed it!'
                    : 'Good effort, keep practicing!';

    final accentColor = !widget.scoreAvailable || isSolo || isWaitingOpponent
        ? const Color(0xFF9B7BFF)
        : isWinner
            ? const Color(0xFFFFD700)
            : const Color(0xFFF44336);

    return Column(
      children: [
        AnimatedBuilder(
          animation: _celebrationController,
          builder: (context, child) {
            return Transform.scale(
              scale: 0.8 + _celebrationController.value * 0.2,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isWinner
                        ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
                        : [const Color(0xFF9B7BFF), const Color(0xFF7A5DD6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.45),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  isSolo
                      ? Icons.music_note_rounded
                      : isWinner
                          ? Icons.emoji_events_rounded
                          : Icons.sports_esports_rounded,
                  size: 46,
                  color: Colors.white,
                ),
              ),
            );
          },
        ).animate().scale(
              delay: 150.ms,
              duration: 500.ms,
              curve: Curves.elasticOut,
            ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isSolo ? 26 : 34,
            fontWeight: FontWeight.w800,
            color: accentColor,
            letterSpacing: 1.6,
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: Color(0xFF969BAA)),
        ).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: 16),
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
                child: widget.song.coverUrl != null &&
                        widget.song.coverUrl!.isNotEmpty
                    ? Image.network(
                        widget.song.coverUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallbackThumb(),
                      )
                    : _fallbackThumb(),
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
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _fallbackThumb() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.song.coverColorValue,
            widget.song.coverColorValue.withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.music_note_rounded, color: Colors.white70, size: 20),
    );
  }

  Widget _buildScoreComparison({
    required bool isWinner,
    required int opponentScore,
  }) {
    return Row(
      children: [
        Expanded(
          child: _ScoreCard(
            label: 'YOU',
            score: widget.myScore,
            grade: _calculateGrade(widget.myScore),
            isWinner: isWinner,
            isCurrentUser: true,
          ),
        ),
        const SizedBox(width: 16),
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
        Expanded(
          child: _ScoreCard(
            label: 'OPPONENT',
            score: opponentScore,
            grade: _calculateGrade(opponentScore),
            isWinner: !isWinner,
            isCurrentUser: false,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildDetailedScores() {
    final b = widget.breakdown;
    final pitchVal = (b?.pitchAccuracy ?? 0).round().clamp(0, 100);
    final timingVal = (b?.timingAccuracy ?? 0).round().clamp(0, 100);
    final stabilityVal = (b?.stability ?? 0).round().clamp(0, 100);
    final vibratoVal = (b?.vibrato ?? 0).round().clamp(0, 100);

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
            value: pitchVal,
            color: const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Timing Accuracy',
            value: timingVal,
            color: const Color(0xFF2196F3),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Stability Bonus',
            value: stabilityVal,
            color: const Color(0xFFFF9800),
          ),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Vibrato Bonus',
            value: vibratoVal,
            color: const Color(0xFF9B7BFF),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 750.ms).slideY(begin: 0.2);
  }

  Widget _buildMMRChanges({required int? mmrDelta, required bool isWinner}) {
    final rankAsync = ref.watch(currentUserRankProvider);
    final rank = rankAsync.asData?.value;
    final tier = rank?.tier ?? RankTier.croak();
    final divisionLabel =
        tier.hasDivisions ? ' ${rank?.divisionLabel ?? ''}' : '';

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
              RankBadge(tier: tier, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tier.name}$divisionLabel',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          mmrDelta != null
                              ? '${mmrDelta >= 0 ? '+' : ''}$mmrDelta MMR'
                              : '${rank?.mmr ?? 1000} MMR (updating...)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: (mmrDelta ?? 0) >= 0
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFFF44336),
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
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => SingingPage(
                    room: widget.room,
                    song: widget.song,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.replay_rounded, size: 20),
            label: const Text('SING AGAIN'),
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
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home_rounded, size: 20),
            label: const Text('BACK TO HOME'),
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
    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2);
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
      width: double.infinity,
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
    const particleCount = 50;
    for (var i = 0; i < particleCount; i++) {
      final seed = i * 137.5;
      final x = (seed * 100) % size.width;
      final yStart = size.height + 50;
      const yEnd = -50.0;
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
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
