import 'package:cloud_firestore/cloud_firestore.dart';

class FileModel {
  final String id;
  final String name;
  final String originalName;
  final int size;
  final String mimeType;
  final String downloadUrl;
  final String storagePath;
  final String userId;
  final DateTime uploadDate;
  final String? thumbnailUrl;
  final Map<String, dynamic>? metadata;

  FileModel({
    required this.id,
    required this.name,
    required this.originalName,
    required this.size,
    required this.mimeType,
    required this.downloadUrl,
    required this.storagePath,
    required this.userId,
    required this.uploadDate,
    this.thumbnailUrl,
    this.metadata,
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'originalName': originalName,
      'size': size,
      'mimeType': mimeType,
      'downloadUrl': downloadUrl,
      'storagePath': storagePath,
      'userId': userId,
      'uploadDate': Timestamp.fromDate(uploadDate),
      'thumbnailUrl': thumbnailUrl,
      'metadata': metadata,
    };
  }

  // Create from Firestore document
  factory FileModel.fromMap(Map<String, dynamic> map) {
    return FileModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      originalName: map['originalName'] ?? '',
      size: map['size']?.toInt() ?? 0,
      mimeType: map['mimeType'] ?? '',
      downloadUrl: map['downloadUrl'] ?? '',
      storagePath: map['storagePath'] ?? '',
      userId: map['userId'] ?? '',
      uploadDate: (map['uploadDate'] as Timestamp).toDate(),
      thumbnailUrl: map['thumbnailUrl'],
      metadata: map['metadata'],
    );
  }

  // Create from Firestore document snapshot
  factory FileModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return FileModel.fromMap(data);
  }

  // Helper methods to check file type
  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
  bool get isDocument => !isImage && !isVideo;

  // Get file extension
  String get extension {
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  // Get formatted file size
  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  // Copy with method for updates
  FileModel copyWith({
    String? id,
    String? name,
    String? originalName,
    int? size,
    String? mimeType,
    String? downloadUrl,
    String? storagePath,
    String? userId,
    DateTime? uploadDate,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
  }) {
    return FileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      originalName: originalName ?? this.originalName,
      size: size ?? this.size,
      mimeType: mimeType ?? this.mimeType,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      storagePath: storagePath ?? this.storagePath,
      userId: userId ?? this.userId,
      uploadDate: uploadDate ?? this.uploadDate,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      metadata: metadata ?? this.metadata,
    );
  }
}

// Upload progress model
class UploadProgress {
  final String fileId;
  final String fileName;
  final int totalBytes;
  final int bytesTransferred;
  final UploadStatus status;
  final String? error;

  UploadProgress({
    required this.fileId,
    required this.fileName,
    required this.totalBytes,
    required this.bytesTransferred,
    required this.status,
    this.error,
  });

  double get progress => totalBytes > 0 ? bytesTransferred / totalBytes : 0.0;
  
  int get progressPercentage => (progress * 100).round();

  bool get isCompleted => status == UploadStatus.completed;
  bool get isFailed => status == UploadStatus.failed;
  bool get isUploading => status == UploadStatus.uploading;
  bool get isPaused => status == UploadStatus.paused;

  UploadProgress copyWith({
    String? fileId,
    String? fileName,
    int? totalBytes,
    int? bytesTransferred,
    UploadStatus? status,
    String? error,
  }) {
    return UploadProgress(
      fileId: fileId ?? this.fileId,
      fileName: fileName ?? this.fileName,
      totalBytes: totalBytes ?? this.totalBytes,
      bytesTransferred: bytesTransferred ?? this.bytesTransferred,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}

enum UploadStatus {
  waiting,
  uploading,
  paused,
  completed,
  failed,
  cancelled,
}