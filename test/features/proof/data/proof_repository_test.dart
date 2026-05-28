import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/proof/data/proof_repository.dart';

void main() {
  group('ProofUploadResult', () {
    test('constructor assigns all fields', () {
      final capturedAt = DateTime(2025, 6, 15, 10, 30);
      final result = ProofUploadResult(
        proofUrl: 'https://example.com/proof.jpg',
        capturedAt: capturedAt,
        taskId: 'task123',
      );
      expect(result.proofUrl, 'https://example.com/proof.jpg');
      expect(result.capturedAt, capturedAt);
      expect(result.taskId, 'task123');
      expect(result.thumbnailUrl, isNull);
    });

    test('constructor with optional thumbnailUrl', () {
      final result = ProofUploadResult(
        proofUrl: 'https://example.com/proof.jpg',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        capturedAt: DateTime.now(),
        taskId: 'task456',
      );
      expect(result.thumbnailUrl, 'https://example.com/thumb.jpg');
    });
  });
}
