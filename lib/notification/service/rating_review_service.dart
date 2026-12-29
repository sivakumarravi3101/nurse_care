import 'package:cloud_firestore/cloud_firestore.dart';

class RatingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Updates the nurse's rating and popularity metrics using a Transaction
  /// to ensure data consistency if multiple people rate at once.
  Future<void> submitNurseReview({
    required String nurseId,
    required String patientId,
    required double rating,
    required String comment,
    required String patientName,
  }) async {
    final nurseRef = _db.collection('users').doc(nurseId);
    final reviewRef =
        _db.collection('nurses').doc(nurseId).collection('reviews').doc();

    return _db.runTransaction((transaction) async {
      // 1. Get the current nurse data
      DocumentSnapshot nurseSnapshot = await transaction.get(nurseRef);

      if (!nurseSnapshot.exists) {
        throw Exception("Nurse does not exist!");
      }

      Map<String, dynamic> nurseData =
          nurseSnapshot.data() as Map<String, dynamic>;

      // 2. Extract current rating stats
      double oldAvgRating = (nurseData['avgRating'] ?? 0.0).toDouble();
      int oldTotalReviews = (nurseData['totalReviews'] ?? 0).toInt();

      // 3. Calculate new average
      int newTotalReviews = oldTotalReviews + 1;
      double newAvgRating =
          ((oldAvgRating * oldTotalReviews) + rating) / newTotalReviews;

      // 4. Update Nurse Document
      transaction.update(nurseRef, {
        'avgRating': newAvgRating,
        'totalReviews': newTotalReviews,
        // Optional: Popularity score for sorting (rating weight * review count)
        'popularityScore': (newAvgRating * 10) + newTotalReviews,
        'lastRatedAt': FieldValue.serverTimestamp(),
      });

      // 5. Save the individual review details
      transaction.set(reviewRef, {
        'patientId': patientId,
        'rating': rating,
        'comment': comment,
        'patientName': patientName,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
