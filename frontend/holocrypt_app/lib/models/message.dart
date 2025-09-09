class Message {
  final String id;
  final String content;
  final String sender;
  final String recipient;
  final DateTime timestamp;
  final String markerId;
  final bool isEncrypted;
  
  Message({
    required this.id,
    required this.content,
    required this.sender,
    required this.recipient,
    required this.timestamp,
    required this.markerId,
    required this.isEncrypted,
  });
  
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      content: json['content'],
      sender: json['sender'],
      recipient: json['recipient'],
      timestamp: DateTime.parse(json['timestamp']),
      markerId: json['marker_id'],
      isEncrypted: json['is_encrypted'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender,
      'recipient': recipient,
      'timestamp': timestamp.toIso8601String(),
      'marker_id': markerId,
      'is_encrypted': isEncrypted,
    };
  }
}