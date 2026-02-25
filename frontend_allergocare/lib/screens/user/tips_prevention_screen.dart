import 'package:flutter/material.dart';

class TipsPreventionScreen extends StatelessWidget {
  const TipsPreventionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Conseils & Prévention", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal[700],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _tipItem(
            "Vérifiez les étiquettes", 
            "Même pour vos produits habituels, les recettes peuvent changer.", 
            Icons.menu_book
          ),
          _tipItem(
            "Urgence", 
            "Gardez toujours votre kit d'urgence et votre protocole à disposition.", 
            Icons.warning_amber_rounded // ✅ CHANGÉ ICI : Plus compatible
          ),
          _tipItem(
            "Restaurant", 
            "Informez systématiquement le personnel de vos allergies avant de commander.", 
            Icons.restaurant
          ),
        ],
      ),
    );
  }

  Widget _tipItem(String title, String subtitle, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal[50],
          child: Icon(icon, color: Colors.teal[700]),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}