class ReviewModel {
  final String? patientId;
  final double? rating;
  final String? comment;
  final String? patientName;
  final DateTime? createdAt;
  ReviewModel({
    required this.patientId,
    required this.rating,
    required this.comment,
    required this.patientName,
    this.createdAt,
  });
}
