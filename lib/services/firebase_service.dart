import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;
import '../models/file_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Check if Firebase is initialized
  bool get isFirebaseInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Firebase instances (only if initialized)
  FirebaseAuth? get _auth => isFirebaseInitialized ? FirebaseAuth.instance : null;
  FirebaseStorage? get _storage => isFirebaseInitialized ? FirebaseStorage.instance : null;
  FirebaseFirestore? get _firestore => isFirebaseInitialized ? FirebaseFirestore.instance : null;
  final Uuid _uuid = const Uuid();

  // Collections
  String get _filesCollection => 'files';
  String get _usersCollection => 'users';

  // Current user
  User? get currentUser => _auth?.currentUser;
  String? get currentUserId => _auth?.currentUser?.uid;

  // Storage paths
  String _getUserStoragePath(String userId) => 'users/$userId/files';
  String _getFileStoragePath(String userId, String fileName) => 
      '${_getUserStoragePath(userId)}/$fileName';

  // Authentication methods
  Future<User?> signInAnonymously() async {
    if (!isFirebaseInitialized || _auth == null) {
      print('Firebase not initialized - cannot sign in');
      return null;
    }
    try {
      final UserCredential result = await _auth!.signInAnonymously();
      return result.user;
    } catch (e) {
      print('Error signing in anonymously: $e');
      return null;
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    if (!isFirebaseInitialized || _auth == null) {
      print('Firebase not initialized - cannot sign in with email');
      return null;
    }
    try {
      final UserCredential result = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  Future<User?> createUserWithEmail(String email, String password) async {
    if (!isFirebaseInitialized || _auth == null) {
      print('Firebase not initialized - cannot create user');
      return null;
    }
    try {
      final UserCredential result = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    if (!isFirebaseInitialized || _auth == null) return;
    try {
      await _auth!.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  // File upload methods
  Future<FileModel?> uploadFile({
    required File file,
    required String originalFileName,
    Function(UploadProgress)? onProgress,
    String? customFileName,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final String fileId = _uuid.v4();
      final String fileName = customFileName ?? '${fileId}_$originalFileName';
      final String storagePath = _getFileStoragePath(currentUserId!, fileName);
      
      // Get file metadata
      final int fileSize = await file.length();
      final String? mimeType = lookupMimeType(file.path);
      
      // Create storage reference
      final Reference storageRef = _storage!.ref().child(storagePath);
      
      // Start upload task
      final UploadTask uploadTask = storageRef.putFile(file);
      
      // Listen to progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = UploadProgress(
          fileId: fileId,
          fileName: originalFileName,
          totalBytes: snapshot.totalBytes,
          bytesTransferred: snapshot.bytesTransferred,
          status: _getUploadStatus(snapshot.state),
        );
        onProgress?.call(progress);
      });
      
      // Wait for completion
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Create file model
      final FileModel fileModel = FileModel(
        id: fileId,
        name: fileName,
        originalName: originalFileName,
        size: fileSize,
        mimeType: mimeType ?? 'application/octet-stream',
        downloadUrl: downloadUrl,
        storagePath: storagePath,
        userId: currentUserId!,
        uploadDate: DateTime.now(),
        metadata: {
          'extension': path.extension(originalFileName),
          'uploadedFromDevice': Platform.operatingSystem,
        },
      );
      
      // Save to Firestore
      await _saveFileMetadata(fileModel);
      
      return fileModel;
    } catch (e) {
      print('Error uploading file: $e');
      onProgress?.call(UploadProgress(
        fileId: '',
        fileName: originalFileName,
        totalBytes: 0,
        bytesTransferred: 0,
        status: UploadStatus.failed,
        error: e.toString(),
      ));
      return null;
    }
  }

  Future<FileModel?> uploadFileFromBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    Function(UploadProgress)? onProgress,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final String fileId = _uuid.v4();
      final String uniqueFileName = '${fileId}_$fileName';
      final String storagePath = _getFileStoragePath(currentUserId!, uniqueFileName);
      
      // Create storage reference
      final Reference storageRef = _storage!.ref().child(storagePath);
      
      // Start upload task
      final UploadTask uploadTask = storageRef.putData(
        bytes,
        SettableMetadata(contentType: mimeType),
      );
      
      // Listen to progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = UploadProgress(
          fileId: fileId,
          fileName: fileName,
          totalBytes: snapshot.totalBytes,
          bytesTransferred: snapshot.bytesTransferred,
          status: _getUploadStatus(snapshot.state),
        );
        onProgress?.call(progress);
      });
      
      // Wait for completion
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Create file model
      final FileModel fileModel = FileModel(
        id: fileId,
        name: uniqueFileName,
        originalName: fileName,
        size: bytes.length,
        mimeType: mimeType,
        downloadUrl: downloadUrl,
        storagePath: storagePath,
        userId: currentUserId!,
        uploadDate: DateTime.now(),
        metadata: {
          'extension': path.extension(fileName),
          'uploadedFromDevice': Platform.operatingSystem,
        },
      );
      
      // Save to Firestore
      await _saveFileMetadata(fileModel);
      
      return fileModel;
    } catch (e) {
      print('Error uploading file from bytes: $e');
      onProgress?.call(UploadProgress(
        fileId: '',
        fileName: fileName,
        totalBytes: 0,
        bytesTransferred: 0,
        status: UploadStatus.failed,
        error: e.toString(),
      ));
      return null;
    }
  }

  // File management methods
  Future<List<FileModel>> getUserFiles() async {
    if (!isFirebaseInitialized || _firestore == null || currentUserId == null) {
      return [];
    }
    try {
      final QuerySnapshot snapshot = await _firestore!
          .collection(_filesCollection)
          .where('userId', isEqualTo: currentUserId)
          .orderBy('uploadDate', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => FileModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting user files: $e');
      return [];
    }
  }

  Stream<List<FileModel>> getUserFilesStream() {
    if (!isFirebaseInitialized || _firestore == null || currentUserId == null) {
      return Stream.value([]);
    }
    
    return _firestore!
        .collection(_filesCollection)
        .where('userId', isEqualTo: currentUserId)
        .orderBy('uploadDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FileModel.fromFirestore(doc))
            .toList());
  }

  Future<bool> deleteFile(FileModel file) async {
    if (!isFirebaseInitialized || _storage == null || _firestore == null) {
      print('Firebase not initialized - cannot delete file');
      return false;
    }
    try {
      // Delete from Storage
      final Reference storageRef = _storage!.ref().child(file.storagePath);
      await storageRef.delete();
      
      // Delete from Firestore
      await _firestore!.collection(_filesCollection).doc(file.id).delete();
      
      return true;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }

  Future<bool> renameFile(FileModel file, String newName) async {
    if (!isFirebaseInitialized || _firestore == null) {
      print('Firebase not initialized - cannot rename file');
      return false;
    }
    try {
      await _firestore!.collection(_filesCollection).doc(file.id).update({
        'originalName': newName,
        'name': '${file.id}_$newName',
      });
      return true;
    } catch (e) {
      print('Error renaming file: $e');
      return false;
    }
  }

  // Private helper methods
  Future<void> _saveFileMetadata(FileModel file) async {
    await _firestore!.collection(_filesCollection).doc(file.id).set(file.toMap());
  }

  UploadStatus _getUploadStatus(TaskState state) {
    switch (state) {
      case TaskState.running:
        return UploadStatus.uploading;
      case TaskState.paused:
        return UploadStatus.paused;
      case TaskState.success:
        return UploadStatus.completed;
      case TaskState.canceled:
        return UploadStatus.cancelled;
      case TaskState.error:
        return UploadStatus.failed;
    }
  }

  // Storage statistics
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final files = await getUserFiles();
      final totalFiles = files.length;
      final totalSize = files.fold<int>(0, (sum, file) => sum + file.size);
      
      final imageFiles = files.where((f) => f.isImage).length;
      final videoFiles = files.where((f) => f.isVideo).length;
      final documentFiles = files.where((f) => f.isDocument).length;
      
      return {
        'totalFiles': totalFiles,
        'totalSize': totalSize,
        'imageFiles': imageFiles,
        'videoFiles': videoFiles,
        'documentFiles': documentFiles,
        'formattedSize': _formatBytes(totalSize),
      };
    } catch (e) {
      print('Error getting storage stats: $e');
      return {
        'totalFiles': 0,
        'totalSize': 0,
        'imageFiles': 0,
        'videoFiles': 0,
        'documentFiles': 0,
        'formattedSize': '0 B',
      };
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}