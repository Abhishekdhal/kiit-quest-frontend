import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/models.dart';

const List<String> schoolOptions = [
  'School of Computer Engineering',
  'School of Electronics Engineering',
  'Other School',
];

const Map<String, List<String>> branchOptions = {
  'School of Computer Engineering': [
    '(CSE) Computer Science & Engineering',
    '(IT) Information Technology',
    '(CSSE) Computer Science & Systems Engineering',
    '(CSCE) Computer Science & Communication Engineering',
  ],
  'School of Electronics Engineering': [
    '(ETC) Electronics and Telecommunication Engineering',
    '(EEE) Electronics and Electrical Engineering',
    '(ECSE) Electronics and Computer Science Engineering',
  ],
  'Other School': ['N/A'],
};

final List<String> semesterOptions = List<String>.generate(
  8,
  (i) => 'Semester ${i + 1}',
);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  bool _isEditing = false;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _fadeAnimation;

  String? _selectedSchool;
  String? _selectedBranch;
  String? _selectedSemester;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _animationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = Provider.of<UserProvider>(context).user;
    if (user != null) {
      _initializeControllers(user);
    }
  }

  void _initializeControllers(User user) {
    if (_nameController.text.isEmpty) {
      _nameController.text = user.name;
      _selectedSchool = schoolOptions.contains(user.school)
          ? user.school
          : schoolOptions.first;

      if (branchOptions.containsKey(_selectedSchool)) {
        _selectedBranch = branchOptions[_selectedSchool]!.contains(user.branch)
            ? user.branch
            : branchOptions[_selectedSchool]!.first;
      }

      String userSem = user.semester.toString();
      if (!userSem.startsWith('Semester')) {
        userSem = 'Semester $userSem';
      }

      _selectedSemester = semesterOptions.contains(userSem)
          ? userSem
          : 'Semester 1';
    }
  }

  void _toggleEdit() {
    setState(() => _isEditing = !_isEditing);
  }

  Future<void> _saveProfile(UserProvider userProvider) async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final semesterValue = _selectedSemester!
            .replaceAll('Semester ', '')
            .trim();
        await userProvider.updateUser(
          name: _nameController.text.trim(),
          school: _selectedSchool!,
          branch: _selectedBranch!,
          semester: semesterValue,
        );
        if (!mounted) return;
        setState(() {
          _isEditing = false;
          _isLoading = false;
        });
        _showCustomSnackBar('Profile updated successfully!', isError: false);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showCustomSnackBar('Update failed: ${e.toString()}', isError: true);
      }
    }
  }

  Future<void> _handleDeleteAccount(UserProvider userProvider) async {
    final bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Delete Account?',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
            content: const Text(
              'This action is permanent. All your quest data, scores, and profile will be deleted immediately.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('CANCEL'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text(
                  'DELETE',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      setState(() => _isLoading = true);
      try {
        await userProvider.deleteUserAccount();

        if (!mounted) return;
        setState(() => _isLoading = false);

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 60,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Account Closure Confirmed',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                const Text(
                  'We’re writing to confirm that your account has been successfully deleted. We’re sad to see you go, but we respect your decision.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Best of luck,\nKIIT QUEST TEAM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5e35b1),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context), // Close dialog
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5e35b1),
                    ),
                    child: const Text(
                      'BACK TO LOGIN',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        if (!mounted) return;
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showCustomSnackBar('Deletion failed: ${e.toString()}', isError: true);
      }
    }
  }

  void _cancelEdit(User user) {
    setState(() {
      _isEditing = false;
      _nameController.text = user.name;
      _selectedSchool = user.school;
      _selectedBranch = user.branch;
      _initializeControllers(user);
    });
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.red : const Color(0xFF5e35b1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    List<String> parts = name.trim().split(' ');
    return parts.length > 1
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final User? user = userProvider.user;

    if (user == null && !_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      body: Stack(
        children: [
          ...List.generate(6, (index) {
            return AnimatedBuilder(
              animation: _backgroundController,
              builder: (context, child) {
                final offset =
                    (_backgroundController.value * 100 + index * 50) % 100;
                return Positioned(
                  top:
                      (index * 120.0 + offset) %
                      MediaQuery.of(context).size.height,
                  left: (index * 180.0) % MediaQuery.of(context).size.width,
                  child: Opacity(
                    opacity: 0.03,
                    child: const Icon(
                      Icons.person_outline,
                      size: 50,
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
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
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
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              child: Text(
                                _getInitials(_nameController.text),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5e35b1),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _nameController.text,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context, true),
                ),
                actions: [
                  if (!_isEditing)
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                      ),
                      onPressed: _toggleEdit,
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => _cancelEdit(user!),
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isEditing) ...[
                          _buildEditField(
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 20),
                          _buildDropdownField(
                            value: _selectedSchool,
                            label: 'School',
                            icon: Icons.school_outlined,
                            items: schoolOptions,
                            onChanged: (val) => setState(() {
                              _selectedSchool = val;
                              _selectedBranch = null;
                            }),
                          ),
                          const SizedBox(height: 20),
                          _buildDropdownField(
                            value: _selectedBranch,
                            label: 'Branch',
                            icon: Icons.book_outlined,
                            items: _selectedSchool != null
                                ? branchOptions[_selectedSchool]!
                                : [],
                            onChanged: (val) =>
                                setState(() => _selectedBranch = val),
                          ),
                          const SizedBox(height: 20),
                          _buildDropdownField(
                            value: _selectedSemester,
                            label: 'Semester',
                            icon: Icons.calendar_today_outlined,
                            items: semesterOptions,
                            onChanged: (val) =>
                                setState(() => _selectedSemester = val),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => _saveProfile(userProvider),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF5e35b1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      'SAVE CHANGES',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ] else ...[
                          const Text(
                            'Profile Information',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1a237e),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (user != null) ...[
                            _buildInfoCard(
                              'Full Name',
                              user.name,
                              Icons.person_outline,
                            ),
                            _buildInfoCard(
                              'Email',
                              user.email,
                              Icons.email_outlined,
                            ),
                            _buildInfoCard(
                              'School',
                              user.school,
                              Icons.school_outlined,
                            ),
                            _buildInfoCard(
                              'Branch',
                              user.branch,
                              Icons.book_outlined,
                            ),
                            _buildInfoCard(
                              'Semester',
                              'Semester ${user.semester}',
                              Icons.calendar_today_outlined,
                            ),
                          ],

                          const SizedBox(height: 40),
                          const Divider(),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : () => _handleDeleteAccount(userProvider),
                              icon: const Icon(
                                Icons.delete_forever,
                                color: Colors.redAccent,
                              ),
                              label: const Text(
                                'DELETE ACCOUNT',
                                style: TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: Colors.redAccent,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 40),
                        Center(
                          child: Text(
                            'Study Smart, Score Better',
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF5e35b1).withAlpha(60),
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFf3e5f5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF5e35b1), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF5e35b1)),
        filled: true,
        fillColor: const Color(0xFFf3e5f5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF5e35b1)),
        filled: true,
        fillColor: const Color(0xFFf3e5f5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}
