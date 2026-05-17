class Group {
  final int id;
  final String name;
  final String code;
  final String type;
  final String? description;
  final int amountGoal;
  final String periodicity;
  final DateTime? dueDate;
  final int createdBy;
  final DateTime createdAt;
  final int? memberCount; // Ajout du champ
  
  Group({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    this.description,
    required this.amountGoal,
    required this.periodicity,
    this.dueDate,
    required this.createdBy,
    required this.createdAt,
    this.memberCount,
  });
  
  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'],
      code: json['code'],
      type: json['type'],
      description: json['description'],
      amountGoal: json['amount_goal'] is int 
          ? json['amount_goal'] 
          : int.parse(json['amount_goal'].toString()),
      periodicity: json['periodicity'],
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      createdBy: json['created_by'] is int 
          ? json['created_by'] 
          : int.parse(json['created_by'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      memberCount: json['member_count'] != null 
          ? (json['member_count'] is int 
              ? json['member_count'] 
              : int.parse(json['member_count'].toString()))
          : null,
    );
  }
  
  String get typeLabel {
    switch (type) {
      case 'famille': return 'Famille';
      case 'tontine': return 'Tontine';
      case 'association': return 'Association';
      case 'funerailles': return 'Funérailles';
      case 'fete': return 'Fête';
      default: return 'Autre';
    }
  }
  
  String get periodicityLabel {
    switch (periodicity) {
      case 'monthly': return 'Mensuelle';
      case 'weekly': return 'Hebdomadaire';
      case 'yearly': return 'Annuelle';
      case 'one_time': return 'Ponctuelle';
      default: return periodicity;
    }
  }
  
  // Getter pour le nombre de membres (avec valeur par défaut)
  int get memberCountValue => memberCount ?? 0;
}