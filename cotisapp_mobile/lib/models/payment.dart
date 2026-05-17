import 'package:flutter/material.dart';

class Payment {
  final int id;
  final int contributionId;
  final int userId;
  final int groupId;
  final int amount;
  final DateTime paymentDate;
  final String paymentMethod;
  final String status;
  final String? transactionReference;
  final int recordedBy;
  final String? notes;
  final DateTime createdAt;
  final Map<String, dynamic>? user;
  final Map<String, dynamic>? recorder;

  Payment({
    required this.id,
    required this.contributionId,
    required this.userId,
    required this.groupId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    required this.status,
    this.transactionReference,
    required this.recordedBy,
    this.notes,
    required this.createdAt,
    this.user,
    this.recorder,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      contributionId: json['contribution_id'] is int 
          ? json['contribution_id'] 
          : int.parse(json['contribution_id'].toString()),
      userId: json['user_id'] is int 
          ? json['user_id'] 
          : int.parse(json['user_id'].toString()),
      groupId: json['group_id'] is int 
          ? json['group_id'] 
          : int.parse(json['group_id'].toString()),
      amount: json['amount'] is int 
          ? json['amount'] 
          : int.parse(json['amount'].toString()),
      paymentDate: DateTime.parse(json['payment_date']),
      paymentMethod: json['payment_method'],
      status: json['status'],
      transactionReference: json['transaction_reference'],
      recordedBy: json['recorded_by'] is int 
          ? json['recorded_by'] 
          : int.parse(json['recorded_by'].toString()),
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'],
      recorder: json['recorder'],
    );
  }

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'cash':
        return 'Espèces';
      case 'flooz':
        return 'Flooz';
      case 'tmoney':
        return 'TMoney';
      default:
        return paymentMethod;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'confirmed':
        return 'Confirmé';
      case 'pending':
        return 'En attente';
      case 'rejected':
        return 'Rejeté';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'confirmed':
        return const Color(0xFF0F6E56);
      case 'pending':
        return const Color(0xFF854F0B);
      case 'rejected':
        return const Color(0xFFA32D2D);
      default:
        return Colors.grey;
    }
  }

  // Getters pour l'affichage de la date
  int get paymentDay => paymentDate.day;
  int get paymentMonth => paymentDate.month;
  int get paymentYear => paymentDate.year;
}