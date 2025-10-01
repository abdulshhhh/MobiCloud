import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'theme.dart';
import 'ui_components.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Create fade animation
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));
    
    // Start the animation
    _animationController.forward();
    
    // Navigate to auth screen after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Animated background effects
              Positioned.fill(
                child: Stack(
                  children: [
                    // Floating particles effect
                    ...List.generate(6, (index) => 
                      Positioned(
                        left: (index * 60.0) + 20,
                        top: (index * 120.0) + 100,
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Colors.white24,
                            shape: BoxShape.circle,
                          ),
                        ).animate(onPlay: (controller) => controller.repeat())
                          .moveY(
                            duration: (2 + index * 0.5).seconds,
                            begin: 0,
                            end: -50,
                            curve: Curves.easeInOut,
                          )
                          .fadeIn(duration: 1.seconds)
                          .fadeOut(delay: 1.seconds, duration: 1.seconds),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Main content
              Expanded(
                flex: 7,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated logo container
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: AppTheme.cardGradient,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const BouncingIcon(
                          icon: Icons.cloud,
                          size: 60,
                          color: Colors.white,
                        ),
                      ).animate()
                        .scale(duration: 800.ms, curve: Curves.elasticOut)
                        .then(delay: 200.ms)
                        .shimmer(duration: 1.5.seconds, color: Colors.white24),
                      
                      const SizedBox(height: AppTheme.spacing40),
                      
                      // App name with staggered animation
                      ShimmerWidget(
                        child: Text(
                          'mobiCloud',
                          style: AppTheme.textTheme.headlineLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3.0,
                            shadows: [
                              const Shadow(
                                offset: Offset(2.0, 2.0),
                                blurRadius: 8.0,
                                color: Colors.black26,
                              ),
                            ],
                          ),
                        ).animate()
                          .slideY(duration: 600.ms, begin: 1, curve: Curves.easeOut)
                          .fadeIn(duration: 600.ms),
                      ),
                      
                      const SizedBox(height: AppTheme.spacing12),
                      
                      // Rocket emoji with bounce
                      const Text(
                        '🚀',
                        style: TextStyle(fontSize: 40),
                      ).animate()
                        .scale(duration: 500.ms, delay: 800.ms, curve: Curves.elasticOut)
                        .then()
                        .shake(duration: 500.ms),
                      
                      const SizedBox(height: AppTheme.spacing24),
                      
                      // Tagline with fade in
                      Text(
                        'Your Cloud, Your Way',
                        style: AppTheme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w400,
                        ),
                      ).animate()
                        .fadeIn(duration: 600.ms, delay: 1.2.seconds)
                        .slideY(begin: 0.3, curve: Curves.easeOut),
                    ],
                  ),
                ),
              ),
              
              // Animated progress indicator
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsing progress indicator
                    PulsingWidget(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 2),
                        ),
                        child: const CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacing20),
                    
                    // Loading text with typewriter effect
                    Text(
                      'Initializing your cloud experience...',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w300,
                      ),
                    ).animate()
                      .fadeIn(duration: 800.ms, delay: 1.5.seconds)
                      .then()
                      .shimmer(duration: 2.seconds, delay: 500.ms),
                  ],
                ),
              ),
              
              const SizedBox(height: AppTheme.spacing48),
            ],
          ),
        ),
      ),
    );
  }
}