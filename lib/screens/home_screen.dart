import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion de Championnat')),
      
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.sports_soccer),
              title: const Text('Clubs'),
              onTap: () => Navigator.pushNamed(context, '/clubs'),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Joueurs'),
              onTap: () => Navigator.pushNamed(context, '/joueurs'),
            ),
            ListTile(
              leading: const Icon(Icons.live_tv_rounded),
              title: const Text('Live'),
              onTap: () => Navigator.pushNamed(context, '/live'),
            ),
          ],
        ),
      ),
    body: Container(
  decoration: const BoxDecoration(
    image: DecorationImage(
      image: AssetImage('assets/app1.png'), // Replace with your background image path
      fit: BoxFit.cover, // Ensures the image covers the entire background
    ),
  ),

),

    );
  }
}
