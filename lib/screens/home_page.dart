import 'package:flutter/material.dart';
import 'dart:async'; // Added for StreamSubscription
import 'package:kiit_quest/screens/study_material_subject_selector.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/screens/login_page.dart';
import 'package:kiit_quest/screens/user_profile_pyq_selector.dart';
import 'package:kiit_quest/screens/profile_page.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/screens/ai_bot_page.dart';
import 'package:kiit_quest/screens/community_page.dart';
import 'package:kiit_quest/screens/privacy_policy_page.dart';
import 'package:kiit_quest/screens/about_page.dart';
import 'package:kiit_quest/screens/disclaimer_page.dart';
import 'package:kiit_quest/screens/practice_setup_page.dart';
import 'package:kiit_quest/screens/battle_room_page.dart';
// --- ADDED: NECESSARY IMPORT ---
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _initializeAnimations();

    // --- ADDED: NECESSARY NOTIFICATION SETUP ---
    _setupNotifications();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchUser();
    });
  }

  // --- ADDED: NECESSARY NOTIFICATION LOGIC ---
  // Store the subscription so we can cancel it later
  StreamSubscription<RemoteMessage>? _messageSubscription;

  void _setupNotifications() async {
    if (kIsWeb) return; // Skip Firebase setup on web
    
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // 1. Request Permission
    await messaging.requestPermission();

    // 2. Subscribe to the community topic
    await messaging.subscribeToTopic('community_posts');

    // 3. Listen for foreground notifications
    _messageSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null && mounted) {
        _showSnackBar(
          '${message.notification!.title}: ${message.notification!.body}',
          isNotification: true,
        );
      }
    });
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _animationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  void _showInfoMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
                "App Information",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a237e),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: Color(0xFF5e35b1),
                ),
                title: const Text(
                  "About KIIT Quest",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("Developed by Abhishek Dhal"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutPage()),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.privacy_tip_outlined,
                  color: Color(0xFF2980b9),
                ),
                title: const Text(
                  "Privacy Policy",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("How we handle your data"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyPage(),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.gavel_outlined, color: Colors.orange),
                title: const Text(
                  "Important Disclaimer",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("Important notice"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DisclaimerPage()),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFf3e5f5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFF5e35b1),
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Logout?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a237e),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Are you sure you want to logout?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF5e35b1),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5e35b1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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

    if (confirmed == true) {
      try {
        await _apiService.logoutUser();
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      } catch (e) {
        if (mounted) {
          _showSnackBar('Logout failed: $e', isError: true);
        }
      }
    }
  }

  // UPDATED SNACKBAR: Added isNotification parameter
  void _showSnackBar(String message, {bool isError = false, bool isNotification = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : (isNotification ? Icons.campaign_rounded : Icons.check_circle_outline),
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFd32f2f)
            : const Color(0xFF5e35b1),
        behavior: SnackBarBehavior.floating,
        action: isNotification ? SnackBarAction(
          label: "VIEW",
          textColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CommunityPage()),
          ),
        ) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  Widget _buildWelcomeHeader(UserProvider userProvider) {
    final String name = userProvider.user?.name ?? 'Guest';
    final String branch = userProvider.user?.branch ?? 'KIIT University';

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Transform.translate(
        offset: Offset(0, _slideAnimation.value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5e35b1).withAlpha(30),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1a237e),
                    Color(0xFF283593),
                    Color(0xFF3949ab),
                    Color(0xFF5e35b1),
                  ],
                  stops: [0.0, 0.3, 0.6, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -30,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -20,
                    left: -20,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'G',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5e35b1),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome Back',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.8),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                branch.length > 25
                                    ? '${branch.substring(0, 25)}...'
                                    : branch,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            _buildHeaderIconButton(
                              Icons.person_outline,
                              () async {
                                final updated = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfilePage(),
                                  ),
                                );
                                if (updated == true) userProvider.fetchUser();
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildHeaderIconButton(
                              Icons.logout_rounded,
                              _logout,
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
        ),
      ),
    );
  }

  Widget _buildHeaderIconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildFeatureTile(
    UserProvider userProvider,
    String name,
    IconData icon,
    Widget page,
    Color color,
    int index,
  ) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 500 + (index * 150)),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (name == "Previous Year Questions") {
              final user = userProvider.user;
              if (user != null &&
                  user.school.isNotEmpty &&
                  user.branch.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => page),
                );
              } else {
                _showSnackBar(
                  'Please update your Profile details first.',
                  isError: true,
                );
              }
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => page));
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 30, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.visible,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a237e),
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.state == UserState.loading &&
              userProvider.user == null) {
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1a237e),
                    Color(0xFF283593),
                    Color(0xFF5e35b1),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final screenWidth = MediaQuery.of(context).size.width;
          final crossAxisCount = screenWidth > 600 ? 3 : 2;

          return Stack(
            children: [
              ...List.generate(8, (index) {
                return AnimatedBuilder(
                  animation: _backgroundController,
                  builder: (context, child) {
                    final offset =
                        (_backgroundController.value * 100 + index * 40) % 100;
                    return Positioned(
                      top:
                          (index * 100.0 + offset) %
                          MediaQuery.of(context).size.height,
                      left: (index * 150.0) % MediaQuery.of(context).size.width,
                      child: Opacity(
                        opacity: 0.03,
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 40,
                          color: Color(0xFF5e35b1),
                        ),
                      ),
                    );
                  },
                );
              }),
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 0,
                    pinned: true,
                    elevation: 0,
                    backgroundColor: Colors.white,
                    centerTitle: true,

                    actions: [
                      IconButton(
                        tooltip: 'Community & Notifications',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CommunityPage(),
                            ),
                          );
                        },
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.notifications_outlined,
                              color: Color(0xFF5e35b1),
                              size: 26,
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFe91e63),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showInfoMenu(context),
                        icon: const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFF5e35b1),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'KIIT QUEST',
                          style: TextStyle(
                            color: Color(0xFF1a237e),
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildWelcomeHeader(userProvider),
                        if (userProvider.user != null &&
                            (userProvider.user!.school.isEmpty ||
                                userProvider.user!.school == 'N/A' ||
                                userProvider.user!.branch.isEmpty ||
                                userProvider.user!.branch == 'N/A' ||
                                userProvider.user!.semester.isEmpty ||
                                userProvider.user!.semester == 'N/A'))
                          Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                              left: 20,
                              right: 20,
                            ),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF5e35b1).withOpacity(0.9),
                                  const Color(0xFF4527a0).withOpacity(0.9),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF5e35b1).withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_outline_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Incomplete Profile",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        "Complete your profile to unlock PYQs & Study Materials.",
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    final updated = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const ProfilePage(),
                                      ),
                                    );
                                    if (updated == true)
                                      userProvider.fetchUser();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF5e35b1),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "FIX NOW",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 35),
                        _buildSectionHeader("Practice"),
                        const SizedBox(height: 16),
                        _buildPracticeHeroCard(),
                        const SizedBox(height: 16),
                        _buildGrid(crossAxisCount, [
                          {
                            "name": "Previous Year Questions",
                            "icon": Icons.quiz_rounded,
                            "page": const UserProfilePyqSelector(),
                            "color": const Color(0xFF5e35b1),
                          },
                          {
                            "name": "Study Material & Notes",
                            "icon": Icons.collections_bookmark_rounded,
                            "page": const StudyMaterialSubjectSelector(),
                            "color": const Color(0xFF1976d2),
                          },
                        ], userProvider),
                        const SizedBox(height: 40),
                        _buildSectionHeader("Battle"),
                        const SizedBox(height: 16),
                        _buildBattleHeroCard(),
                        const SizedBox(height: 40),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                size: 18,
                                color: const Color(0xFF5e35b1).withOpacity(0.6),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Study Smart, Score Better',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(
                                    0xFF5e35b1,
                                  ).withOpacity(0.6),
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      floatingActionButton: FadeTransition(
        opacity: _fadeAnimation,
        child: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF5e35b1),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AIBotPage()),
          ),
          label: const Text(
            "KIIT MITRA",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          icon: const Icon(Icons.psychology_outlined, color: Colors.white),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(
    int count,
    List<Map<String, dynamic>> items,
    UserProvider up,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: count,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.95,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) => _buildFeatureTile(
          up,
          items[i]["name"],
          items[i]["icon"],
          items[i]["page"],
          items[i]["color"],
          i,
        ),
      ),
    );
  }

  Widget _buildPracticeHeroCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PracticeSetupPage()),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2e7d32),
                    Color(0xFF43a047),
                    Color(0xFF66bb6a),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF43a047).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned(
                      right: -15,
                      top: -15,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.psychology_alt_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      "Interactive Practice",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        "START",
                                        style: TextStyle(
                                          color: Color(0xFF2e7d32),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Choose subject, set timer, and test yourself with instant explanations",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBattleHeroCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BattleRoomPage()),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFc2185b),
                    Color(0xFFe91e63),
                    Color(0xFF8e24aa),
                    Color(0xFF5e35b1),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFe91e63).withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.sports_esports_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      "Battle",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.amber,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        "LIVE 1v1",
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Create or join multiplayer quiz rooms to challenge batchmates",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a237e),
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:kiit_quest/screens/study_material_subject_selector.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:kiit_quest/services/api_service.dart';
// import 'package:kiit_quest/screens/login_page.dart';
// import 'package:kiit_quest/screens/user_profile_pyq_selector.dart';
// import 'package:kiit_quest/screens/profile_page.dart';
// import 'package:kiit_quest/providers/user_provider.dart';
// import 'package:kiit_quest/screens/ai_bot_page.dart';
// import 'package:kiit_quest/screens/community_page.dart';
// import 'package:kiit_quest/screens/privacy_policy_page.dart';

// import 'package:kiit_quest/screens/about_page.dart';
// import 'package:kiit_quest/screens/disclaimer_page.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
//   late AnimationController _animationController;
//   late AnimationController _backgroundController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _slideAnimation;
//   late ApiService _apiService;

//   @override
//   void initState() {
//     super.initState();
//     _apiService = Provider.of<ApiService>(context, listen: false);
//     _initializeAnimations();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<UserProvider>(context, listen: false).fetchUser();
//     });
//   }

//   void _initializeAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1200),
//       vsync: this,
//     );

//     _backgroundController = AnimationController(
//       duration: const Duration(seconds: 20),
//       vsync: this,
//     )..repeat();

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
//       ),
//     );

//     _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
//       ),
//     );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _backgroundController.dispose();
//     super.dispose();
//   }

//   void _showInfoMenu(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return Container(
//           padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: Colors.grey[300],
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               const Text(
//                 "App Information",
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1a237e),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               ListTile(
//                 leading: const Icon(
//                   Icons.info_outline,
//                   color: Color(0xFF5e35b1),
//                 ),
//                 title: const Text(
//                   "About KIIT Quest",
//                   style: TextStyle(fontWeight: FontWeight.w600),
//                 ),
//                 subtitle: const Text("Developed by Abhishek Dhal"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => const AboutPage()),
//                   );
//                 },
//               ),
//               const Divider(height: 1),
//               ListTile(
//                 leading: const Icon(
//                   Icons.privacy_tip_outlined,
//                   color: Color(0xFF2980b9),
//                 ),
//                 title: const Text(
//                   "Privacy Policy",
//                   style: TextStyle(fontWeight: FontWeight.w600),
//                 ),
//                 subtitle: const Text("How we handle your data"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const PrivacyPolicyPage(),
//                     ),
//                   );
//                 },
//               ),
//               const Divider(height: 1),
//               ListTile(
//                 leading: const Icon(Icons.gavel_outlined, color: Colors.orange),
//                 title: const Text(
//                   "Important Disclaimer",
//                   style: TextStyle(fontWeight: FontWeight.w600),
//                 ),
//                 subtitle: const Text("Important notice"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => const DisclaimerPage()),
//                   );
//                 },
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Future<void> _logout() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(24),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: const BoxDecoration(
//                   color: Color(0xFFf3e5f5),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.logout_rounded,
//                   color: Color(0xFF5e35b1),
//                   size: 32,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'Logout?',
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1a237e),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               const Text(
//                 'Are you sure you want to logout?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 15, color: Colors.grey),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextButton(
//                       onPressed: () => Navigator.pop(context, false),
//                       style: TextButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           color: Color(0xFF5e35b1),
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(context, true),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF5e35b1),
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Logout',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         await _apiService.logoutUser();
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.clear();

//         if (!mounted) return;
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (_) => const LoginPage()),
//           (route) => false,
//         );
//       } catch (e) {
//         if (mounted) {
//           _showSnackBar('Logout failed: $e', isError: true);
//         }
//       }
//     }
//   }

//   void _showSnackBar(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(
//               isError ? Icons.error_outline : Icons.check_circle_outline,
//               color: Colors.white,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 message,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: isError
//             ? const Color(0xFFd32f2f)
//             : const Color(0xFF5e35b1),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         margin: const EdgeInsets.all(16),
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//       ),
//     );
//   }

//   Widget _buildWelcomeHeader(UserProvider userProvider) {
//     final String name = userProvider.user?.name ?? 'Guest';
//     final String branch = userProvider.user?.branch ?? 'KIIT University';

//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: Transform.translate(
//         offset: Offset(0, _slideAnimation.value),
//         child: Container(
//           margin: const EdgeInsets.symmetric(horizontal: 20),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(28),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF5e35b1).withAlpha(30),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(28),
//             child: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color(0xFF1a237e),
//                     Color(0xFF283593),
//                     Color(0xFF3949ab),
//                     Color(0xFF5e35b1),
//                   ],
//                   stops: [0.0, 0.3, 0.6, 1.0],
//                 ),
//               ),
//               child: Stack(
//                 children: [
//                   Positioned(
//                     top: -30,
//                     right: -30,
//                     child: Container(
//                       width: 100,
//                       height: 100,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withOpacity(0.1),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     bottom: -20,
//                     left: -20,
//                     child: Container(
//                       width: 80,
//                       height: 80,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withOpacity(0.1),
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(24),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 60,
//                           height: 60,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(16),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.2),
//                                 blurRadius: 10,
//                                 offset: const Offset(0, 5),
//                               ),
//                             ],
//                           ),
//                           child: Center(
//                             child: Text(
//                               name.isNotEmpty ? name[0].toUpperCase() : 'G',
//                               style: const TextStyle(
//                                 fontSize: 28,
//                                 fontWeight: FontWeight.bold,
//                                 color: Color(0xFF5e35b1),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Welcome Back',
//                                 style: TextStyle(
//                                   fontSize: 13,
//                                   color: Colors.white.withOpacity(0.8),
//                                   letterSpacing: 0.5,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 name,
//                                 style: const TextStyle(
//                                   fontSize: 20,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                   letterSpacing: 0.5,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 branch.length > 25
//                                     ? '${branch.substring(0, 25)}...'
//                                     : branch,
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.white.withOpacity(0.7),
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ],
//                           ),
//                         ),
//                         Column(
//                           children: [
//                             _buildHeaderIconButton(
//                               Icons.person_outline,
//                               () async {
//                                 final updated = await Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => const ProfilePage(),
//                                   ),
//                                 );
//                                 if (updated == true) userProvider.fetchUser();
//                               },
//                             ),
//                             const SizedBox(height: 10),
//                             _buildHeaderIconButton(
//                               Icons.logout_rounded,
//                               _logout,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeaderIconButton(IconData icon, VoidCallback onTap) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: Colors.white.withOpacity(0.3),
//               width: 1.5,
//             ),
//           ),
//           child: Icon(icon, color: Colors.white, size: 20),
//         ),
//       ),
//     );
//   }

