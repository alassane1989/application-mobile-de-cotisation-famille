import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import 'dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  final bool isCreatingGroup;
  
  const RegisterScreen({
    super.key,
    required this.isCreatingGroup,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Pour création de groupe
  final _groupNameController = TextEditingController();
  String _groupType = 'famille';
  String _periodicity = 'monthly';
  final _amountGoalController = TextEditingController(text: '1000');
  
  // Pour rejoindre un groupe
  final _invitationCodeController = TextEditingController();
  
  bool _isLoading = false;
  int _currentStep = 0;

  Future<void> _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authController = Provider.of<AuthController>(context, listen: false);
      
      if (widget.isCreatingGroup) {
        await authController.register({
          'name': _nameController.text,
          'phone': _phoneController.text,
          'password': _passwordController.text,
          'group_name': _groupNameController.text,
          'group_type': _groupType,
          'amount_goal': int.parse(_amountGoalController.text),
          'periodicity': _periodicity,
        });
        
        if (mounted && authController.group != null) {
          // Rediriger vers l'écran d'invitation
          Navigator.pushReplacementNamed(
            context,
            '/invitation',
            arguments: {
              'group': authController.group,
              'invitationCode': authController.group!.code,
            },
          );
        }
      } else {
        await authController.joinGroup({
          'name': _nameController.text,
          'phone': _phoneController.text,
          'password': _passwordController.text,
          'invitation_code': _invitationCodeController.text,
        });
        
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreatingGroup ? 'Créer un groupe' : 'Rejoindre un groupe'),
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
            // Étape 1: Informations personnelles
            _buildStep(1, 'Vos informations', [
              CustomTextField(
                controller: _nameController,
                label: 'Nom complet',
                icon: Icons.person,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Téléphone',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: 'Mot de passe',
                icon: Icons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Confirmer le mot de passe',
                icon: Icons.lock_outline,
                obscureText: true,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            // Étape 2: Groupe
            if (widget.isCreatingGroup)
              _buildStep(2, 'Informations du groupe', [
                CustomTextField(
                  controller: _groupNameController,
                  label: 'Nom du groupe',
                  icon: Icons.group,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _groupType,
                  decoration: InputDecoration(
                    labelText: 'Type de groupe',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: AppConstants.groupTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _groupType = value!);
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _amountGoalController,
                  label: 'Montant de cotisation (FCFA)',
                  icon: Icons.money,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _periodicity,
                  decoration: InputDecoration(
                    labelText: 'Périodicité',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: AppConstants.periodicities.map((period) {
                    String label;
                    switch (period) {
                      case 'monthly': label = 'Mensuelle'; break;
                      case 'weekly': label = 'Hebdomadaire'; break;
                      case 'yearly': label = 'Annuelle'; break;
                      case 'one_time': label = 'Ponctuelle'; break;
                      default: label = period;
                    }
                    return DropdownMenuItem(
                      value: period,
                      child: Text(label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _periodicity = value!);
                  },
                ),
              ])
            else
              _buildStep(2, 'Rejoindre un groupe', [
                CustomTextField(
                  controller: _invitationCodeController,
                  label: 'Code d\'invitation',
                  icon: Icons.qr_code,
                ),
                const SizedBox(height: 8),
                Text(
                  'Exemple: FA-1234',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ]),
            
            const SizedBox(height: 32),
            
            CustomButton(
              text: widget.isCreatingGroup ? 'Créer le groupe' : 'Rejoindre',
              onPressed: _register,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int number, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF185FA5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}