import 'package:flutter/material.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Espace Médical"), backgroundColor: const Color(0xFF00C853)),
      body: _tabIndex == 0 ? _buildPublishForm() : _buildStats(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Publier"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Mes Stats"),
        ],
      ),
    );
  }

  Widget _buildPublishForm() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const TextField(decoration: InputDecoration(labelText: "Titre du conseil/recette")),
          const SizedBox(height: 15),
          const TextField(maxLines: 4, decoration: InputDecoration(labelText: "Contenu détaillé")),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853)),
            child: const Text("Publier sur AllergoCare"),
          )
        ],
      ),
    );
  }

  Widget _buildStats() {
    return ListTile(
      title: const Text("Conseil sur le Lactose"),
      subtitle: const Text("Publié hier"),
      trailing: const Text("❤️ 45  👁️ 120"),
    );
  }
}