//   Widget _buildFeatureTile(
//     UserProvider userProvider,
//     String name,
//     IconData icon,
//     Widget page,
//     Color color,
//     int index,
//   ) {
//     return TweenAnimationBuilder(
//       duration: Duration(milliseconds: 500 + (index * 150)),
//       tween: Tween<double>(begin: 0.0, end: 1.0),
//       builder: (context, double value, child) {
//         return Transform.translate(
//           offset: Offset(0, 30 * (1 - value)),
//           child: Opacity(opacity: value, child: child),
//         );
//       },
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             if (name == "Previous Year Questions") {
//               final user = userProvider.user;
//               if (user != null &&
//                   user.school.isNotEmpty &&
//                   user.branch.isNotEmpty) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => page),
//                 );
//               } else {
//                 _showSnackBar(
//                   'Please update your Profile details first.',
//                   isError: true,
//                 );
//               }
//             } else {
//               Navigator.push(context, MaterialPageRoute(builder: (_) => page));
//             }
//           },
//           borderRadius: BorderRadius.circular(20),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.08),
//                   blurRadius: 15,
//                   offset: const Offset(0, 5),
//                 ),
//               ],
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(18),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [color, color.withOpacity(0.8)],
//                       ),
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: color.withOpacity(0.3),
//                           blurRadius: 12,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Icon(icon, size: 36, color: Colors.white),
//                   ),
//                   const SizedBox(height: 14),
//                   Text(
//                     name,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1a237e),
//                       height: 1.3,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFf5f5f5),
//       body: Consumer<UserProvider>(
//         builder: (context, userProvider, child) {
//           if (userProvider.state == UserState.loading &&
//               userProvider.user == null) {
//             return Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color(0xFF1a237e),
//                     Color(0xFF283593),
//                     Color(0xFF5e35b1),
//                   ],
//                 ),
//               ),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       strokeWidth: 3,
//                     ),
//                     const SizedBox(height: 20),
//                     Text(
//                       'Loading...',
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.8),
//                         fontSize: 16,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }

