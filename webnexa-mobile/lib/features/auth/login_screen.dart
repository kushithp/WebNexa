import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webnexa-mobile/core/router/app_router.dart';
import 'package:webnexa-mobile/core/supabase/supabase_config.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes
    final authState = ref.watch(supa.authStateChanges);

    return Scaffold(
      body: Center(
        child: authState.when(
          data: (session) {
            // User is already logged in - redirect to dashboard
            if (session != null) {
              // Navigate after a brief delay
              Future.delayed(const Duration(seconds: 1), () {
                // Go to home/dashboard
                Navigator.of(context).pushReplacementNamed('/');
              });
            }
            return _buildUnauthenticatedUI(context);
          },
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => _buildErrorUI(context, error),
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedUI(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.business,
                size: 80,
                color: Color(0xFF101D36),
              ),
              const SizedBox(height: 24),
              const Text(
                'WebNexa Manager',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF101D36),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sign in to manage your businesses',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 32),
              _buildTextField(
                label: 'Email',
                hint: 'enter your email',
                icon: Icons.email,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Password',
                hint: 'enter your password',
                icon: Icons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  // Get email and password from text fields
                  // TODO: Implement actual form field retrieval
                  final email = '';
                  final password = '';

                  // Sign in with Supabase
                  final response = await supa.auth.signInWithPassword(
                    email: email,
                    password: password,
                  );

                  if (response.user != null) {
                    // Sign in successful - navigate to dashboard
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/');
                    }
                  } else {
                    // Show error
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Invalid email or password'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: const Color(0xFF101D36),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Sign In'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // TODO: Implement forgot password
                },
                child: const Text('Forgot password?'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorUI(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          const Text('Authentication Error'),
          const SizedBox(height: 8),
          Text(error.toString()),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Retry initialization
              // Navigator.of(context).pop();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }
}