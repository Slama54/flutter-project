import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import '../models/player.dart';

class PlayerListScreen extends StatefulWidget {
  const PlayerListScreen({super.key});

  @override
  _PlayerListScreenState createState() => _PlayerListScreenState();
}

class _PlayerListScreenState extends State<PlayerListScreen> {
  final FirebaseService firebaseService = FirebaseService();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController dateNaissController = TextEditingController();
  final TextEditingController telController = TextEditingController();
  final TextEditingController clubIdController = TextEditingController();
  File? selectedImage;

  String searchQuery = "";

  void pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  void addOrEditPlayer(BuildContext context, {Player? player}) async {
    if (player != null) {
      // If editing, prefill the controllers
      nameController.text = player.nom;
      surnameController.text = player.prenom;
      dateNaissController.text = player.dateNaiss;
      telController.text = player.tel;
      clubIdController.text = player.clubId;
    } else {
      nameController.clear();
      surnameController.clear();
      dateNaissController.clear();
      telController.clear();
      clubIdController.clear();
    }
    selectedImage = null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(player != null ? 'Modifier un Joueur' : 'Ajouter un Joueur'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: surnameController,
                decoration: const InputDecoration(
                  labelText: 'Prénom',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dateNaissController,
                decoration: const InputDecoration(
                  labelText: 'Date de Naissance (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: telController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: clubIdController,
                decoration: const InputDecoration(
                  labelText: 'ID du Club',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.photo),
                label: const Text('Choisir une Photo'),
              ),
              if (selectedImage != null)
                const Text('Photo sélectionnée.',
                    style: TextStyle(color: Colors.green)),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Annuler', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text(player != null ? 'Modifier' : 'Ajouter'),
            onPressed: () async {
              if (nameController.text.isEmpty ||
                  surnameController.text.isEmpty ||
                  dateNaissController.text.isEmpty ||
                  telController.text.isEmpty ||
                  clubIdController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tous les champs sont requis!')),
                );
                return;
              }

              String photoUrl = player?.photoUrl ?? '';
              if (selectedImage != null) {
                // Upload the photo to Firebase Storage
                photoUrl = await firebaseService.uploadPhoto(
                  selectedImage!,
                  '${nameController.text}_${DateTime.now().millisecondsSinceEpoch}',
                );
              }

              final data = {
                'nom': nameController.text,
                'prenom': surnameController.text,
                'dateNaiss': dateNaissController.text,
                'tel': telController.text,
                'photoUrl': photoUrl,
                'clubId': clubIdController.text,
              };

              if (player == null) {
                await firebaseService.addPlayer(data);
              } else {
                await firebaseService.updatePlayer(player.id, data);
              }

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void deletePlayer(String playerId) async {
    try {
      await firebaseService.deletePlayer(playerId);
    } catch (e) {
      print('Error deleting player: $e');
    }
  }

  void callPlayer(String phone) async {
    final url = 'tel:$phone';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Impossible de lancer $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Joueurs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                searchQuery = searchController.text;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un joueur...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Player>>(
              stream: firebaseService.fetchPlayersByQuery(searchQuery),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final players = snapshot.data!;

                if (players.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucun joueur trouvé.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    return Card(
                      margin:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: player.photoUrl.isNotEmpty
                              ? NetworkImage(player.photoUrl)
                              : null,
                          child: player.photoUrl.isEmpty
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text('${player.nom} ${player.prenom}'),
                        subtitle: Text('Téléphone: ${player.tel}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon:
                              const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  addOrEditPlayer(context, player: player),
                            ),
                            IconButton(
                              icon:
                              const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deletePlayer(player.id),
                            ),
                            IconButton(
                              icon: const Icon(Icons.call, color: Colors.green),
                              onPressed: () => callPlayer(player.tel),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => addOrEditPlayer(context),
      ),
    );
  }
}
