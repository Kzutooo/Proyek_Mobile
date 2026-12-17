import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_review.dart';
import '../models/reading_item.dart';

abstract class CloudLibraryService {
  bool get isAvailable;

  Stream<List<ReadingItem>> watchReadingList(String uid);
  Future<void> upsertReadingItem(String uid, ReadingItem item);
  Future<void> deleteReadingItem(String uid, String docId);

  Stream<List<BookReview>> watchReviews(String uid);
  Future<void> upsertReview(String uid, BookReview review);
  Future<void> deleteReview(String uid, String reviewId);

  Future<void> saveFcmToken(String uid, String token);
}

class FirestoreLibraryService implements CloudLibraryService {
  final FirebaseFirestore? _firestore;

  FirestoreLibraryService({FirebaseFirestore? firestore, bool enabled = true})
      : _firestore = enabled ? (firestore ?? FirebaseFirestore.instance) : null;

  @override
  bool get isAvailable => _firestore != null;

  CollectionReference<Map<String, dynamic>> _readingCol(String uid) {
    return _firestore!
        .collection('users')
        .doc(uid)
        .collection('reading_list');
  }

  CollectionReference<Map<String, dynamic>> _reviewCol(String uid) {
    return _firestore!.collection('users').doc(uid).collection('reviews');
  }

  @override
  Stream<List<ReadingItem>> watchReadingList(String uid) {
    if (_firestore == null) return const Stream.empty();
    return _readingCol(uid)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => ReadingItem.fromJson({
                  ...doc.data(),
                  'is_synced': true,
                }),
              )
              .toList(),
        );
  }

  @override
  Future<void> upsertReadingItem(String uid, ReadingItem item) async {
    if (_firestore == null) return;
    await _readingCol(uid).doc(item.docId).set(
          item.toFirestoreMap(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> deleteReadingItem(String uid, String docId) async {
    if (_firestore == null) return;
    await _readingCol(uid).doc(docId).delete();
  }

  @override
  Stream<List<BookReview>> watchReviews(String uid) {
    if (_firestore == null) return const Stream.empty();
    return _reviewCol(uid)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BookReview.fromJson({
                  ...doc.data(),
                  'id': doc.id,
                  'is_synced': true,
                }),
              )
              .toList(),
        );
  }

  @override
  Future<void> upsertReview(String uid, BookReview review) async {
    if (_firestore == null) return;
    await _reviewCol(uid).doc(review.id).set(
          review.toFirestoreMap(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> deleteReview(String uid, String reviewId) async {
    if (_firestore == null) return;
    await _reviewCol(uid).doc(reviewId).delete();
  }

  @override
  Future<void> saveFcmToken(String uid, String token) async {
    if (_firestore == null) return;
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmToken': token,
        'tokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
