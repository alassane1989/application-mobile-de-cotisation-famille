import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../models/announcement.dart';
import 'create_announcement_screen.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  List<Announcement> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthController>(context, listen: false);
      final response = await ApiService.getAnnouncements(auth.group!.id);
      
      print('=== ANNONCES RESPONSE ===');
      print(response);
      
      if (response.containsKey('announcements')) {
        final announcementsData = response['announcements'];
        
        if (announcementsData is Map && announcementsData.containsKey('data')) {
          setState(() {
            _announcements = (announcementsData['data'] as List)
                .map((json) => Announcement.fromJson(json))
                .toList();
            _isLoading = false;
          });
        } else if (announcementsData is List) {
          setState(() {
            _announcements = announcementsData
                .map((json) => Announcement.fromJson(json))
                .toList();
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Erreur chargement annonces: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Future<void> _addReaction(Announcement announcement, String reaction) async {
    try {
      await ApiService.addReaction(announcement.id, reaction);
      _loadAnnouncements();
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
    final isAdmin = auth.user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Annonces'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add, color: Color(0xFF534AB7)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateAnnouncementScreen(),
                  ),
                ).then((_) => _loadAnnouncements());
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _announcements.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.announcement, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucune annonce',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        'Les annonces apparaîtront ici',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAnnouncements,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _announcements.length,
                    itemBuilder: (context, index) {
                      final announcement = _announcements[index];
                      return _AnnouncementCard(
                        announcement: announcement,
                        isAdmin: isAdmin,
                        onReaction: (reaction) =>
                            _addReaction(announcement, reaction),
                      );
                    },
                  ),
                ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final bool isAdmin;
  final Function(String) onReaction;

  const _AnnouncementCard({
    required this.announcement,
    required this.isAdmin,
    required this.onReaction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: announcement.isPinned
              ? const Color(0xFF534AB7)
              : Colors.grey.shade200,
          width: announcement.isPinned ? 1 : 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: announcement.typeColor.withOpacity(0.2),
                  radius: 16,
                  child: Text(
                    announcement.user?.initials ?? '?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: announcement.typeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        announcement.user?.name ?? 'Admin',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _formatDate(announcement.createdAt),
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                if (announcement.isPinned)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDFE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '📌 Épinglé',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF534AB7),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  announcement.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  announcement.content,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
         Padding(
  padding: const EdgeInsets.all(12),
  child: Row(
    children: [
      ...?announcement.reactionCounts?.entries.map((entry) {
        final isMine = announcement.userReaction == entry.key;
        return GestureDetector(
          onTap: () => onReaction(entry.key),
          child: Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isMine
                  ? const Color(0xFFEEEDFE)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
              border: isMine
                  ? Border.all(color: const Color(0xFF534AB7))
                  : null,
            ),
            child: Row(
              children: [
                Text(entry.key),
                const SizedBox(width: 4),
                Text(
                  '${entry.value}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isMine
                        ? const Color(0xFF534AB7)
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
      _ReactionPicker(onSelected: onReaction),
    ],
  ),
),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final announcementDate = DateTime(date.year, date.month, date.day);

    if (announcementDate == today) {
      return "Aujourd'hui à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } else if (announcementDate == today.subtract(const Duration(days: 1))) {
      return 'Hier';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class _ReactionPicker extends StatefulWidget {
  final Function(String) onSelected;

  const _ReactionPicker({required this.onSelected});

  @override
  State<_ReactionPicker> createState() => _ReactionPickerState();
}

class _ReactionPickerState extends State<_ReactionPicker> {
  bool _showPicker = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showPicker = !_showPicker),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '＋',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ),
        if (_showPicker)
          Positioned(
            bottom: 30,
            left: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: ['👍', '✅', '❤️', '😮', '🙏', '🎉'].map((reaction) {
                  return GestureDetector(
                    onTap: () {
                      widget.onSelected(reaction);
                      setState(() => _showPicker = false);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(reaction, style: const TextStyle(fontSize: 20)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}