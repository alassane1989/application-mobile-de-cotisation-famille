import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/payment.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getHistory();
      setState(() {
        _payments = response['payments']['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des paiements'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucun paiement enregistré',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      final payment = _payments[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: payment['status'] == 'confirmed'
                                ? const Color(0xFFE1F5EE)
                                : const Color(0xFFFAEEDA),
                            child: Icon(
                              payment['payment_method'] == 'cash'
                                  ? Icons.money
                                  : Icons.phone_android,
                              color: payment['status'] == 'confirmed'
                                  ? const Color(0xFF0F6E56)
                                  : const Color(0xFF854F0B),
                            ),
                          ),
                          title: Text(
                            '${payment['amount']} FCFA',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(payment['user']['name']),
                              const SizedBox(height: 4),
                              Text(
                                _formatDate(payment['payment_date']),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              payment['status'] == 'confirmed'
                                  ? 'Confirmé'
                                  : payment['status'] == 'pending'
                                      ? 'En attente'
                                      : 'Rejeté',
                              style: TextStyle(
                                fontSize: 12,
                                color: payment['status'] == 'confirmed'
                                    ? const Color(0xFF0F6E56)
                                    : payment['status'] == 'pending'
                                        ? const Color(0xFF854F0B)
                                        : const Color(0xFFA32D2D),
                              ),
                            ),
                            backgroundColor: payment['status'] == 'confirmed'
                                ? const Color(0xFFE1F5EE)
                                : payment['status'] == 'pending'
                                    ? const Color(0xFFFAEEDA)
                                    : const Color(0xFFFCEBEB),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _formatDate(String date) {
    final DateTime dateTime = DateTime.parse(date);
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}