//           final screenWidth = MediaQuery.of(context).size.width;
//           final crossAxisCount = screenWidth > 600 ? 3 : 2;

//           return Stack(
//             children: [
//               ...List.generate(8, (index) {
//                 return AnimatedBuilder(
//                   animation: _backgroundController,
//                   builder: (context, child) {
//                     final offset =
//                         (_backgroundController.value * 100 + index * 40) % 100;
//                     return Positioned(
//                       top:
//                           (index * 100.0 + offset) %
//                           MediaQuery.of(context).size.height,
//                       left: (index * 150.0) % MediaQuery.of(context).size.width,
//                       child: Opacity(
//                         opacity: 0.03,
//                         child: const Icon(
//                           Icons.menu_book_rounded,
//                           size: 40,
//                           color: Color(0xFF5e35b1),
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               }),
//               CustomScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 slivers: [
//                   SliverAppBar(
//                     expandedHeight: 0,
//                     pinned: true,
//                     elevation: 0,
//                     backgroundColor: Colors.white,
//                     centerTitle: true,

//                     actions: [
//                       IconButton(
//                         onPressed: () => _showInfoMenu(context),
//                         icon: const Icon(
//                           Icons.info_outline_rounded,
//                           color: Color(0xFF5e35b1),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                     ],
//                     title: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Container(
//                           width: 36,
//                           height: 36,
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
//                             ),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Icon(
//                             Icons.school_rounded,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         const Text(
//                           'KIIT QUEST',
//                           style: TextStyle(
//                             color: Color(0xFF1a237e),
//                             fontWeight: FontWeight.bold,
//                             fontSize: 20,
//                             letterSpacing: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SliverToBoxAdapter(
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 20),
//                         _buildWelcomeHeader(userProvider),
//                         const SizedBox(height: 40),
//                         _buildSectionHeader("Core Learning"),
//                         const SizedBox(height: 16),
//                         _buildGrid(crossAxisCount, [
//                           {
//                             "name": "Previous Year Questions",
//                             "icon": Icons.quiz_rounded,
//                             "page": const UserProfilePyqSelector(),
//                             "color": const Color(0xFF5e35b1),
//                           },
//                           {
//                             "name": "Study Material & Notes",
//                             "icon": Icons.collections_bookmark_rounded,
//                             "page": const StudyMaterialSubjectSelector(),
//                             "color": const Color(0xFF1976d2),
//                           },
//                         ], userProvider),
//                         const SizedBox(height: 40),
//                         _buildSectionHeader("Connect & Assist"),
//                         const SizedBox(height: 16),
//                         _buildGrid(crossAxisCount, [
//                           {
//                             "name": "Community & Discussion",
//                             "icon": Icons.people_rounded,
//                             "page": const CommunityPage(),
//                             "color": const Color(0xFF43a047),
//                           },
//                         ], userProvider),
//                         const SizedBox(height: 40),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 20),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.lightbulb_outline,
//                                 size: 18,
//                                 color: const Color(0xFF5e35b1).withOpacity(0.6),
//                               ),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Study Smart, Score Better',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: const Color(
//                                     0xFF5e35b1,
//                                   ).withOpacity(0.6),
//                                   letterSpacing: 1,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 100),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           );
//         },
//       ),
//       floatingActionButton: FadeTransition(
//         opacity: _fadeAnimation,
//         child: FloatingActionButton.extended(
//           backgroundColor: const Color(0xFF5e35b1),
//           onPressed: () => Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AIBotPage()),
//           ),
//           label: const Text(
//             "KIIT MITRA",
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//               letterSpacing: 1.5,
//             ),
//           ),
//           icon: const Icon(Icons.psychology_outlined, color: Colors.white),
//           elevation: 8,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildGrid(
//     int count,
//     List<Map<String, dynamic>> items,
//     UserProvider up,
//   ) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: GridView.builder(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: count,
//           crossAxisSpacing: 16,
//           mainAxisSpacing: 16,
//           childAspectRatio: 1.05,
//         ),
//         itemCount: items.length,
//         itemBuilder: (context, i) => _buildFeatureTile(
//           up,
//           items[i]["name"],
//           items[i]["icon"],
//           items[i]["page"],
//           items[i]["color"],
//           i,
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Align(
//           alignment: Alignment.centerLeft,
//           child: Text(
//             title,
//             style: const TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a237e),
//               letterSpacing: 0.5,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
