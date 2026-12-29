import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String toUserId;
  final String fromUserId;
  final String title;
  final String body;
  final String relatedType;
  final String relatedId;
  final DateTime? timestamp;
  final bool read;
  final String? status;

  AppNotification({
    required this.id,
    required this.toUserId,
    required this.fromUserId,
    required this.title,
    required this.body,
    required this.relatedType,
    required this.relatedId,
    this.timestamp,
    this.read = false,
    this.status,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json, String id) {
    return AppNotification(
      id: id,
      toUserId: json['toUserId'] as String? ?? '',
      fromUserId: json['fromUserId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      relatedType: json['relatedType'] as String? ?? '',
      relatedId: json['relatedId'] as String? ?? '',
      timestamp: (json['timestamp'] as Timestamp?)?.toDate(),
      read: json['read'] as bool? ?? false,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'toUserId': toUserId,
    'fromUserId': fromUserId,
    'title': title,
    'body': body,
    'relatedType': relatedType,
    'relatedId': relatedId,
    'timestamp': timestamp == null ? FieldValue.serverTimestamp() : timestamp,
    'read': read,
    'status': status,
  };

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      toUserId: toUserId,
      fromUserId: fromUserId,
      title: title,
      body: body,
      relatedType: relatedType,
      relatedId: relatedId,
      timestamp: timestamp,
      read: read ?? this.read,
      status: status,
    );
  }
}
