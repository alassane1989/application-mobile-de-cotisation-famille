class Contribution {
  final int id;
  final int userId;
  final int groupId;
  final String period;
  final int totalDue;
  final int totalPaid;
  final String status;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  Contribution({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.period,
    required this.totalDue,
    required this.totalPaid,
    required this.status,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory Contribution.fromJson(Map<String, dynamic> json) {
    return Contribution(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int 
          ? json['user_id'] 
          : int.parse(json['user_id'].toString()),
      groupId: json['group_id'] is int 
          ? json['group_id'] 
          : int.parse(json['group_id'].toString()),
      period: json['period'],
      totalDue: json['total_due'] is int 
          ? json['total_due'] 
          : int.parse(json['total_due'].toString()),
      totalPaid: json['total_paid'] is int 
          ? json['total_paid'] 
          : int.parse(json['total_paid'].toString()),
      status: json['status'],
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  bool get isPaid => status == 'paid';
  bool get isPartial => status == 'partial';
  bool get isUnpaid => status == 'unpaid';
  
  int get remainingAmount => totalDue - totalPaid;
  double get progress => totalDue > 0 ? (totalPaid / totalDue) * 100 : 0;
  
  String get statusLabel {
    switch (status) {
      case 'paid': return 'Payé';
      case 'partial': return 'Partiel';
      case 'unpaid': return 'Non payé';
      default: return status;
    }
  }
}