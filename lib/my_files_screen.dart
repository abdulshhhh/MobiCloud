import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'models/file_model.dart';
import 'services/firebase_service.dart';
import 'theme.dart';
import 'ui_components.dart';

class MyFilesScreen extends StatefulWidget {
  const MyFilesScreen({super.key});

  @override
  State<MyFilesScreen> createState() => _MyFilesScreenState();
}

class _MyFilesScreenState extends State<MyFilesScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Files',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.verticalGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Search and filter section
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  children: [
                    // Search bar
                    AnimatedTextField(
                      labelText: 'Search files...',
                      prefixIcon: Icons.search,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ).animate()
                      .slideY(duration: 600.ms, begin: -0.3, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms),
                    
                    const SizedBox(height: AppTheme.spacing16),
                    
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All'),
                          _buildFilterChip('Images'),
                          _buildFilterChip('Videos'),
                          _buildFilterChip('Documents'),
                        ],
                      ),
                    ).animate()
                      .slideX(duration: 600.ms, delay: 200.ms, begin: -0.3, curve: Curves.easeOut)
                      .fadeIn(duration: 600.ms, delay: 200.ms),
                  ],
                ),
              ),
              
              // Files list with real-time data
              Expanded(
                child: StreamBuilder<List<FileModel>>(
                  stream: _firebaseService.getUserFilesStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildLoadingState();
                    }
                    
                    if (snapshot.hasError) {
                      return _buildErrorState(snapshot.error.toString());
                    }
                    
                    final files = snapshot.data ?? [];
                    final filteredFiles = _filterFiles(files);
                    
                    if (filteredFiles.isEmpty) {
                      return _buildEmptyState();
                    }
                    
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
                      itemCount: filteredFiles.length,
                      itemBuilder: (context, index) {
                        return _buildFileItem(filteredFiles[index], index);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/upload');
        },
        backgroundColor: AppTheme.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Upload',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ).animate()
        .scale(duration: 800.ms, delay: 800.ms, curve: Curves.elasticOut)
        .fadeIn(duration: 600.ms, delay: 800.ms),
    );
  }

  List<FileModel> _filterFiles(List<FileModel> files) {
    return files.where((file) {
      final matchesSearch = file.originalName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedFilter == 'All' || 
          (_selectedFilter == 'Images' && file.isImage) ||
          (_selectedFilter == 'Videos' && file.isVideo) ||
          (_selectedFilter == 'Documents' && file.isDocument);
      return matchesSearch && matchesFilter;
    }).toList();
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = _selectedFilter == filter;
    
    return Padding(
      padding: const EdgeInsets.only(right: AppTheme.spacing8),
      child: FilterChip(
        label: Text(filter),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = filter;
          });
        },
        backgroundColor: Colors.white.withOpacity(0.1),
        selectedColor: AppTheme.accent.withOpacity(0.8),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.8),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected ? AppTheme.accent : Colors.white.withOpacity(0.3),
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: AppTheme.spacing16),
          Text(
            'Loading your files...',
            style: AppTheme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.white.withOpacity(0.7),
          ),
          const SizedBox(height: AppTheme.spacing16),
          Text(
            'Error loading files',
            style: AppTheme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppTheme.spacing24),
          AnimatedButton(
            text: 'Retry',
            icon: Icons.refresh,
            onPressed: () {
              setState(() {}); // Trigger rebuild
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFileItem(FileModel file, int index) {
    final IconData fileIcon = _getFileIcon(file);
    final Color fileColor = _getFileColor(file);
    
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppTheme.spacing12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: fileColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: fileColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            fileIcon,
            color: fileColor,
            size: 24,
          ),
        ),
        title: Text(
          file.originalName,
          style: AppTheme.textTheme.bodyLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppTheme.spacing4),
            Text(
              '${file.formattedSize} • ${_formatDate(file.uploadDate)}',
              style: AppTheme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: Colors.white.withOpacity(0.7),
          ),
          color: const Color(0xFF1F2937),
          onSelected: (value) {
            _handleFileAction(value, file);
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'download',
              child: Row(
                children: [
                  Icon(Icons.download, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text('Download', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text('Share', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text('Rename', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 12),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          _showFilePreview(file);
        },
      ),
    ).animate()
      .slideX(
        duration: 600.ms,
        delay: (index * 100).ms,
        begin: 0.3,
        curve: Curves.easeOut,
      )
      .fadeIn(
        duration: 600.ms,
        delay: (index * 100).ms,
      );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.folder_open,
              size: 60,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: AppTheme.spacing24),
          
          Text(
            _searchQuery.isNotEmpty ? 'No files found' : 'No files yet',
            style: AppTheme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: AppTheme.spacing12),
          
          Text(
            _searchQuery.isNotEmpty
                ? 'Try adjusting your search or filters'
                : 'Upload your first file to get started',
            textAlign: TextAlign.center,
            style: AppTheme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          
          if (_searchQuery.isEmpty) ...[
            const SizedBox(height: AppTheme.spacing32),
            AnimatedButton(
              text: 'Upload Files',
              icon: Icons.cloud_upload,
              onPressed: () {
                Navigator.pushNamed(context, '/upload');
              },
            ),
          ],
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .scale(duration: 800.ms, curve: Curves.easeOut);
  }

  void _handleFileAction(String action, FileModel file) async {
    switch (action) {
      case 'download':
        // TODO: Implement actual download
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloading ${file.originalName}...'),
            backgroundColor: AppTheme.success,
          ),
        );
        break;
      case 'share':
        // TODO: Implement share functionality
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sharing ${file.originalName}...'),
            backgroundColor: AppTheme.info,
          ),
        );
        break;
      case 'rename':
        await _showRenameDialog(file);
        break;
      case 'delete':
        await _showDeleteDialog(file);
        break;
    }
  }

  Future<void> _showRenameDialog(FileModel file) async {
    final controller = TextEditingController(text: file.originalName);
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Rename File', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter new name',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppTheme.accent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Rename', style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != file.originalName) {
      final success = await _firebaseService.renameFile(file, result);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File renamed to $result'),
            backgroundColor: AppTheme.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to rename file'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _showDeleteDialog(FileModel file) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Delete File', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${file.originalName}"? This action cannot be undone.',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await _firebaseService.deleteFile(file);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${file.originalName} deleted'),
            backgroundColor: AppTheme.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete file'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showFilePreview(FileModel file) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getFileColor(file).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                    child: Icon(_getFileIcon(file), color: _getFileColor(file), size: 24),
                  ),
                  const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.originalName,
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${file.formattedSize} • ${file.mimeType}',
                          style: AppTheme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              const SizedBox(height: AppTheme.spacing24),
              
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: file.isImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        child: Image.network(
                          file.downloadUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildPreviewPlaceholder(file),
                        ),
                      )
                    : _buildPreviewPlaceholder(file),
              ),
              
              const SizedBox(height: AppTheme.spacing24),
              
              Row(
                children: [
                  Expanded(
                    child: AnimatedButton(
                      text: 'Download',
                      icon: Icons.download,
                      onPressed: () {
                        Navigator.pop(context);
                        _handleFileAction('download', file);
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing12),
                  Expanded(
                    child: AnimatedButton(
                      text: 'Share',
                      icon: Icons.share,
                      backgroundColor: AppTheme.info,
                      onPressed: () {
                        Navigator.pop(context);
                        _handleFileAction('share', file);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewPlaceholder(FileModel file) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _getFileIcon(file),
          size: 64,
          color: _getFileColor(file),
        ),
        const SizedBox(height: AppTheme.spacing16),
        Text(
          file.isImage ? 'Image preview' : 'Preview not available',
          style: AppTheme.textTheme.bodyLarge?.copyWith(
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  // Helper methods for file display
  IconData _getFileIcon(FileModel file) {
    if (file.isImage) return Icons.image;
    if (file.isVideo) return Icons.video_file;
    
    switch (file.extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.archive;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileColor(FileModel file) {
    if (file.isImage) return const Color(0xFF3B82F6);
    if (file.isVideo) return const Color(0xFF8B5CF6);
    
    switch (file.extension) {
      case 'pdf':
        return const Color(0xFFEF4444);
      case 'doc':
      case 'docx':
        return const Color(0xFF2563EB);
      case 'xls':
      case 'xlsx':
        return const Color(0xFF10B981);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFF97316);
      case 'zip':
      case 'rar':
      case '7z':
        return const Color(0xFF6B7280);
      case 'txt':
        return const Color(0xFF64748B);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}