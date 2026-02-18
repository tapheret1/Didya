import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../task/data/task_repository.dart';
import '../../../core/l10n/app_strings.dart';

/// Riverpod provider
final proofRepositoryProvider = Provider<ProofRepository>((ref) {
  return ProofRepository(ref.watch(taskRepositoryProvider));
});

/// Result of proof upload
class ProofUploadResult {
  final String proofUrl;
  final String? thumbnailUrl;
  final DateTime capturedAt;
  final String taskId;

  ProofUploadResult({
    required this.proofUrl,
    this.thumbnailUrl,
    required this.capturedAt,
    required this.taskId,
  });
}

/// Firebase Storage-backed Proof Repository
class ProofRepository {
  final TaskRepository _taskRepository;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  ProofRepository(this._taskRepository);

  /// Upload proof image file and update task
  /// Filename convention: {recipientUid}_{senderUid}_{timestamp}.jpg
  /// This enables Storage rules to restrict reads to participants only.
  Future<ProofUploadResult> uploadProof({
    required String taskId,
    required File imageFile,
    required String recipientUid,
    required String senderUid,
  }) async {
    // Validate file exists
    if (!await imageFile.exists()) {
      throw Exception(SG.fileNotExist);
    }

    try {
      // Upload to Firebase Storage
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref(
        'proofs/$taskId/${recipientUid}_${senderUid}_$timestamp.jpg',
      );

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      if (kDebugMode) debugPrint('✅ Proof uploaded: $downloadUrl');

      // Update task status to done with proof
      final capturedAt = DateTime.now();
      await _taskRepository.markTaskDoneWithProof(taskId, downloadUrl);

      return ProofUploadResult(
        proofUrl: downloadUrl,
        thumbnailUrl: null,
        capturedAt: capturedAt,
        taskId: taskId,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('❌ ProofRepository.uploadProof error: $e');
      rethrow;
    }
  }

  /// Upload proof from bytes (for camera capture)
  /// Filename convention: {recipientUid}_{senderUid}_{timestamp}.jpg
  Future<ProofUploadResult> uploadProofFromBytes({
    required String taskId,
    required Uint8List imageBytes,
    required String recipientUid,
    required String senderUid,
  }) async {
    try {
      // Upload to Firebase Storage
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref(
        'proofs/$taskId/${recipientUid}_${senderUid}_$timestamp.jpg',
      );

      final uploadTask = ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      if (kDebugMode) {
        debugPrint(
        '✅ Proof uploaded from bytes: $downloadUrl (${imageBytes.length} bytes)',
      );
      }

      // Update task status to done with proof
      final capturedAt = DateTime.now();
      await _taskRepository.markTaskDoneWithProof(taskId, downloadUrl);

      return ProofUploadResult(
        proofUrl: downloadUrl,
        thumbnailUrl: null,
        capturedAt: capturedAt,
        taskId: taskId,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('❌ ProofRepository.uploadProofFromBytes error: $e');
      rethrow;
    }
  }

  /// Delete proof from Storage
  Future<void> deleteProof(String taskId) async {
    try {
      final listResult = await _storage.ref('proofs/$taskId').listAll();
      for (final item in listResult.items) {
        await item.delete();
      }
      if (kDebugMode) debugPrint('🗑️ Proof deleted for task: $taskId');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ ProofRepository.deleteProof error: $e');
    }
  }
}
