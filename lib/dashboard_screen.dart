import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'theme.dart';
import 'ui_components.dart';
import 'widgets/firebase_test_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentHour = DateTime.now().hour;
    String greeting = currentHour < 12 
        ? 'Good Morning' 
        : currentHour < 17 
            ? 'Good Afternoon' 
            : 'Good Evening';

    return Scaffold(
      appBar: AppBar(
        title: ShimmerWidget(
          child: Text(
            'mobiCloud 🚀',
            style: AppTheme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryBlue, AppTheme.mediumBlue],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.verticalGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User greeting section
                  GlassCard(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacing32),
                    child: Row(
                      children: [
                        // User avatar
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.white,
                          ),
                        ).animate()
                          .scale(duration: 600.ms, curve: Curves.elasticOut)
                          .then()
                          .shimmer(duration: 2.seconds),
                        
                        const SizedBox(width: AppTheme.spacing16),
                        
                        // Greeting text
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$greeting! 👋',
                                style: AppTheme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ).animate()
                                .fadeIn(duration: 600.ms, delay: 200.ms)
                                .slideX(begin: 0.3, curve: Curves.easeOut),
                              
                              const SizedBox(height: AppTheme.spacing4),
                              
                              Text(
                                'Welcome back to your cloud',
                                style: AppTheme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ).animate()
                                .fadeIn(duration: 600.ms, delay: 400.ms)
                                .slideX(begin: 0.3, curve: Curves.easeOut),
                            ],
                          ),
                        ),
                        
                        // Notification icon
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white70,
                            size: 20,
                          ),
                        ).animate()
                          .scale(duration: 600.ms, delay: 600.ms, curve: Curves.elasticOut),
                      ],
                    ),
                  ).animate()
                    .slideY(duration: 600.ms, begin: 0.3, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms),
                  
                  // Main features title
                  Text(
                    'What would you like to do?',
                    style: AppTheme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ).animate()
                    .fadeIn(duration: 600.ms, delay: 800.ms)
                    .slideX(begin: 0.3, curve: Curves.easeOut),
                  
                  const SizedBox(height: AppTheme.spacing24),
                  
                  // Feature buttons with staggered animation
                  StaggeredList(
                    delay: const Duration(milliseconds: 150),
                    children: [
                      // Upload File Button
                      _buildEnhancedDashboardButton(
                        context: context,
                        title: 'Upload File',
                        subtitle: 'Add files to your cloud storage',
                        icon: Icons.cloud_upload,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/upload'),
                      ),
                      
                      const SizedBox(height: AppTheme.spacing20),
                      
                      // My Files Button
                      _buildEnhancedDashboardButton(
                        context: context,
                        title: 'My Files',
                        subtitle: 'Browse and manage your files',
                        icon: Icons.folder,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/myfiles'),
                      ),
                      
                      const SizedBox(height: AppTheme.spacing20),
                      
                      // Download File Button
                      _buildEnhancedDashboardButton(
                        context: context,
                        title: 'Download File',
                        subtitle: 'Get files from shared links',
                        icon: Icons.cloud_download,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/download'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: AppTheme.spacing40),
                  
                  // Quick stats section
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Stats',
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacing16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.cloud_queue,
                                label: 'Files',
                                value: '0',
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.storage,
                                label: 'Storage',
                                value: '0 MB',
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.share,
                                label: 'Shared',
                                value: '0',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate()
                    .slideY(duration: 600.ms, delay: 1.2.seconds, begin: 0.3, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms, delay: 1.2.seconds),
                  
                  const SizedBox(height: AppTheme.spacing24),
                  
                  // App info footer
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud,
                          color: Colors.white.withOpacity(0.6),
                          size: 16,
                        ),
                        const SizedBox(width: AppTheme.spacing8),
                        Text(
                          'Your Cloud, Your Way',
                          style: AppTheme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withOpacity(0.6),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ).animate()
                    .fadeIn(duration: 600.ms, delay: 1.5.seconds),
                  
                  // Firebase Connection Status
                  const SizedBox(height: AppTheme.spacing32),
                  const FirebaseTestWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedDashboardButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onPressed,
  }) {
    return GlassCard(
      onTap: onPressed,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 28,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(width: AppTheme.spacing16),
            
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing4),
                  Text(
                    subtitle,
                    style: AppTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            
            // Arrow icon
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.7),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.8),
          size: 24,
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          value,
          style: AppTheme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTheme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}