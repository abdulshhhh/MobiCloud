import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/firebase_service.dart';
import '../theme.dart';

class FirebaseTestWidget extends StatefulWidget {
  const FirebaseTestWidget({super.key});

  @override
  State<FirebaseTestWidget> createState() => _FirebaseTestWidgetState();
}

class _FirebaseTestWidgetState extends State<FirebaseTestWidget> {
  final FirebaseService _firebaseService = FirebaseService();
  String _authStatus = 'Testing Auth...';
  String _firestoreStatus = 'Testing Firestore...';
  String _storageStatus = 'Testing Storage...';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _testFirebaseServices();
  }

  Future<void> _testFirebaseServices() async {
    // Test Authentication
    try {
      if (_firebaseService.currentUser == null) {
        await _firebaseService.signInAnonymously();
      }
      setState(() {
        _authStatus = '✅ Auth: Connected\nUser ID: ${_firebaseService.currentUser?.uid?.substring(0, 8)}...';
      });
    } catch (e) {
      setState(() {
        _authStatus = '❌ Auth: Failed\n$e';
      });
    }

    // Test Firestore
    try {
      await FirebaseFirestore.instance
          .collection('test')
          .doc('connection')
          .set({
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'mobiCloud Firebase test successful!',
        'version': '1.0.0'
      });
      
      final doc = await FirebaseFirestore.instance
          .collection('test')
          .doc('connection')
          .get();
      
      setState(() {
        _firestoreStatus = '✅ Firestore: Connected\nProject: mobicloud-app';
      });
    } catch (e) {
      setState(() {
        _firestoreStatus = '❌ Firestore: Failed\n$e';
      });
    }

    // Test Storage
    try {
      final storageRef = FirebaseStorage.instance.ref().child('test/connection.txt');
      await storageRef.putString('mobiCloud Firebase Storage test!');
      
      setState(() {
        _storageStatus = '✅ Storage: Connected\nBucket: mobicloud-app.firebasestorage.app';
      });
    } catch (e) {
      setState(() {
        _storageStatus = '❌ Storage: Failed\n$e';
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing20),
      margin: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud,
                color: _isLoading ? Colors.orange : Colors.green,
                size: 32,
              ),
              const SizedBox(width: AppTheme.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Firebase Connection Status',
                      style: AppTheme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Project: mobicloud-app',
                      style: AppTheme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spacing20),
          
          _buildStatusCard(
            icon: Icons.person,
            title: 'Authentication',
            status: _authStatus,
          ),
          
          const SizedBox(height: AppTheme.spacing12),
          
          _buildStatusCard(
            icon: Icons.storage,
            title: 'Cloud Firestore',
            status: _firestoreStatus,
          ),
          
          const SizedBox(height: AppTheme.spacing12),
          
          _buildStatusCard(
            icon: Icons.cloud_upload,
            title: 'Cloud Storage',
            status: _storageStatus,
          ),
          
          if (!_isLoading) ...[
            const SizedBox(height: AppTheme.spacing20),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: Colors.green.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: AppTheme.spacing8),
                  Expanded(
                    child: Text(
                      'Firebase is ready! You can now upload files and manage your cloud storage.',
                      style: AppTheme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required String status,
  }) {
    final isSuccess = status.startsWith('✅');
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isSuccess ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing4),
                Text(
                  status,
                  style: AppTheme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}