import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/logbook.dart';
import '../providers/auth_provider.dart';
import '../services/logbook_service.dart';
import 'comments_screen.dart';
import '../services/reaction_service.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LogbookService _logbookService = LogbookService();
  List<Logbook> _logbooks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogbooks();
  }

  Future<void> _loadLogbooks() async {
    setState(() => _isLoading = true);
    final logbooks = await _logbookService.getAllLogbooks();
    setState(() {
      _logbooks = logbooks;
      _isLoading = false;
    });
  }

  Future<void> _showCreateDialog() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    File? selectedImage;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nueva publicación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Comparte tu experiencia con plantas...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),

              // Preview de imagen seleccionada
              if (selectedImage != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(selectedImage!, height: 150, width: double.infinity, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 4, right: 4,
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedImage = null),
                        child: const CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 12),
              Row(
                children: [
                  // Botón para seleccionar imagen
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 1024,
                        imageQuality: 70,
                      );
                      if (picked != null) {
                        setModalState(() => selectedImage = File(picked.path));
                      }
                    },
                    icon: const Icon(Icons.image_outlined, color: Color(0xFF388E3C)),
                    label: const Text('Imagen', style: TextStyle(color: Color(0xFF388E3C))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF388E3C)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty ||
                          contentController.text.trim().isEmpty) return;
                      final success = await _logbookService.createLogbook(
                        userId: auth.user!.id,
                        title: titleController.text.trim(),
                        content: contentController.text.trim(),
                        imageFile: selectedImage,
                      );
                      if (success) {
                        if (context.mounted) {
                            Navigator.pop(context);
                         }
                        _loadLogbooks();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF388E3C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Publicar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy', 'es').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF388E3C),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.eco),
            SizedBox(width: 8),
            Text('Jardineros'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (mounted) { Navigator.pushReplacementNamed(context, '/login'); }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF388E3C)))
          : _logbooks.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.grass, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay publicaciones aún', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadLogbooks,
                  color: const Color(0xFF388E3C),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _logbooks.length,
                    itemBuilder: (context, index) {
                      final logbook = _logbooks[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header usuario
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: const Color(0xFF388E3C),
                                        child: Text(
                                          logbook.user.username[0].toUpperCase(),
                                          //logbook.user.username.isNotEmpty? logbook.user.username[0].toUpperCase(): '?'
                                          
                                          
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              logbook.user.username,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              '${logbook.user.experienceLevel} • ${_formatDate(logbook.createdAt)}',
                                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (auth.user?.id == logbook.user.id)
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          onPressed: () async {
                                            final ok = await _logbookService.deleteLogbook(
                                              logbookId: logbook.id,
                                              userId: auth.user!.id,
                                            );
                                            if (ok) { _loadLogbooks(); }
                                          },
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Título y contenido
                                  Text(
                                    logbook.title,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(logbook.content),
                                ],
                              ),
                            ),

                            // Imagen si existe
                            if (logbook.imageUrl != null && logbook.imageUrl!.isNotEmpty)
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                child: logbook.imageUrl!.startsWith('data:image')
                                    ? Image.memory(
                                        Uri.parse(logbook.imageUrl!).data!.contentAsBytes(),
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.network(
                                        logbook.imageUrl!,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                              ),

                            // Footer con comentarios
                           /* Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CommentsScreen(logbook: logbook),
                                  ),
                                ).then((_) => _loadLogbooks()),
                                icon: const Icon(Icons.comment_outlined,
                                    size: 18, color: Colors.grey),
                                label: Text(
                                  '${logbook.commentCount} comentarios',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ),
                            ),*/
// Footer con reacciones y comentarios
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // Like
                  _ReactionButton(
                    icon: Icons.favorite,
                    count: logbook.likes,
                    color: const Color(0xFFE53935),
                    onTap: () async {
                      final result = await ReactionService().like(
                        logbookId: logbook.id,
                        userId: auth.user!.id,
                      );
                      if (result != null) _loadLogbooks();
                    },
                  ),
                  const SizedBox(width: 8),
                  // Dislike
                  _ReactionButton(
                    icon: Icons.heart_broken,
                    count: logbook.dislikes,
                    color: Colors.grey,
                    onTap: () async {
                      final result = await ReactionService().dislike(
                        logbookId: logbook.id,
                        userId: auth.user!.id,
                      );
                      if (result != null) _loadLogbooks();
                    },
                  ),
                  const Spacer(),
                  // Comentarios
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommentsScreen(logbook: logbook),
                      ),
                    ).then((_) => _loadLogbooks()),
                    icon: const Icon(Icons.comment_outlined,
                        size: 18, color: Colors.grey),
                    label: Text(
                      '${logbook.commentCount}',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDialog,
        backgroundColor: const Color(0xFF388E3C),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}


class _ReactionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _ReactionButton({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(color: color, fontSize: 13),
          ),
        ],
      ),
    );
  }
}


