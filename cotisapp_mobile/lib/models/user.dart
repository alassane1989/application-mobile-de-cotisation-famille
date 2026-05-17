class User {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? floozNumber;
  final String? tmoneyNumber;
  final String role;
  final int? groupId;
  final DateTime createdAt;
  
  User({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.floozNumber,
    this.tmoneyNumber,
    required this.role,
    this.groupId,
    required this.createdAt,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      floozNumber: json['flooz_number'],
      tmoneyNumber: json['tmoney_number'],
      role: json['role'],
      groupId: json['group_id'] != null 
          ? (json['group_id'] is int ? json['group_id'] : int.parse(json['group_id'].toString()))
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'flooz_number': floozNumber,
      'tmoney_number': tmoneyNumber,
      'role': role,
      'group_id': groupId,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  bool get isAdmin => role == 'admin';
  String get initials => name.isNotEmpty ? name[0].toUpperCase() : '?';
}