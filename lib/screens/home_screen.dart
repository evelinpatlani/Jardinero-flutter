import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/logbook.dart';
import '../providers/auth_provider.dart';
import '../services/logbook_service.dart';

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

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva publicación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Contenido'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _logbookService.createLogbook(
                userId: auth.user!.id,
                title: titleController.text.trim(),
                content: contentController.text.trim(),
              );
              if (success && context.mounted) {
                Navigator.pop(context);
                _loadLogbooks();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF388E3C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Publicar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF388E3C),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.eco),
            const SizedBox(width: 8),
            const Text('Jardineros'),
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
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFF388E3C),
                                    child: Text(
                                      logbook.user.username[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        logbook.user.username,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        logbook.user.experienceLevel,
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  // Botón eliminar solo si es el dueño
                                  if (auth.user?.id == logbook.user.id)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () async {
                                        final ok = await _logbookService.deleteLogbook(
                                          logbookId: logbook.id,
                                          userId: auth.user!.id,
                                        );
                                        if (ok) _loadLogbooks();
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                logbook.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(logbook.content),
                            ],
                          ),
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
