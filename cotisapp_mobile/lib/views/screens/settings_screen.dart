import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _paymentReminders = true;
  bool _newMessages = true;
  bool _paymentConfirmations = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final group = auth.group;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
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
            // Section Notifications
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'NOTIFICATIONS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _SwitchTile(
                    title: 'Rappels de paiement',
                    subtitle: '5 jours avant la date limite',
                    value: _paymentReminders,
                    onChanged: (value) {
                      setState(() => _paymentReminders = value);
                    },
                  ),
                  const Divider(height: 1),
                  _SwitchTile(
                    title: 'Nouveaux messages',
                    subtitle: 'Discussion et annonces',
                    value: _newMessages,
                    onChanged: (value) {
                      setState(() => _newMessages = value);
                    },
                  ),
                  const Divider(height: 1),
                  _SwitchTile(
                    title: 'Confirmations paiement',
                    subtitle: 'Quand un membre paie',
                    value: _paymentConfirmations,
                    onChanged: (value) {
                      setState(() => _paymentConfirmations = value);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section Groupe
            // Section Groupe
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withOpacity(0.1),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        child: const Text(
          'GROUPE',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: Color(0xFF6B7280),
          ),
        ),
      ),
      const Divider(height: 1),
      _InfoTile(
        title: 'Code d\'invitation',
        value: group?.code ?? '---',
        icon: Icons.qr_code,
        onTap: () {
          // Copier le code
        },
      ),
      const Divider(height: 1),
      _InfoTile(
        title: 'Montant mensuel',
        value: '${group?.amountGoal} FCFA',
        icon: Icons.money,
        onTap: null,
      ),
      const Divider(height: 1),
      _InfoTile(
        title: 'Nombre de membres',
        value: '${group?.memberCountValue}',
        icon: Icons.people,
        onTap: null,
      ),
      const Divider(height: 1),
      _InfoTile(
        title: 'Périodicité',
        value: group?.periodicityLabel ?? 'Mensuelle',
        icon: Icons.calendar_today,
        onTap: null,
      ),
    ],
  ),
),
            const SizedBox(height: 20),

            // Section Sécurité
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'SÉCURITÉ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Changer mot de passe',
                    icon: Icons.lock,
                    onTap: () {
                      // Naviguer vers changer mot de passe
                    },
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Exporter mes données',
                    icon: Icons.download,
                    onTap: () {
                      // Exporter les données
                    },
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Supprimer mon compte',
                    icon: Icons.delete,
                    iconColor: const Color(0xFFA32D2D),
                    titleColor: const Color(0xFFA32D2D),
                    onTap: () {
                      // Confirmer suppression
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section À propos
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'À PROPOS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Version',
                    subtitle: '2.0.0',
                    icon: Icons.info,
                    onTap: null,
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Mentions légales',
                    icon: Icons.description,
                    onTap: () {
                      // Ouvrir mentions légales
                    },
                  ),
                  const Divider(height: 1),
                  _ActionTile(
                    title: 'Nous contacter',
                    icon: Icons.email,
                    onTap: () {
                      // Ouvrir email
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF0F6E56),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.title,
    required this.value,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF6B7280)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: Color(0xFF6B7280),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconColor,
    this.titleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor ?? const Color(0xFF6B7280),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: titleColor ?? const Color(0xFF111827),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: Color(0xFF6B7280),
              ),
          ],
        ),
      ),
    );
  }
}