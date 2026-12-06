import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../services/login_service.dart';

/// Displays the workshop sign-in and signup form.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

// Tracks form input, loading, and error messages.
class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _loginService = LoginService();
  bool _isLoading = false;
  bool _isSigningUp = false;
  String? _error;

  // Validates input and calls the selected workshop account operation.
  Future<void> _submit({required bool signUp}) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    if (signUp &&
        (email.length > 320 ||
            !RegExp(r'^[^\s@/]+@[^\s@/]+\.[^\s@/]+$').hasMatch(email))) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }

    setState(() {
      _isLoading = true;
      _isSigningUp = signUp;
      _error = null;
    });
    var signedIn = false;
    String? errorMessage;
    try {
      signedIn = signUp
          ? await _loginService.signUp(email, password)
          : await _loginService.signIn(email, password);
      if (!signedIn) {
        errorMessage = signUp
            ? 'An account with this email already exists.'
            : 'Invalid email or password.';
      }
    } on FirebaseException catch (error) {
      errorMessage = '${signUp ? 'Signup' : 'Login'} failed (${error.code}): '
          '${error.message ?? 'Check your Firebase configuration.'}';
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      errorMessage = 'Unexpected error. Check the app logs.';
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _error = errorMessage;
    });
    if (signedIn) widget.onSignIn();
  }

  // Releases the text controllers when the screen is removed.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Builds the form and displays the current loading or error state.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.school_rounded, size: 52),
                    const SizedBox(height: 12),
                    Text(
                      'AI Student Assistant',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      obscureText: true,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed:
                          _isLoading ? null : () => _submit(signUp: false),
                      child: _isLoading && !_isSigningUp
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed:
                          _isLoading ? null : () => _submit(signUp: true),
                      child: _isLoading && _isSigningUp
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create account'),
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
}
