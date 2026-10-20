import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/screens/battle_room_page.dart';

class BattlePlayerResult {
  final int rank;
  final String name;
  final int score;
  final int totalQuestions;
  final int accuracy;
  final String timeTaken;
  final int xp;
  final bool isUser;

  BattlePlayerResult({
    required this.rank,
    required this.name,
    required this.score,
    required this.totalQuestions,
    required this.accuracy,
    required this.timeTaken,
    required this.xp,
    this.isUser = false,
  });
}

class BattleResultsPage extends StatelessWidget {
  final Subject subject;
  final String roomCode;
  final int userScore;
  final int totalQuestions;

  const BattleResultsPage({
    super.key,
    required this.subject,
    required this.roomCode,
    required this.userScore,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    // Generate simulated battle rankings with user placed realistically
    final List<BattlePlayerResult> leaderboard = [
      BattlePlayerResult(
        rank: 1,
        name: 'Alice',
        score: (totalQuestions * 0.9).toInt(),
        totalQuestions: totalQuestions,
        accuracy: 90,
        timeTaken: '28s',
        xp: 120,
      ),
      BattlePlayerResult(
        rank: 2,
        name: 'You',
        score: userScore > 0 ? userScore : (totalQuestions * 0.8).toInt(),
        totalQuestions: totalQuestions,
        accuracy: 80,
        timeTaken: '32s',
        xp: 90,
        isUser: true,
      ),
      BattlePlayerResult(
        rank: 3,
        name: 'Bob',
        score: (totalQuestions * 0.7).toInt(),
        totalQuestions: totalQuestions,
        accuracy: 70,
        timeTaken: '36s',
        xp: 60,
      ),
      BattlePlayerResult(
        rank: 4,
        name: 'Charlie',
        score: (totalQuestions * 0.6).toInt(),
        totalQuestions: totalQuestions,
        accuracy: 60,
        timeTaken: '40s',
        xp: 40,
      ),
    ];

    final first = leaderboard[0];
    final second = leaderboard[1];
    final third = leaderboard[2];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a237e),
              Color(0xFF3949ab),
              Color(0xFFF8F9FE),
            ],
            stops: [0.0, 0.35, 0.7],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                    ),
                    const Text(
                      'Battle Results',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.home_rounded, color: Colors.white, size: 26),
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    children: [
                      // Podium Section (Matching Mockup Screen 9)
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // 2nd Place (Silver)
                          _buildPodiumSpot(
                            player: second,
                            height: 130,
                            podiumColor: const Color(0xFF90caf9),
                            badgeColor: const Color(0xFF1976d2),
                            rankLabel: '2',
                            medalIcon: Icons.military_tech_rounded,
                          ),
                          const SizedBox(width: 8),
                          // 1st Place (Gold Center)
                          _buildPodiumSpot(
                            player: first,
                            height: 170,
                            podiumColor: const Color(0xFFffd54f),
                            badgeColor: const Color(0xFFf57f17),
                            rankLabel: '1',
                            hasCrown: true,
                            medalIcon: Icons.emoji_events_rounded,
                          ),
                          const SizedBox(width: 8),
                          // 3rd Place (Bronze)
                          _buildPodiumSpot(
                            player: third,
                            height: 110,
                            podiumColor: const Color(0xFFffab91),
                            badgeColor: const Color(0xFFd84315),
                            rankLabel: '3',
                            medalIcon: Icons.workspace_premium_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Full Leaderboard Table Card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Table Header
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 32,
                                    child: Text(
                                      '#',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                  ),
                                  const Expanded(
                                    flex: 3,
                                    child: Text(
                                      'Player',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Score',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Accuracy',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Time',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 16),

                            // Rows
                            ...leaderboard.map((item) {
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                decoration: BoxDecoration(
                                  color: item.isUser
                                      ? const Color(0xFF5e35b1).withValues(alpha: 0.08)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 32,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: item.rank == 1
                                              ? Colors.amber
                                              : (item.rank == 2
                                                  ? const Color(0xFF90caf9)
                                                  : (item.rank == 3
                                                      ? const Color(0xFFffab91)
                                                      : Colors.grey.withValues(alpha: 0.2))),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${item.rank}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: item.rank <= 3 ? Colors.black87 : Colors.grey[700],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Row(
                                        children: [
                                          Text(
                                            item.name,
                                            style: TextStyle(
                                              fontWeight: item.isUser ? FontWeight.w900 : FontWeight.bold,
                                              fontSize: 14,
                                              color: item.isUser ? const Color(0xFF5e35b1) : const Color(0xFF1a237e),
                                            ),
                                          ),
                                          if (item.isUser)
                                            Container(
                                              margin: const EdgeInsets.only(left: 6),
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF5e35b1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'YOU',
                                                style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${item.score}/${item.totalQuestions}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${item.accuracy}%',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: item.accuracy >= 80 ? const Color(0xFF43a047) : Colors.black87,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        item.timeTaken,
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Action buttons
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const BattleRoomPage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF43a047),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.replay_rounded, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Play Another Round',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF5e35b1), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text(
                            'Back to Home',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5e35b1)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPodiumSpot({
    required BattlePlayerResult player,
    required double height,
    required Color podiumColor,
    required Color badgeColor,
    required String rankLabel,
    required IconData medalIcon,
    bool hasCrown = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasCrown)
          const Icon(Icons.star_rounded, color: Colors.amber, size: 28)
        else
          const SizedBox(height: 28),
        // Avatar circle
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: badgeColor, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rankLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          player.name,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        // Podium block
        Container(
          width: 95,
          height: height,
          decoration: BoxDecoration(
            color: podiumColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${player.score}/${player.totalQuestions}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a237e),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${player.accuracy}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: badgeColor,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${player.xp} XP',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
