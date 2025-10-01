import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'theme.dart';
import 'ui_components.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  final List<DownloadItem> _downloads = [
    DownloadItem(
      fileName: 'Project_Report.pdf',
      fileSize: '2.4 MB',
      progress: 1.0,
      status: DownloadStatus.completed,
      downloadSpeed: '',
      icon: Icons.picture_as_pdf,
      color: const Color(0xFFEF4444),
    ),
    DownloadItem(
      fileName: 'Presentation.pptx',
      fileSize: '5.8 MB',
      progress: 0.75,
      status: DownloadStatus.downloading,
      downloadSpeed: '2.1 MB/s',
      icon: Icons.slideshow,
      color: const Color(0xFFF97316),
    ),
    DownloadItem(
      fileName: 'Budget_2024.xlsx',
      fileSize: '1.2 MB',
      progress: 0.0,
      status: DownloadStatus.paused,
      downloadSpeed: '',
      icon: Icons.table_chart,
      color: const Color(0xFF10B981),
    ),
    DownloadItem(
      fileName: 'Team_Photo.jpg',
      fileSize: '3.6 MB',
      progress: 0.45,
      status: DownloadStatus.downloading,
      downloadSpeed: '1.8 MB/s',
      icon: Icons.image,
      color: const Color(0xFF3B82F6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Downloads',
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
            icon: const Icon(Icons.download),
            onPressed: () {
              _showDownloadDialog();
            },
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
              // Download stats section
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          'Total Downloads',
                          '24',
                          Icons.download_rounded,
                          AppTheme.accent,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          'Downloaded',
                          '18.4 GB',
                          Icons.storage,
                          AppTheme.success,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          'Active',
                          '2',
                          Icons.downloading,
                          AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate()
                .slideY(duration: 600.ms, begin: -0.3, curve: Curves.easeOut)
                .fadeIn(duration: 600.ms),
              
              // Section headers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
                child: Row(
                  children: [
                    Text(
                      'Recent Downloads',
                      style: AppTheme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Clear All',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Downloads list
              Expanded(
                child: _downloads.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
                        itemCount: _downloads.length,
                        itemBuilder: (context, index) {
                          return _buildDownloadItem(_downloads[index], index);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showDownloadDialog();
        },
        backgroundColor: AppTheme.accent,
        icon: const Icon(Icons.add_to_drive, color: Colors.white),
        label: const Text(
          'New Download',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ).animate()
        .scale(duration: 800.ms, delay: 800.ms, curve: Curves.elasticOut)
        .fadeIn(duration: 600.ms, delay: 800.ms),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          value,
          style: AppTheme.textTheme.titleMedium?.copyWith(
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

  Widget _buildDownloadItem(DownloadItem download, int index) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: download.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                      color: download.color.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    download.icon,
                    color: download.color,
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: AppTheme.spacing16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        download.fileName,
                        style: AppTheme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing4),
                      Row(
                        children: [
                          Text(
                            download.fileSize,
                            style: AppTheme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          if (download.downloadSpeed.isNotEmpty) ...[
                            Text(
                              ' • ${download.downloadSpeed}',
                              style: AppTheme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                _buildActionButton(download),
              ],
            ),
            
            if (download.status != DownloadStatus.completed) ...[
              const SizedBox(height: AppTheme.spacing16),
              
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getStatusText(download.status),
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: _getStatusColor(download.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${(download.progress * 100).toInt()}%',
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: AppTheme.spacing8),
                  
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    child: LinearProgressIndicator(
                      value: download.progress,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getStatusColor(download.status),
                      ),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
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

  Widget _buildActionButton(DownloadItem download) {
    switch (download.status) {
      case DownloadStatus.downloading:
        return IconButton(
          icon: const Icon(Icons.pause_circle_filled, color: Colors.orange),
          onPressed: () {
            setState(() {
              download.status = DownloadStatus.paused;
              download.downloadSpeed = '';
            });
          },
        );
      case DownloadStatus.paused:
        return IconButton(
          icon: const Icon(Icons.play_circle_filled, color: Colors.green),
          onPressed: () {
            setState(() {
              download.status = DownloadStatus.downloading;
              download.downloadSpeed = '1.5 MB/s';
            });
          },
        );
      case DownloadStatus.completed:
        return IconButton(
          icon: const Icon(Icons.open_in_new, color: Colors.blue),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Opening ${download.fileName}...'),
                backgroundColor: AppTheme.info,
              ),
            );
          },
        );
      case DownloadStatus.failed:
        return IconButton(
          icon: const Icon(Icons.refresh, color: Colors.red),
          onPressed: () {
            setState(() {
              download.status = DownloadStatus.downloading;
              download.progress = 0.0;
              download.downloadSpeed = '1.2 MB/s';
            });
          },
        );
    }
  }

  String _getStatusText(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.downloading:
        return 'Downloading...';
      case DownloadStatus.paused:
        return 'Paused';
      case DownloadStatus.completed:
        return 'Completed';
      case DownloadStatus.failed:
        return 'Failed';
    }
  }

  Color _getStatusColor(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.downloading:
        return AppTheme.accent;
      case DownloadStatus.paused:
        return AppTheme.warning;
      case DownloadStatus.completed:
        return AppTheme.success;
      case DownloadStatus.failed:
        return AppTheme.error;
    }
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
              Icons.download_outlined,
              size: 60,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: AppTheme.spacing24),
          
          Text(
            'No Downloads Yet',
            style: AppTheme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: AppTheme.spacing12),
          
          Text(
            'Start downloading files to see them here',
            textAlign: TextAlign.center,
            style: AppTheme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: AppTheme.spacing32),
          
          AnimatedButton(
            text: 'Browse Files',
            icon: Icons.folder_open,
            onPressed: () {
              Navigator.pushNamed(context, '/my-files');
            },
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .scale(duration: 800.ms, curve: Curves.easeOut);
  }

  void _showDownloadDialog() {
    final urlController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.download,
                    color: AppTheme.accent,
                    size: 24,
                  ),
                  const SizedBox(width: AppTheme.spacing12),
                  Text(
                    'New Download',
                    style: AppTheme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              const SizedBox(height: AppTheme.spacing24),
              
              Text(
                'Enter download URL or select from files',
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              
              const SizedBox(height: AppTheme.spacing16),
              
              AnimatedTextField(
                controller: urlController,
                labelText: 'https://example.com/file.pdf',
                prefixIcon: Icons.link,
              ),
              
              const SizedBox(height: AppTheme.spacing24),
              
              Row(
                children: [
                  Expanded(
                    child: AnimatedButton(
                      text: 'Browse Files',
                      icon: Icons.folder_open,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/my-files');
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing12),
                  Expanded(
                    child: AnimatedButton(
                      text: 'Download',
                      icon: Icons.download,
                      onPressed: () {
                        if (urlController.text.isNotEmpty) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Download started!'),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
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
}

enum DownloadStatus {
  downloading,
  paused,
  completed,
  failed,
}

class DownloadItem {
  final String fileName;
  final String fileSize;
  double progress;
  DownloadStatus status;
  String downloadSpeed;
  final IconData icon;
  final Color color;

  DownloadItem({
    required this.fileName,
    required this.fileSize,
    required this.progress,
    required this.status,
    required this.downloadSpeed,
    required this.icon,
    required this.color,
  });
}