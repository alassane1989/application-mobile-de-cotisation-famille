import 'package:flutter/material.dart';
import 'user.dart';

class Announcement {
  final int id;
  final int groupId;
  final int userId;
  final String title;
  final String content;
  final String type;
  final bool isPinned;
  final DateTime? pinnedAt;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final User? user;
  final Map<String, int>? reactionCounts;
  final String? userReaction;
  
  Announcement({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.title,
    required this.content,
    required this.type,
    required this.isPinned,
    this.pinnedAt,
    this.expiresAt,
    required this.createdAt,
    this.user,
    this.reactionCounts,
    this.userReaction,
  });
  
  factory Announcement.fromJson(Map<String, dynamic> json) {
    // Gérer reaction_counts qui peut être une liste ou un Map
    Map<String, int>? reactionCounts;
    final reactionsData = json['reaction_counts'];
    
    if (reactionsData != null) {
      if (reactionsData is Map) {
        reactionCounts = Map<String, int>.from(reactionsData);
      } else if (reactionsData is List) {
        // Si c'est une liste vide, on initialise un Map vide
        reactionCounts = {};
      }
    }
    
    return Announcement(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      groupId: json['group_id'] is int 
          ? json['group_id'] 
          : int.parse(json['group_id'].toString()),
      userId: json['user_id'] is int 
          ? json['user_id'] 
          : int.parse(json['user_id'].toString()),
      title: json['title'],
      content: json['content'],
      type: json['type'],
      isPinned: json['is_pinned'] is bool 
          ? json['is_pinned'] 
          : json['is_pinned'] == '1' || json['is_pinned'] == 1,
      pinnedAt: json['pinned_at'] != null ? DateTime.parse(json['pinned_at']) : null,
      expiresAt: json['expires_at'] != null ? DateTime.parse(json['expires_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      reactionCounts: reactionCounts,
      userReaction: json['user_reaction'],
    );
  }
  
  String get typeLabel {
    switch (type) {
      case 'general': return '📢 Général';
      case 'payment': return '💰 Paiement';
      case 'meeting': return '📅 Réunion';
      default: return '📢 Annonce';
    }
  }
  
  Color get typeColor {
    switch (type) {
      case 'general': return const Color(0xFF185FA5);
      case 'payment': return const Color(0xFF0F6E56);
      case 'meeting': return const Color(0xFF854F0B);
      default: return const Color(0xFF6B7280);
    }
  }
}