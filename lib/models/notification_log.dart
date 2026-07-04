class NotificationLog {
  final int id;
  final String userId;
  final String message;
  final String status; // PENDING, SENT, FAILED

  NotificationLog({
    required this.id,
    required this.userId,
    required this.message,
    required this.status,
  });

  factory NotificationLog.fromJson(Map<String, dynamic> json) {
    return NotificationLog(
      id: json['id'] is int ? json['id'] : (json['id'] as num?)?.toInt() ?? 0,
      userId: json['userId'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'PENDING',
    );
  }
}