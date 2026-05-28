class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.data = const {},
  });

  final String id;
  final String recipientId;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;
  final Map<String, dynamic> data;

  bool get isRead => readAt != null;

  factory NotificationItem.fromMap(String id, Map<String, dynamic> data) {
    return NotificationItem(
      id: id,
      recipientId: data['recipientId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      createdAt: (data['createdAt'] as DateTime?) ?? DateTime.now(),
      readAt: data['readAt'] as DateTime?,
      data: (data['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
