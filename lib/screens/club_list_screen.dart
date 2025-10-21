import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class ClubListScreen extends StatelessWidget {
  final FirebaseService firebaseService = FirebaseService();
  final TextEditingController controller = TextEditingController();

  ClubListScreen({super.key});

  void addClub(BuildContext context) async {
    if (controller.text.isNotEmpty) {
      try {
        await firebaseService.addClub(controller.text);
        Navigator.pop(context);
        controller.clear();
      } catch (e) {
        print('Error adding club: $e');
      }
    } else {
      print('Club name cannot be empty!');
    }
  }

  void editClub(BuildContext context, String id, String currentName) async {
    controller.text = currentName; // Pre-fill the dialog with the current name
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier un Club'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nom du Club',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Annuler', style: TextStyle(color: Colors.red)),
            onPressed: () {
              controller.clear();
              Navigator.pop(context);
            },
          ),
          ElevatedButton(
            child: const Text('Modifier'),
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                try {
                  await firebaseService.updateClub(id, controller.text);
                  Navigator.pop(context);
                  controller.clear();
                } catch (e) {
                  print('Error updating club: $e');
                }
              } else {
                print('Club name cannot be empty!');
              }
            },
          ),
        ],
      ),
    );
  }

  void deleteClub(BuildContext context, String id) async {
    try {
      await firebaseService.deleteClub(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Club supprimé avec succès.')),
      );
    } catch (e) {
      print('Error deleting club: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la suppression du club.')),
      );
    }
  }

  void showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un Club'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nom du Club',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Annuler', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Ajouter'),
            onPressed: () => addClub(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clubs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showAddDialog(context),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: firebaseService.fetchClubs(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final clubs = snapshot.data as List<Map<String, dynamic>>;

          if (clubs.isEmpty) {
            return const Center(
              child: Text(
                'Aucun club disponible.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: clubs.length,
            itemBuilder: (context, index) {
              final club = clubs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(
                    club['libelle'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      club['libelle'][0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editClub(
                          context,
                          club['id'],
                          club['libelle'],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteClub(context, club['id']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => showAddDialog(context),
      ),
    );
  }
}
