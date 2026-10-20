import 'package:flutter/material.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/screens/quest_game_page.dart';
import 'package:kiit_quest/screens/quest_lobby_page.dart';

class QuestModePage extends StatefulWidget {
  final String branch;
  final String semester;
  final Subject subject;

  const QuestModePage({
    super.key,
    required this.branch,
    required this.semester,
    required this.subject,
  });

  @override
  State<QuestModePage> createState() => _QuestModePageState();
}

class _QuestModePageState extends State<QuestModePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  final _roomCodeController = TextEditingController();
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic)),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _roomCodeController.dispose();
    super.dispose();
  }

  void _startSinglePlay() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestGamePage(
          branch: widget.branch,
          semester: widget.semester,
          subject: widget.subject,
          isMultiplayer: false,
        ),
      ),
    );
  }

  void _createMultiplayerRoom() async {
    setState(() => _isConnecting = true);

    // Simulate calling the backend to create a room.
    // In a future step, this will hit `POST /api/quest/room/create`
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _isConnecting = false);

    // Generate a random 6 character code for demonstration
    final generatedCode = (100000 + (900000 * (DateTime.now().millisecond / 1000))).toInt().toString();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestLobbyPage(
          branch: widget.branch,
          semester: widget.semester,
          subject: widget.subject,
          roomCode: generatedCode,
          isHost: true,
        ),
      ),
    );
  }

  void _showJoinRoomDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.group_add_rounded,
                color: primaryPurple,
                size: 40,
              ),
              const SizedBox(height: 16),
              const Text(
                'Join Multiplayer Room',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a237e),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Enter the 6-digit room code shared by the host:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _roomCodeController,
                maxLength: 6,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFFf3e5f5),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: primaryPurple, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final code = _roomCodeController.text.trim();
                        if (code.length != 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Please enter a valid 6-digit room code.'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                          return;
                        }
                        Navigator.pop(context);
                        _joinMultiplayerRoom(code);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Join',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _joinMultiplayerRoom(String code) async {
    setState(() => _isConnecting = true);

    // Simulate connecting to the room.
    // In a future step, this will hit `POST /api/quest/room/join`
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;
    setState(() => _isConnecting = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestLobbyPage(
          branch: widget.branch,
          semester: widget.semester,
          subject: widget.subject,
          roomCode: code,
          isHost: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite,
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
              backgroundWhite,
            ],
            stops: [0.0, 0.4, 0.8],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _slideAnimation.value),
                            child: child,
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Choose Game Mode',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.subject.name,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            _buildModeCard(
                              title: 'Single Play & Revision',
                              subtitle: 'Learn at your own pace, test your knowledge, and review weak areas.',
                              icon: Icons.person_rounded,
                              colors: [primaryPurple, lightPurple],
                              onTap: _isConnecting ? () {} : _startSinglePlay,
                            ),
                            const SizedBox(height: 20),
                            _buildModeCard(
                              title: 'Multiplayer Challenge',
                              subtitle: 'Create a room or join with a room code to play live with your friends.',
                              icon: Icons.groups_rounded,
                              colors: [const Color(0xFFe91e63), const Color(0xFFff4081)],
                              onTap: _isConnecting
                                  ? () {}
                                  : () {
                                      showModalBottomSheet(
                                        context: context,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) => _buildMultiplayerOptionsSheet(),
                                      );
                                    },
                            ),
                            if (_isConnecting) ...[
                              const SizedBox(height: 30),
                              const CircularProgressIndicator(color: primaryPurple),
                              const SizedBox(height: 10),
                              const Text('Connecting to game server...', style: TextStyle(color: Colors.grey)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, color: Colors.white, size: 36),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMultiplayerOptionsSheet() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Multiplayer Challenge',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a237e),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildSheetButton(
                  title: 'Create Room',
                  icon: Icons.add_box_rounded,
                  color: primaryPurple,
                  onTap: () {
                    Navigator.pop(context);
                    _createMultiplayerRoom();
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSheetButton(
                  title: 'Join Room',
                  icon: Icons.vpn_key_rounded,
                  color: const Color(0xFFe91e63),
                  onTap: () {
                    Navigator.pop(context);
                    _showJoinRoomDialog();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSheetButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
