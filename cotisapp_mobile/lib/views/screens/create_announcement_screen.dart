import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../widgets/custom_button.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _type = 'general';
  bool _isPinned = false;
  bool _isLoading = false;

  Future<void> _createAnnouncement() async {
    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthController>(context, listen: false);
      await ApiService.createAnnouncement(
        auth.group!.id,
        _titleController.text.trim(),
        _contentController.text.trim(),
        _type,
        _isPinned,
      );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Annonce publiée avec succès !')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle annonce'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info admin
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEDFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.admin_panel_settings, size: 16, color: Color(0xFF534AB7)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Réservé aux administrateurs. Cette annonce sera visible par tous les membres.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF534AB7)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Type d'annonce
            const Text(
              'TYPE D\'ANNONCE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _TypeButton(
                  label: '📢 Général',
                  value: 'general',
                  selected: _type == 'general',
                  onTap: () => setState(() => _type = 'general'),
                ),
                const SizedBox(width: 8),
                _TypeButton(
                  label: '💰 Paiement',
                  value: 'payment',
                  selected: _type == 'payment',
                  onTap: () => setState(() => _type = 'payment'),
                ),
                const SizedBox(width: 8),
                _TypeButton(
                  label: '📅 Réunion',
                  value: 'meeting',
                  selected: _type == 'meeting',
                  onTap: () => setState(() => _type = 'meeting'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Titre
            const Text(
              'TITRE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Ex: Réunion mensuelle',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF185FA5), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 20),

            // Message
            const Text(
              'MESSAGE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Détails de l\'annonce...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF185FA5), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 20),

            // Options
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      '📌 Épingler l\'annonce',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    subtitle: const Text(
                      'Toujours en haut de la liste',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: _isPinned,
                    onChanged: (value) => setState(() => _isPinned = value),
                    activeColor: const Color(0xFF534AB7),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text(
                      '🔔 Notifier tous les membres',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    subtitle: const Text(
                      'Envoyer une notification push',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: true,
                    onChanged: null,
                    activeColor: const Color(0xFF0F6E56),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            CustomButton(
              text: '📢 Publier l\'annonce',
              onPressed: _createAnnouncement,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEEEDFE) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? const Color(0xFF534AB7) : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? const Color(0xFF534AB7) : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }
}