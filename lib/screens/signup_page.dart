import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'package:google_sign_in/google_sign_in.dart';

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

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedSchool;
  String? _selectedBranch;
  String? _selectedSemester;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  late ApiService _apiService;

  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _setupAnimations();
  }

  void _setupAnimations() {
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

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _animationController.forward();
  }

  bool _isValidKiitEmail(String email) {
    return email.trim().toLowerCase().endsWith('@kiit.ac.in');
  }

  bool _isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^[6-9]\d{9}$');
    return phoneRegex.hasMatch(phone.trim());
  }

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (!_isValidKiitEmail(_emailController.text)) {
      _showCustomSnackBar(
        "Please enter a valid email",
        isError: true,
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showCustomSnackBar("Passwords do not match", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _apiService.signupUser(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        school: _selectedSchool!,
        branch: _selectedBranch!,
        semester: _selectedSemester!,
        password: _passwordController.text,
      );

      if (!mounted) return;

      await Provider.of<UserProvider>(context, listen: false).fetchUser();

      _showCustomSnackBar("Account created successfully!", isError: false);

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      _showCustomSnackBar(
        e.toString().replaceAll('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fillFromGoogle() async {
    setState(() => _isLoading = true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId:
            '1044009284481-kosamf1krs08o2hs82kab2c5lglfd7a6.apps.googleusercontent.com',
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      if (!googleUser.email.endsWith('@kiit.ac.in')) {
        _showCustomSnackBar(
          "Only @kiit.ac.in emails are allowed for registration.",
          isError: true,
        );
        await googleSignIn.signOut();
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception("Failed to get ID token from Google");
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.registerWithGoogle(
        name: googleUser.displayName ?? "User",
        email: googleUser.email,
        idToken: idToken,
      );

      if (!mounted) return;

      if (userProvider.state == UserState.success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
      } else {
        _showCustomSnackBar(userProvider.errorMessage, isError: true);
      }
    } catch (e) {
      _showCustomSnackBar("Google Registration failed. Please try again.",
          isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      obscureText:
          isPassword &&
          (controller == _passwordController
              ? _obscurePassword
              : _obscureConfirmPassword),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(
          color: Color(0xFF5e35b1),
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  (controller == _passwordController
                          ? _obscurePassword
                          : _obscureConfirmPassword)
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF5e35b1),
                ),
                onPressed: () {
                  setState(() {
                    if (controller == _passwordController) {
                      _obscurePassword = !_obscurePassword;
                    } else {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    }
                  });
                },
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFf3e5f5),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF5e35b1), width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFd32f2f), width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFd32f2f), width: 2.5),
        ),
      ),
      validator:
          validator ??
          (value) => value!.isEmpty ? 'This field is required' : null,
    );
  }

  Widget _buildDropdown({
    required String labelText,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(
          color: Color(0xFF5e35b1),
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
        prefixIcon: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_drop_down_circle,
            color: Colors.white,
            size: 20,
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFf3e5f5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF5e35b1), width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFd32f2f), width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFd32f2f), width: 2.5),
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
      validator:
          validator ?? (v) => v == null ? 'Please select an option' : null,
      dropdownColor: const Color(0xFFf3e5f5),
      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF5e35b1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a237e),
              Color(0xFF283593),
              Color(0xFF3949ab),
              Color(0xFF5e35b1),
              Color(0xFF7e57c2),
            ],
            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
        ),
        child: Stack(
          children: [
            ...List.generate(12, (index) {
              return AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  final offset =
                      (_backgroundController.value * 100 + index * 30) % 100;
                  return Positioned(
                    top:
                        (index * 73.0 + offset) %
                        MediaQuery.of(context).size.height,
                    left: (index * 117.0) % MediaQuery.of(context).size.width,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Transform.rotate(
                        angle: (index * 0.3),
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 35,
                          color: Colors.white.withAlpha(26),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            Positioned(
              top: -50,
              right: -50,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(13),
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: -80,
              left: -80,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(13),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _slideAnimation.value),
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Opacity(
                            opacity: _fadeAnimation.value,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Column(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(76),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                        ),
                                        BoxShadow(
                                          color: const Color(
                                            0xFF5e35b1,
                                          ).withAlpha(102),
                                          blurRadius: 40,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                      border: Border.all(
                                        color: const Color(0xFF5e35b1),
                                        width: 3,
                                      ),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              17,
                                            ),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF5e35b1),
                                                Color(0xFF7e57c2),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.school_rounded,
                                          size: 50,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  ShaderMask(
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                          colors: [
                                            Colors.white,
                                            Color(0xFFe1bee7),
                                            Color(0xFFce93d8),
                                          ],
                                        ).createShader(bounds),
                                    child: const Text(
                                      'CREATE ACCOUNT',
                                      style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 3,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black26,
                                            offset: Offset(2, 2),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  Text(
                                    'Join Our Learning Community',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white.withAlpha(204),
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 30),

                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(51),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                        ),
                                        BoxShadow(
                                          color: const Color(
                                            0xFF5e35b1,
                                          ).withAlpha(76),
                                          blurRadius: 40,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(32),
                                      child: Form(
                                        key: _formKey,
                                        child: Column(
                                          children: [
                                            SizedBox(
                                              width: double.infinity,
                                              height: 56,
                                              child: OutlinedButton(
                                                onPressed: _isLoading ? null : _fillFromGoogle,
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor: Colors.white.withOpacity(0.1),
                                                  side: BorderSide(color: Colors.white.withOpacity(0.2)),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                                child: _isLoading
                                                    ? const SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                        ),
                                                      )
                                                    : Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Image.asset(
                                                            'assets/google_logo.png',
                                                            height: 22,
                                                            width: 22,
                                                            errorBuilder: (context, error, stackTrace) => 
                                                              const Icon(Icons.account_circle, size: 22, color: Colors.white70),
                                                          ),
                                                          const SizedBox(width: 16),
                                                          const Text(
                                                            "Continue with Google",
                                                            style: TextStyle(
                                                              color: Color(0xFF5e35b1),
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                              letterSpacing: 0.5,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            const Row(
                                              children: [
                                                Expanded(child: Divider()),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                                  child: Text(
                                                    "OR",
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(child: Divider()),
                                              ],
                                            ),
                                            const SizedBox(height: 20),
                                            _buildTextField(
                                              controller: _nameController,
                                              labelText: 'Full Name',
                                              hintText: 'Enter your full name',
                                              icon: Icons.person_outline,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter your name';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 18),

                                            _buildTextField(
                                              controller: _phoneController,
                                              labelText: 'Phone Number',
                                              hintText:
                                                  'Enter 10-digit mobile number',
                                              icon: Icons.phone_outlined,
                                              keyboardType: TextInputType.phone,
                                              maxLength: 10,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter your phone number';
                                                }
                                                if (!_isValidPhone(value)) {
                                                  return 'Please enter a valid 10-digit number';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 18),

                                            _buildTextField(
                                              controller: _emailController,
                                              labelText: 'Email',
                                              hintText: 'your.email@example.com',
                                              icon: Icons.email_outlined,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter your email';
                                                }
                                                // if (!_isValidKiitEmail(value)) {
                                                //   return 'Please use your KIIT email (@kiit.ac.in)';
                                                // }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 18),

                                            _buildDropdown(
                                              labelText: 'School',
                                              value: _selectedSchool,
                                              items: schoolOptions,
                                              onChanged: (val) => setState(() {
                                                _selectedSchool = val;
                                                _selectedBranch = null;
                                              }),
                                            ),
                                            const SizedBox(height: 18),

                                            _buildDropdown(
                                              labelText: 'Branch',
                                              value: _selectedBranch,
                                              items: _selectedSchool == null
                                                  ? []
                                                  : branchOptions[_selectedSchool]!,
                                              onChanged: (val) => setState(
                                                () => _selectedBranch = val,
                                              ),
                                            ),
                                            const SizedBox(height: 18),

                                            _buildDropdown(
                                              labelText: 'Semester',
                                              value: _selectedSemester,
                                              items: semesterOptions,
                                              onChanged: (val) => setState(
                                                () => _selectedSemester = val,
                                              ),
                                            ),
                                            const SizedBox(height: 18),

                                            _buildTextField(
                                              controller: _passwordController,
                                              labelText: 'Password',
                                              hintText:
                                                  'Create a strong password',
                                              icon: Icons.lock_outline,
                                              isPassword: true,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter a password';
                                                }
                                                if (value.length < 6) {
                                                  return 'Password must be at least 6 characters';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 18),

                                            _buildTextField(
                                              controller:
                                                  _confirmPasswordController,
                                              labelText: 'Confirm Password',
                                              hintText:
                                                  'Re-enter your password',
                                              icon: Icons.lock_outline,
                                              isPassword: true,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please confirm your password';
                                                }
                                                if (value !=
                                                    _passwordController.text) {
                                                  return 'Passwords do not match';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 32),

                                            SizedBox(
                                              width: double.infinity,
                                              height: 58,
                                              child: ElevatedButton(
                                                onPressed: _isLoading
                                                    ? null
                                                    : _signUp,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFF5e35b1,
                                                  ),
                                                  foregroundColor: Colors.white,
                                                  elevation: 8,
                                                  shadowColor: const Color(
                                                    0xFF5e35b1,
                                                  ).withAlpha(128),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                  ),
                                                  disabledBackgroundColor:
                                                      Colors.grey[300],
                                                ),
                                                child: _isLoading
                                                    ? const SizedBox(
                                                        height: 24,
                                                        width: 24,
                                                        child:
                                                            CircularProgressIndicator(
                                                              color:
                                                                  Colors.white,
                                                              strokeWidth: 2.5,
                                                            ),
                                                      )
                                                    : const Text(
                                                        "SIGN UP",
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          letterSpacing: 3,
                                                        ),
                                                      ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(230),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(26),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          "Already have an account?",
                                          style: TextStyle(
                                            color: Color(0xFF5e35b1),
                                            fontSize: 14,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () =>
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const LoginPage(),
                                                ),
                                              ),
                                          child: const Text(
                                            "Login",
                                            style: TextStyle(
                                              color: Color(0xFF5e35b1),
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationThickness: 2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.lightbulb_outline,
                                          size: 18,
                                          color: Colors.white.withAlpha(153),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Study Smart, Score Better',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white.withAlpha(153),
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
