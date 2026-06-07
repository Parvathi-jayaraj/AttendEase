import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/late_request_model.dart';

class LateRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collectionName = 'late_requests';

  // Create a new late request
  Future<void> createLateRequest(
    LateRequestModel request,
  ) async {
    await _firestore
        .collection(collectionName)
        .doc(request.requestId)
        .set(request.toMap());
  }

  // Get all pending requests
  Stream<List<LateRequestModel>> getPendingRequests() {
    return _firestore
        .collection(collectionName)
        .where('status', isEqualTo: 'Pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => LateRequestModel.fromMap(
                  doc.data(),
                ),
              )
              .toList(),
        );
  }

  // Approve or Reject request
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    await _firestore
        .collection(collectionName)
        .doc(requestId)
        .update({
      'status': status,
    });
  }

  
  Future<bool> checkExistingRequest({
  required String studentId,
  required String date,
}) async {
  final snapshot = await _firestore
      .collection(collectionName)
      .where(
        'studentId',
        isEqualTo: studentId,
      )
      .where(
        'date',
        isEqualTo: date,
      )
      .where(
        'status',
        isEqualTo: 'Pending',
      )
      .get();

  return snapshot.docs.isNotEmpty;
}
}