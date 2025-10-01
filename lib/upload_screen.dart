import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'theme.dart';
import 'ui_components.dart';
import 'services/media_upload_service.dart';
import 'models/file_model.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final MediaUploadService _uploadService = MediaUploadService();
  final Map<String, UploadProgress> _activeUploads = {};
  
  @override
  void initState() {
    super.initState();
    _uploadService.addProgressListener(_onUploadProgress);
  }

  @override
  void dispose() {
    _uploadService.removeProgressListener(_onUploadProgress);
    super.dispose();
  }

  void _onUploadProgress(UploadProgress progress) {
    setState(() {
      _activeUploads[progress.fileId] = progress;
      
      // Remove completed uploads after a delay
      if (progress.isCompleted) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _activeUploads.remove(progress.fileId);
            });
          }
        });
      }
    });

    // Show success message when upload completes
    if (progress.isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${progress.fileName} uploaded successfully!'),
              ),
            ],
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
        ),
      );
    } else if (progress.isFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Failed to upload ${progress.fileName}'),
              ),
            ],
          ),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
        ),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      // Show selection dialog
      final result = await showDialog<String>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Media Type',
                  style: AppTheme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: AppTheme.spacing24),
                
                _buildMediaOption(
                  icon: Icons.photo_library,
                  title: 'Photos',
                  subtitle: 'Select images from gallery',
                  onTap: () => Navigator.pop(context, 'images'),
                ),
                
                const SizedBox(height: AppTheme.spacing12),
                
                _buildMediaOption(
                  icon: Icons.videocam,
                  title: 'Videos',
                  subtitle: 'Select videos from gallery',
                  onTap: () => Navigator.pop(context, 'videos'),
                ),
                
                const SizedBox(height: AppTheme.spacing12),
                
                _buildMediaOption(
                  icon: Icons.camera_alt,
                  title: 'Camera',
                  subtitle: 'Take photo or video',
                  onTap: () => Navigator.pop(context, 'camera'),
                ),
                
                const SizedBox(height: AppTheme.spacing12),
                
                _buildMediaOption(
                  icon: Icons.folder,
                  title: 'Other Files',
                  subtitle: 'Select any file type',
                  onTap: () => Navigator.pop(context, 'files'),
                ),
              ],
            ),
          ),
        ),
      );

      if (result == null) return;

      switch (result) {
        case 'images':
          await _uploadService.pickMultipleImages();
          break;
        case 'videos':
          await _uploadService.pickVideoFromGallery();
          break;
        case 'camera':
          await _showCameraOptions();
          break;
        case 'files':
          await _uploadService.pickMultipleFiles();
          break;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting files: ${e.toString()}'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _showCameraOptions() async {
    final result = await showDialog<ImageSource>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Camera Options',
                style: AppTheme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: AppTheme.spacing24),
              
              _buildMediaOption(
                icon: Icons.camera_alt,
                title: 'Take Photo',
                subtitle: 'Capture with camera',
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              
              const SizedBox(height: AppTheme.spacing12),
              
              _buildMediaOption(
                icon: Icons.photo_library,
                title: 'Choose from Gallery',
                subtitle: 'Select existing photo',
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (result != null) {
      await _uploadService.pickImageFromGallery(source: result);
    }
  }

  Widget _buildMediaOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.spacing16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Icon(
                icon,
                color: AppTheme.accent,
                size: 24,
              ),
            ),
            
            const SizedBox(width: AppTheme.spacing16),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.5),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasActiveUploads = _activeUploads.isNotEmpty;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Upload Files',
          style: AppTheme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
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
                children: [
                  const SizedBox(height: AppTheme.spacing32),
                  
                  // Main upload card
                  GlassCard(
                    padding: const EdgeInsets.all(AppTheme.spacing32),
                    child: Column(
                      children: [
                        // Animated upload icon
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            ),
                            borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6366F1).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: hasActiveUploads
                              ? _buildUploadProgress()
                              : const BouncingIcon(
                                  icon: Icons.cloud_upload,
                                  size: 60,
                                  color: Colors.white,
                                ),
                        ).animate()
                          .scale(duration: 800.ms, curve: Curves.elasticOut)
                          .then()
                          .shimmer(duration: 2.seconds),
                        
                        const SizedBox(height: AppTheme.spacing32),
                        
                        // Title
                        Text(
                          hasActiveUploads ? 'Uploading Files...' : 'Upload Your Files',
                          style: AppTheme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate()
                          .fadeIn(duration: 600.ms, delay: 300.ms)
                          .slideY(begin: 0.3, curve: Curves.easeOut),
                        
                        const SizedBox(height: AppTheme.spacing16),
                        
                        // Description
                        Text(
                          hasActiveUploads 
                              ? 'Your files are being uploaded to secure cloud storage'
                              : 'Select images, videos, or any file type to upload to your secure cloud storage',
                          textAlign: TextAlign.center,
                          style: AppTheme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ).animate()
                          .fadeIn(duration: 600.ms, delay: 500.ms)
                          .slideY(begin: 0.3, curve: Curves.easeOut),
                      ],
                    ),
                  ).animate()
                    .slideY(duration: 600.ms, begin: 0.3, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms),
                  
                  const SizedBox(height: AppTheme.spacing32),
                  
                  // Active uploads section
                  if (hasActiveUploads) ...[
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Progress',
                            style: AppTheme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacing16),
                          
                          ..._activeUploads.values.map((progress) => 
                            _buildUploadItem(progress)).toList(),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacing32),
                  ],
                  
                  // Upload options
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Options',
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacing20),
                        
                        // Upload button
                        AnimatedButton(
                          text: 'Choose Files',
                          icon: Icons.upload_file,
                          width: double.infinity,
                          height: 56,
                          isLoading: false,
                          onPressed: _pickFromGallery,
                        ),
                        
                        const SizedBox(height: AppTheme.spacing16),
                        
                        // Quick access buttons
                        Row(
                          children: [
                            Expanded(
                              child: _buildQuickButton(
                                icon: Icons.photo_camera,
                                label: 'Camera',
                                onTap: () => _showCameraOptions(),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: _buildQuickButton(
                                icon: Icons.photo_library,
                                label: 'Gallery',
                                onTap: () => _uploadService.pickMultipleImages(),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: _buildQuickButton(
                                icon: Icons.folder,
                                label: 'Files',
                                onTap: () => _uploadService.pickMultipleFiles(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate()
                    .slideY(duration: 600.ms, delay: 200.ms, begin: 0.3, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms, delay: 200.ms),
                  
                  const SizedBox(height: AppTheme.spacing32),
                  
                  // Supported formats
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Supported Formats',
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacing16),
                        
                        Wrap(
                          spacing: AppTheme.spacing8,
                          runSpacing: AppTheme.spacing8,
                          children: [
                            _buildFormatChip('Images', 'JPG, PNG, GIF, WEBP'),
                            _buildFormatChip('Videos', 'MP4, MOV, AVI, MKV'),
                            _buildFormatChip('Documents', 'PDF, DOC, XLSX, TXT'),
                            _buildFormatChip('Archives', 'ZIP, RAR, 7Z'),
                          ],
                        ),
                        
                        const SizedBox(height: AppTheme.spacing16),
                        
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.white.withOpacity(0.6),
                            ),
                            const SizedBox(width: AppTheme.spacing8),
                            Expanded(
                              child: Text(
                                'Maximum file size: 100MB per file',
                                style: AppTheme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate()
                    .slideY(duration: 600.ms, delay: 400.ms, begin: 0.3, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms, delay: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadProgress() {
    if (_activeUploads.isEmpty) return const SizedBox();
    
    final progress = _activeUploads.values.first;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            value: progress.progress,
            strokeWidth: 6,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            backgroundColor: Colors.white.withOpacity(0.3),
          ),
        ),
        Text(
          '${progress.progressPercentage}%',
          style: AppTheme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadItem(UploadProgress progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      padding: const EdgeInsets.all(AppTheme.spacing12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                progress.isCompleted 
                    ? Icons.check_circle 
                    : progress.isFailed 
                        ? Icons.error 
                        : Icons.upload_file,
                color: progress.isCompleted 
                    ? AppTheme.success 
                    : progress.isFailed 
                        ? AppTheme.error 
                        : AppTheme.accent,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spacing12),
              Expanded(
                child: Text(
                  progress.fileName,
                  style: AppTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${progress.progressPercentage}%',
                style: AppTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          if (!progress.isCompleted && !progress.isFailed) ...[
            const SizedBox(height: AppTheme.spacing8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              child: LinearProgressIndicator(
                value: progress.progress,
                backgroundColor: Colors.white.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accent),
                minHeight: 4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppTheme.spacing12,
          horizontal: AppTheme.spacing8,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white.withOpacity(0.8),
              size: 24,
            ),
            const SizedBox(height: AppTheme.spacing4),
            Text(
              label,
              style: AppTheme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatChip(String category, String formats) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing12,
        vertical: AppTheme.spacing8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            category,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTheme.spacing2),
          Text(
            formats,
            style: AppTheme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}