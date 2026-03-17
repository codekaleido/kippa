// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reference to the current user's vault records
  CollectionReference get _recordsRef {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('vault_records');
  }

  // Stream all vault records for the current user (real-time updates)
  Stream<QuerySnapshot> getRecords() {
    return _recordsRef
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add a new vault record
  Future<void> addRecord({
    required String title,
    required String details,
    DateTime? dueDate,
    String? imageUrl,
  }) async {

    await _recordsRef.add({
      'title': title,
      'details': details,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

  }

  // Delete a vault record by document ID
  Future<void> deleteRecord(String docId) async {
    await _recordsRef.doc(docId).delete();
  }
}