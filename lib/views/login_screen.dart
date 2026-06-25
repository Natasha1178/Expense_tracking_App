import 'package:expense_tracking_app/constants.dart';
import 'package:expense_tracking_app/controllers/auth_controller.dart';
import 'package:expense_tracking_app/views/expense_page.dart';
import 'package:expense_tracking_app/views/signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _controller = Get.put(AuthController());
  bool _obscurePassword = true;

  // ✅ FIXED: per-field inline error strings
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ FIXED: validate before calling Firebase — clear errors first
  bool _validate() {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    bool valid = true;

    if (_emailController.text.trim().isEmpty) {
      setState(() => _emailError = 'Email is required');
      valid = false;
    } else if (!_emailController.text.trim().contains('@')) {
      setState(() => _emailError = 'Enter a valid email address');
      valid = false;
    }

    if (_passwordController.text.trim().isEmpty) {
      setState(() => _passwordError = 'Password is required');
      valid = false;
    } else if (_passwordController.text.trim().length < 6) {
      setState(() => _passwordError = 'Password must be at least 6 characters');
      valid = false;
    }

    return valid;
  }

  Future<void> _login() async {
    if (!_validate()) return;

    try {
      final success = await _controller.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (success && mounted) {
        Get.off(() => const ExpensePageUi());
      }
    } on FirebaseAuthException catch (e) {
      // ✅ FIXED: map Firebase error codes to human-readable messages
      setState(() {
        switch (e.code) {
          case 'user-not-found':
          case 'invalid-email':
            _emailError = 'No account found with this email';
            break;
          case 'wrong-password':
          case 'invalid-credential':
            _passwordError = 'Incorrect password. Please try again';
            break;
          case 'user-disabled':
            _emailError = 'This account has been disabled';
            break;
          case 'too-many-requests':
            _passwordError = 'Too many attempts. Try again later';
            break;
          default:
            _passwordError = e.message ?? 'Login failed. Please try again';
        }
      });
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Enter your email above to reset password');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset email sent to $email'),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _emailError =
          e.code == 'user-not-found' ? 'No account with this email' : e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome Back',
          style: headinglineText.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Email field ──────────────────────────────────────────────────
            Text('Email', style: headinglineText),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              // ✅ FIXED: clear error on type
              onChanged: (_) => setState(() => _emailError = null),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.email_outlined),
                labelText: 'Email',
                // ✅ FIXED: inline error below field, not just snackbar
                errorText: _emailError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Colors.redAccent, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Password field ────────────────────────────────────────────────
            Text('Password', style: headinglineText),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              onChanged: (_) => setState(() => _passwordError = null),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline),
                labelText: 'Password',
                errorText: _passwordError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Colors.redAccent, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                // ✅ FIXED: working show/hide password toggle
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),

            // ✅ NEW: Forgot password link
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _sendPasswordReset,
                child: Text(
                  'Forgot password?',
                  style: subHeadingText.copyWith(
                      color: Colors.redAccent, fontSize: 14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Login button with loading spinner ────────────────────────────
            // ✅ FIXED: button shows spinner while loading, can't be double-tapped
            Obx(
              () => SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _controller.loading.value ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    disabledBackgroundColor:
                        Colors.redAccent.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _controller.loading.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Login',
                          style: headinglineText.copyWith(
                              fontSize: 20, color: Colors.white),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Sign up link ─────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account? ",
                  style: subHeadingText.copyWith(fontSize: 15),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                  child: Text(
                    'Sign Up',
                    style: subHeadingText.copyWith(
                      color: Colors.redAccent,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}