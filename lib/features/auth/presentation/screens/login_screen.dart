import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/auth/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isRegisterMode = false;
  bool _isOtpMode = false;
  bool _isLoading = false;
  bool _otpSent = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _otpError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailPasswordLogin() async {
    _clearErrors();

    // Validate inputs
    bool hasErrors = false;
    if (_emailController.text.trim().isEmpty) {
      _setFieldError('email', 'Email is required');
      hasErrors = true;
    } else if (!_isValidEmail(_emailController.text.trim())) {
      _setFieldError('email', 'Please enter a valid email address');
      hasErrors = true;
    }

    if (_passwordController.text.isEmpty) {
      _setFieldError('password', 'Password is required');
      hasErrors = true;
    }

    if (hasErrors) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signInWithPassword(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (mounted) context.go('/dashboard');
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    _clearErrors();

    // Validate inputs
    bool hasErrors = false;
    if (_emailController.text.trim().isEmpty) {
      _setFieldError('email', 'Email is required');
      hasErrors = true;
    } else if (!_isValidEmail(_emailController.text.trim())) {
      _setFieldError('email', 'Please enter a valid email address');
      hasErrors = true;
    }

    if (_passwordController.text.isEmpty) {
      _setFieldError('password', 'Password is required');
      hasErrors = true;
    } else if (_passwordController.text.length < 6) {
      _setFieldError('password', 'Password must be at least 6 characters');
      hasErrors = true;
    }

    if (_confirmPasswordController.text.isEmpty) {
      _setFieldError('confirmPassword', 'Please confirm your password');
      hasErrors = true;
    } else if (_passwordController.text != _confirmPasswordController.text) {
      _setFieldError('confirmPassword', 'Passwords do not match');
      hasErrors = true;
    }

    if (hasErrors) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signUpWithPassword(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created! Please check your email to verify.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
        // Let the router handle the redirect based on business profile existence
        context.go('/dashboard');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSendOtp() async {
    _clearErrors();

    if (_emailController.text.trim().isEmpty) {
      _setFieldError('email', 'Email is required');
      return;
    }

    if (!_isValidEmail(_emailController.text.trim())) {
      _setFieldError('email', 'Please enter a valid email address');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).sendOtp(_emailController.text.trim());
      setState(() => _otpSent = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP sent to your email'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    _clearErrors();

    if (_otpController.text.trim().isEmpty) {
      _setFieldError('otp', 'Please enter the OTP code');
      return;
    }

    if (_otpController.text.trim().length < 6) {
      _setFieldError('otp', 'OTP must be 6 digits');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).verifyOtp(
            _emailController.text.trim(),
            _otpController.text.trim(),
          );
      if (mounted) context.go('/dashboard');
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearErrors() {
    setState(() {
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _otpError = null;
    });
  }

  void _showError(String message) {
    if (!mounted) return;

    // Try to provide more user-friendly error messages
    String friendlyMessage = _getFriendlyErrorMessage(message);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(friendlyMessage),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  String _getFriendlyErrorMessage(String error) {
    String lowerError = error.toLowerCase();

    if (lowerError.contains('invalid login credentials') ||
        lowerError.contains('email not confirmed')) {
      return 'Invalid email or password. Please check your credentials and try again.';
    }

    if (lowerError.contains('user already registered')) {
      return 'An account with this email already exists. Try signing in instead.';
    }

    if (lowerError.contains('password should be at least')) {
      return 'Password must be at least 6 characters long.';
    }

    if (lowerError.contains('invalid email')) {
      return 'Please enter a valid email address.';
    }

    if (lowerError.contains('network') || lowerError.contains('connection')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }

    if (lowerError.contains('otp') && lowerError.contains('invalid')) {
      return 'Invalid OTP code. Please check the code and try again.';
    }

    if (lowerError.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment before trying again.';
    }

    // Return original message if no friendly version found
    return error;
  }

  void _setFieldError(String field, String message) {
    setState(() {
      switch (field) {
        case 'email':
          _emailError = message;
          break;
        case 'password':
          _passwordError = message;
          break;
        case 'confirmPassword':
          _confirmPasswordError = message;
          break;
        case 'otp':
          _otpError = message;
          break;
      }
    });
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('assets/icons/groovevie.png', height: 64, width: 64),
                const SizedBox(height: 16),
                const Text(
                  'Groovevie Business',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isRegisterMode ? 'Create your account' : 'Manage your restaurant',
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Ionicons.mail_outline),
                    errorText: _emailError,
                    border: const OutlineInputBorder(),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_emailError != null) {
                      setState(() => _emailError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                if (!_isOtpMode) ...[
                  TextField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Ionicons.lock_closed_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Ionicons.eye_off_outline : Ionicons.eye_outline,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      errorText: _passwordError,
                      border: const OutlineInputBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                    obscureText: _obscurePassword,
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_isRegisterMode) ...[
                    TextField(
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: const Icon(Ionicons.lock_closed_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Ionicons.eye_off_outline : Ionicons.eye_outline,
                          ),
                          onPressed: () {
                            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                          },
                        ),
                        errorText: _confirmPasswordError,
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 2),
                        ),
                      ),
                      obscureText: _obscureConfirmPassword,
                      onChanged: (_) {
                        if (_confirmPasswordError != null) {
                          setState(() => _confirmPasswordError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Password must be at least 6 characters',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                  ] else
                    const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : (_isRegisterMode ? _handleRegister : _handleEmailPasswordLogin),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isRegisterMode ? 'Create Account' : 'Sign In'),
                  ),
                ] else ...[
                  if (_otpSent) ...[
                    TextField(
                      controller: _otpController,
                      decoration: InputDecoration(
                        labelText: 'OTP Code',
                        prefixIcon: const Icon(Ionicons.key_outline),
                        errorText: _otpError,
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 2),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        if (_otpError != null) {
                          setState(() => _otpError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleVerifyOtp,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Verify OTP'),
                    ),
                  ] else ...[
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleSendOtp,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Send OTP'),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                if (!_isOtpMode) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isRegisterMode
                            ? 'Already have an account?'
                            : 'Don\'t have an account?',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isRegisterMode = !_isRegisterMode;
                            _confirmPasswordController.clear();
                            _clearErrors();
                          });
                        },
                        child: Text(_isRegisterMode ? 'Sign In' : 'Register'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isOtpMode = !_isOtpMode;
                      _otpSent = false;
                      _otpController.clear();
                      _isRegisterMode = false;
                      _clearErrors();
                    });
                  },
                  child: Text(_isOtpMode
                      ? 'Sign in with password'
                      : 'Sign in with OTP'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
