import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import 'signup_page.dart';
import 'home_page.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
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
    // return email.trim().toLowerCase().endsWith('@kiit.ac.in');
    // Allowing all emails instead of just KIIT emails
    return email.trim().isNotEmpty;
  }

  void _showForgotPasswordSheet() {
    final emailReqController = TextEditingController();
    bool isRequesting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Forgot Password?",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Enter your email to receive a code.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: emailReqController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email",
                    labelStyle: const TextStyle(
                      color: Color(0xFF5e35b1),
                      fontWeight: FontWeight.w600,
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
                        Icons.email_outlined,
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
                      borderSide: const BorderSide(
                        color: Color(0xFFe1bee7),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF5e35b1),
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5e35b1),
                      elevation: 8,
                      shadowColor: const Color(0xFF5e35b1).withAlpha(128),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: isRequesting
                        ? null
                        : () async {
                            if (!_isValidKiitEmail(emailReqController.text)) {
                              _showCustomSnackBar(
                                "Please enter a valid email",
                                isError: true,
                              );
                              return;
                            }
                            if (context.mounted)
                              setSheetState(() => isRequesting = true);
                            try {
                              await context
                                  .read<ApiService>()
                                  .requestPasswordResetOTP(
                                    emailReqController.text.trim(),
                                  );
                              if (sheetContext.mounted)
                                Navigator.pop(sheetContext);
                              _showOTPResetSheet(
                                emailReqController.text.trim(),
                              );
                            } catch (e) {
                              _showCustomSnackBar(e.toString(), isError: true);
                            } finally {
                              if (sheetContext.mounted)
                                setSheetState(() => isRequesting = false);
                            }
                          },
                    child: isRequesting
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "SEND CODE",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showOTPResetSheet(String email) {
    final otp1 = TextEditingController(),
        otp2 = TextEditingController(),
        otp3 = TextEditingController(),
        otp4 = TextEditingController();
    final f1 = FocusNode(),
        f2 = FocusNode(),
        f3 = FocusNode(),
        f4 = FocusNode();
    final newPassController = TextEditingController();
    bool isResetting = false;
    int secondsRemaining = 60;
    bool canResend = false;
    Timer? timer;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (sheetContext.mounted) {
              if (secondsRemaining > 0) {
                setSheetState(() => secondsRemaining--);
              } else {
                setSheetState(() => canResend = true);
                t.cancel();
              }
            } else {
              t.cancel();
            }
          });

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5e35b1), Color(0xFF7e57c2)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Verify OTP",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a237e),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sent to $email",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildOTPBox(otp1, f1, f2, null),
                      _buildOTPBox(otp2, f2, f3, f1),
                      _buildOTPBox(otp3, f3, f4, f2),
                      _buildOTPBox(otp4, f4, null, f3),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        canResend ? "Didn't receive code? " : "Resend in ",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      canResend
                          ? GestureDetector(
                              onTap: () async {
                                setSheetState(() {
                                  secondsRemaining = 60;
                                  canResend = false;
                                  timer = null;
                                });
                                try {
                                  await context
                                      .read<ApiService>()
                                      .requestPasswordResetOTP(email);
                                } catch (e) {
                                  _showCustomSnackBar(
                                    e.toString(),
                                    isError: true,
                                  );
                                }
                              },
                              child: const Text(
                                "Resend OTP",
                                style: TextStyle(
                                  color: Color(0xFF5e35b1),
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  decorationThickness: 2,
                                ),
                              ),
                            )
                          : Text(
                              "${secondsRemaining}s",
                              style: const TextStyle(
                                color: Color(0xFF5e35b1),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: newPassController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "New Password",
                      labelStyle: const TextStyle(
                        color: Color(0xFF5e35b1),
                        fontWeight: FontWeight.w600,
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
                          Icons.lock_outline,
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
                        borderSide: const BorderSide(
                          color: Color(0xFFe1bee7),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF5e35b1),
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5e35b1),
                        elevation: 8,
                        shadowColor: const Color(0xFF5e35b1).withAlpha(128),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: isResetting
                          ? null
                          : () async {
                              String fullOTP =
                                  otp1.text + otp2.text + otp3.text + otp4.text;
                              if (fullOTP.length != 4 ||
                                  newPassController.text.isEmpty) {
                                _showCustomSnackBar(
                                  "Complete all fields",
                                  isError: true,
                                );
                                return;
                              }
                              setSheetState(() => isResetting = true);
                              try {
                                await context
                                    .read<ApiService>()
                                    .resetPasswordWithOTP(
                                      email: email,
                                      otp: fullOTP,
                                      newPassword: newPassController.text
                                          .trim(),
                                    );
                                if (sheetContext.mounted)
                                  Navigator.pop(sheetContext);
                                _showCustomSnackBar(
                                  "Password updated! Please login.",
                                  isError: false,
                                );
                              } catch (e) {
                                _showCustomSnackBar(
                                  e.toString(),
                                  isError: true,
                                );
                              } finally {
                                if (sheetContext.mounted)
                                  setSheetState(() => isResetting = false);
                              }
                            },
                      child: isResetting
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              "RESET PASSWORD",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).then((_) => timer?.cancel());
  }

  Widget _buildOTPBox(
    TextEditingController ctrl,
    FocusNode curr,
    FocusNode? next,
    FocusNode? prev,
  ) {
    return SizedBox(
      width: 60,
      height: 70,
      child: TextFormField(
        controller: ctrl,
        focusNode: curr,
        onChanged: (val) {
          if (val.length == 1 && next != null)
            next.requestFocus();
          else if (val.isEmpty && prev != null)
            prev.requestFocus();
        },
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF5e35b1),
        ),
        decoration: InputDecoration(
          counterText: "",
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
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.loginUser(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      if (userProvider.state == UserState.success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      } else {
        _showCustomSnackBar(userProvider.errorMessage, isError: true);
      }
    } catch (e) {
      _showCustomSnackBar("Login failed.", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    print("DEBUG: Starting Google Sign-In...");
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId:
            '1044009284481-kosamf1krs08o2hs82kab2c5lglfd7a6.apps.googleusercontent.com',
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        print("DEBUG: Google User is NULL (User cancelled)");
        setState(() => _isLoading = false);
        return;
      }

      print("DEBUG: Google User authenticated: ${googleUser.email}");

      if (!googleUser.email.endsWith('@kiit.ac.in')) {
        print("DEBUG: Invalid email domain: ${googleUser.email}");
        _showCustomSnackBar(
          "Only @kiit.ac.in emails are allowed.",
          isError: true,
        );
        await googleSignIn.signOut();
        setState(() => _isLoading = false);
        return;
      }

      final String email = googleUser.email;
      final apiService = context.read<ApiService>();

      // Check if user exists
      print("DEBUG: Checking if user exists in DB...");
      final bool exists = await apiService.checkUserExists(email);
      print("DEBUG: User exists: $exists");

      if (!exists) {
        _showCustomSnackBar(
          "No account found with this Google email. Please sign up first.",
          isError: true,
        );
        await googleSignIn.signOut();
        setState(() => _isLoading = false);
        return;
      }

      print("DEBUG: Fetching Google Authentication tokens...");
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      print("DEBUG: ID Token received: ${idToken != null}");

      if (idToken == null) {
        throw Exception("Failed to get ID token from Google");
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      print("DEBUG: Calling userProvider.loginWithGoogle...");
      await userProvider.loginWithGoogle(idToken);

      if (!mounted) return;
      if (userProvider.state == UserState.success) {
        print("DEBUG: Login successful! Navigating to HomePage...");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      } else {
        print("DEBUG: UserProvider state is ERROR: ${userProvider.errorMessage}");
        _showCustomSnackBar(userProvider.errorMessage, isError: true);
      }
    } catch (e) {
      print("DEBUG: Google Sign-In CATCH Error: $e");
      _showCustomSnackBar("Google Sign-In failed. Please try again.",
          isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        print("DEBUG: Google Sign-In process FINISHED");
      }
    }
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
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
    _emailController.dispose();
    _passwordController.dispose();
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && _obscurePassword,
      keyboardType: isPassword
          ? TextInputType.text
          : TextInputType.emailAddress,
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
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF5e35b1),
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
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
      validator:
          validator ??
          (value) => value!.isEmpty ? 'This field is required' : null,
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
                                      'WELCOME BACK',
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
                                    'Login to Continue Learning',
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
                                            _buildTextField(
                                              controller: _emailController,
                                              labelText: 'Email',
                                              hintText: 'your.email@example.com',
                                              icon: Icons.email_outlined,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty)
                                                  return 'Please enter your email';
                                                // if (!_isValidKiitEmail(value))
                                                //   return 'Please use your KIIT email';
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 18),
                                            _buildTextField(
                                              controller: _passwordController,
                                              labelText: 'Password',
                                              hintText: 'Enter your password',
                                              icon: Icons.lock_outline,
                                              isPassword: true,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty)
                                                  return 'Please enter your password';
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 8),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                onPressed:
                                                    _showForgotPasswordSheet,
                                                child: const Text(
                                                  "Forgot Password?",
                                                  style: TextStyle(
                                                    color: Color(0xFF5e35b1),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            SizedBox(
                                              width: double.infinity,
                                              height: 58,
                                              child: ElevatedButton(
                                                onPressed: _isLoading
                                                    ? null
                                                    : _login,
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
                                                        "LOGIN",
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          letterSpacing: 3,
                                                        ),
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
                                            SizedBox(
                                              width: double.infinity,
                                              height: 56,
                                              child: OutlinedButton(
                                                onPressed: _isLoading ? null : _signInWithGoogle,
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
                                                    : FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        child: Row(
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
                                          "Don't have an account?",
                                          style: TextStyle(
                                            color: Color(0xFF5e35b1),
                                            fontSize: 14,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const SignUpPage(),
                                            ),
                                          ),
                                          child: const Text(
                                            "Sign Up",
                                            style: TextStyle(
                                              color: Color(0xFF1a237e),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationThickness: 2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
