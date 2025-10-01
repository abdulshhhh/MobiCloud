import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'theme.dart';
import 'ui_components.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.verticalGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.spacing64),
                    
                    // App logo and welcome section
                    GlassCard(
                      padding: const EdgeInsets.all(AppTheme.spacing32),
                      child: Column(
                        children: [
                          // Animated logo
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: AppTheme.cardGradient,
                              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 2,
                              ),
                              boxShadow: AppTheme.cardShadow,
                            ),
                            child: const BouncingIcon(
                              icon: Icons.cloud,
                              size: 40,
                              color: Colors.white,
                            ),
                          ).animate()
                            .scale(duration: 600.ms, curve: Curves.elasticOut)
                            .then()
                            .shimmer(duration: 2.seconds),
                          
                          const SizedBox(height: AppTheme.spacing24),
                          
                          // Welcome text
                          Text(
                            'Welcome to mobiCloud',
                            style: AppTheme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ).animate()
                            .fadeIn(duration: 800.ms, delay: 300.ms)
                            .slideY(begin: 0.3, curve: Curves.easeOut),
                          
                          const SizedBox(height: AppTheme.spacing8),
                          
                          Text(
                            'Sign in to continue your cloud journey',
                            textAlign: TextAlign.center,
                            style: AppTheme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ).animate()
                            .fadeIn(duration: 800.ms, delay: 500.ms)
                            .slideY(begin: 0.3, curve: Curves.easeOut),
                        ],
                      ),
                    ).animate()
                      .slideY(duration: 600.ms, begin: 0.5, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms),
                    
                    const SizedBox(height: AppTheme.spacing40),
                    
                    // Login form
                    GlassCard(
                      padding: const EdgeInsets.all(AppTheme.spacing24),
                      child: Column(
                        children: [
                          // Email field
                          AnimatedTextField(
                            labelText: 'Email Address',
                            prefixIcon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                            controller: _emailController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ).animate()
                            .slideX(duration: 400.ms, delay: 800.ms, begin: 0.3)
                            .fadeIn(duration: 400.ms, delay: 800.ms),
                          
                          const SizedBox(height: AppTheme.spacing20),
                          
                          // Password field
                          AnimatedTextField(
                            labelText: 'Password',
                            prefixIcon: Icons.lock,
                            obscureText: true,
                            controller: _passwordController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ).animate()
                            .slideX(duration: 400.ms, delay: 1000.ms, begin: 0.3)
                            .fadeIn(duration: 400.ms, delay: 1000.ms),
                          
                          const SizedBox(height: AppTheme.spacing32),
                          
                          // Sign in button
                          AnimatedButton(
                            text: 'Sign In',
                            icon: Icons.arrow_forward,
                            width: double.infinity,
                            height: 56,
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/dashboard');
                            },
                          ).animate()
                            .scale(duration: 400.ms, delay: 1200.ms, begin: const Offset(0.8, 0.8))
                            .fadeIn(duration: 400.ms, delay: 1200.ms),
                          
                          const SizedBox(height: AppTheme.spacing20),
                          
                          // Forgot password
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Forgot password functionality coming soon!'),
                                  backgroundColor: AppTheme.accentPurple,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Forgot Password?',
                              style: AppTheme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ).animate()
                            .fadeIn(duration: 400.ms, delay: 1400.ms),
                        ],
                      ),
                    ).animate()
                      .slideY(duration: 600.ms, delay: 200.ms, begin: 0.5, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms, delay: 200.ms),
                    
                    const SizedBox(height: AppTheme.spacing40),
                    
                    // Sign up section
                    GlassCard(
                      padding: const EdgeInsets.all(AppTheme.spacing20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: AppTheme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Sign up functionality coming soon!'),
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Sign Up',
                              style: AppTheme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ).animate()
                              .shimmer(duration: 2.seconds, delay: 2.seconds),
                          ),
                        ],
                      ),
                    ).animate()
                      .slideY(duration: 600.ms, delay: 400.ms, begin: 0.5, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms, delay: 400.ms),
                    
                    const SizedBox(height: AppTheme.spacing20),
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