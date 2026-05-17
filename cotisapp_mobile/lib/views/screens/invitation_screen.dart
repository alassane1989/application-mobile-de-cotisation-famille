import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/group.dart';
import '../widgets/custom_button.dart';

class InvitationScreen extends StatelessWidget {
  final Group group;
  final String invitationCode;

  const InvitationScreen({
    super.key,
    required this.group,
    required this.invitationCode,
  });

  @override
  Widget build(BuildContext context) {
    final fullInviteLink = 'https://cotisapp.tg/join/$invitationCode';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inviter des membres'),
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
          children: [
            // Étape indicator
            Row(
              children: [
                _buildStep(1, true),
                Expanded(child: Container(height: 2, color: const Color(0xFF0F6E56))),
                _buildStep(2, true),
                Expanded(child: Container(height: 2, color: const Color(0xFF0F6E56))),
                _buildStep(3, true),
              ],
            ),
            const SizedBox(height: 24),
            
            // Animation de succès
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF0F6E56).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 50,
                color: Color(0xFF0F6E56),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Groupe créé avec succès !',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              group.name,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 24),
            
            // Code d'invitation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F1FB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF185FA5),
                  width: 1.5,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'CODE D\'INVITATION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Color(0xFF185FA5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    invitationCode,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      letterSpacing: 4,
                      color: Color(0xFF0C447C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      // Copier le code
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.copy, size: 14, color: Color(0xFF185FA5)),
                        SizedBox(width: 4),
                        Text(
                          'Appuyer pour copier',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF185FA5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // QR Code
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: fullInviteLink,
                    version: QrVersions.auto,
                    size: 150,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Scanner pour rejoindre le groupe',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Boutons de partage
            Row(
              children: [
                Expanded(
                  child: _ShareButton(
                    icon: '📱',
                    label: 'WhatsApp',
                    color: const Color(0xFF25D366),
                    onPressed: () {
                      Share.share(
                        'Rejoignez mon groupe "$group.name" sur CotisApp !\nCode: $invitationCode\nLien: $fullInviteLink',
                        subject: 'Invitation à rejoindre $group.name',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShareButton(
                    icon: '💬',
                    label: 'SMS',
                    color: const Color(0xFF185FA5),
                    onPressed: () {
                      Share.share(
                        'Rejoignez mon groupe "$group.name" sur CotisApp !\nCode: $invitationCode',
                        subject: 'Invitation',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShareButton(
                    icon: '🔗',
                    label: 'Copier',
                    color: const Color(0xFF6B7280),
                    onPressed: () {
                      // Copier le lien
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Lien complet
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                fullInviteLink,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF6B7280),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            
            // Bouton pour continuer
            CustomButton(
              text: 'Accéder au tableau de bord →',
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/dashboard');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int number, bool isCompleted) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF0F6E56) : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : Text(
                '$number',
                style: TextStyle(
                  color: isCompleted ? Colors.white : Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ShareButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}