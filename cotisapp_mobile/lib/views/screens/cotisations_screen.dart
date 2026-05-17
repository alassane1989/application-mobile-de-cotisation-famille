import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/payment.dart';
import '../widgets/custom_button.dart';
import 'add_payment_screen.dart';

class CotisationsScreen extends StatefulWidget {
  const CotisationsScreen({super.key});

  @override
  State<CotisationsScreen> createState() => _CotisationsScreenState();
}

class _CotisationsScreenState extends State<CotisationsScreen> {
  List<Payment> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getHistory();
      setState(() {
        _payments = (response['payments']['data'] as List)
            .map((json) => Payment.fromJson(json))
            .toList();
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
        title: const Text('Cotisations'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF185FA5)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddPaymentScreen(),
                ),
              ).then((_) => _loadPayments());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPayments,
              child: _payments.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.monetization_on, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucune cotisation',
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            'Ajoutez un paiement pour commencer',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _payments.length,
                      itemBuilder: (context, index) {
                        final payment = _payments[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: payment.statusColor.withOpacity(0.2),
                              child: Icon(
                                payment.paymentMethod == 'cash' ? Icons.money : Icons.phone_android,
                                color: payment.statusColor,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${payment.amount} FCFA',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(payment.user?['name'] ?? 'Membre'),
                                const SizedBox(height: 2),
                                Text(
                                  '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            trailing: Chip(
                              label: Text(payment.statusLabel),
                              backgroundColor: payment.statusColor.withOpacity(0.2),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}