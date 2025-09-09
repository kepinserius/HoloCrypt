class Marker {
  final String id;
  final String type;
  final String data;
  final DateTime createdAt;
  
  Marker({
    required this.id,
    required this.type,
    required this.data,
    required this.createdAt,
  });
  
  factory Marker.fromJson(Map<String, dynamic> json) {
    return Marker(
      id: json['id'],
      type: json['type'],
      data: json['data'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'data': data,
      'created_at': createdAt.toIso8601String(),
    };
  }
}