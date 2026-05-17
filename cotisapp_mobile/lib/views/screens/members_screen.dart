import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../models/user.dart';
import '../widgets/custom_button.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  List<User> _members = [];
  bool _isLoading = true;
  String _currentPeriod = 'Mars 2026';

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthController>(context, listen: false);
      final response = await ApiService.getGroupMembers(auth.group!.id);
      setState(() {
        _members = (response['members'] as List)
            .map((json) => User.fromJson(json))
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

  Future<void> _generateInvitation() async {
    try {
      final auth = Provider.of<AuthController>(context, listen: false);
      final response = await ApiService.generateInvitation(auth.group!.id);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Inviter des membres'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code, size: 60, color: Color(0xFF185FA5)),
                const SizedBox(height: 16),
                Text(
                  response['full_code'] ?? response['code'],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Expire le: ${DateTime.parse(response['expires_at']).toString().split(' ')[0]}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Partagez ce code avec les personnes que vous souhaitez inviter',
                  style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer', style: TextStyle(color: Color(0xFF185FA5))),
              ),
              TextButton(
                onPressed: () {
                  // Copier le code
                  Navigator.pop(context);
                },
                child: const Text('Copier', style: TextStyle(color: Color(0xFF0F6E56))),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final group = auth.group;
    final isAdmin = auth.user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Membres'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF6B7280)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête avec code du groupe et bouton inviter
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEDFE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code, size: 14, color: Color(0xFF534AB7)),
                      const SizedBox(width: 4),
                      Text(
                        group?.code ?? 'FAM-8392',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF534AB7),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (isAdmin)
                  GestureDetector(
                    onTap: _generateInvitation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F1FB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.share, size: 14, color: Color(0xFF185FA5)),
                          SizedBox(width: 4),
                          Text(
                            'Inviter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF185FA5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Statistiques
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EFE8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _currentPeriod,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Statut de paiement',
                  style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Liste des membres
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadMembers,
                    child: ListView.builder(
                      itemCount: _members.length,
                      itemBuilder: (context, index) {
                        final member = _members[index];
                        final isCurrentUser = member.id == auth.user?.id;
                        final status = _getMemberStatus(member);
                        
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey.shade100,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Avatar
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _getAvatarColor(member.role == 'admin'),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    member.initials,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: member.role == 'admin' 
                                          ? Colors.white 
                                          : const Color(0xFF185FA5),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Infos membre
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          member.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                        if (member.role == 'admin')
                                          Container(
                                            margin: const EdgeInsets.only(left: 8),
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEEEDFE),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Text(
                                              'Admin',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF534AB7),
                                              ),
                                            ),
                                          ),
                                        if (isCurrentUser)
                                          Container(
                                            margin: const EdgeInsets.only(left: 8),
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE6F1FB),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Text(
                                              'Vous',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF185FA5),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      member.phone,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Badge de statut
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: status.backgroundColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: status.textColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  _MemberStatus _getMemberStatus(User member) {
    // Pour l'instant, simulation - à remplacer par les vraies données
    // Dans une version réelle, il faudrait charger les statuts depuis l'API
    if (member.name.contains('Mensah') || member.name.contains('Afi') || member.name.contains('Yao')) {
      return _MemberStatus(
        label: 'Retard',
        backgroundColor: const Color(0xFFFCEBEB),
        textColor: const Color(0xFFA32D2D),
      );
    }
    return _MemberStatus(
      label: 'Payé',
      backgroundColor: const Color(0xFFE1F5EE),
      textColor: const Color(0xFF0F6E56),
    );
  }

  Color _getAvatarColor(bool isAdmin) {
    if (isAdmin) {
      return const Color(0xFF534AB7);
    }
    return const Color(0xFFE6F1FB);
  }
}

class _MemberStatus {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  _MemberStatus({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });
}