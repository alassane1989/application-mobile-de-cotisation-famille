class AppConstants {
  // ==========================================
  // IP DE TON ORDINATEUR (où tourne Laravel)
  // ==========================================
  static const String computerIp = '192.168.0.210';
  
  // ==========================================
  // URLS API (UNE SEULE DÉCLARATION)
  // ==========================================
  static const String baseUrl = 'http://$computerIp:8000/api';
  static const String wsUrl = 'ws://$computerIp:8080';
  
  // ==========================================
  // COULEURS
  // ==========================================
  static const int primaryColor = 0xFF185FA5;
  static const int secondaryColor = 0xFF0F6E56;

  static const int accentColor = 0xFF534AB7;
  static const int dangerColor = 0xFFA32D2D;
  static const int warningColor = 0xFF854F0B;
  static const int successColor = 0xFF0F6E56;
  static const int textColor = 0xFF111827;
  static const int mutedColor = 0xFF6B7280;
  
  // ==========================================
  // STORAGE KEYS
  // ==========================================
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String groupKey = 'group_data';
  
  // ==========================================
  // TYPES DE GROUPE
  // ==========================================
  static const List<String> groupTypes = [
    'famille', 'tontine', 'association', 'funerailles', 'fete', 'autre'
  ];
  
  // ==========================================
  // PÉRIODICITÉ
  // ==========================================
  static const List<String> periodicities = [
    'monthly', 'weekly', 'yearly', 'one_time'
  ];
  
  // ==========================================
  // RÉACTIONS
  // ==========================================
  static const List<String> reactions = ['👍', '✅', '❤️', '😮', '🙏', '🎉'];
}