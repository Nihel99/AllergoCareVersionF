import 'package:flutter/material.dart';
import 'map_nearby_screen.dart';
import 'filtered_list_screen.dart';
import 'doctor_list_screen.dart';
import 'map_section.dart'; 
import 'tips_prevention_screen.dart'; 

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  int _selectedIndex = 0;
  bool hasNewRecipe = true; 
  bool hasNewProducts = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("AllergoCare", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.green[700],
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.green[700],
              child: const Text(
                "Bienvenue dans votre espace santé",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),

            // --- CATÉGORIES CIRCULAIRES ---
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
                children: [
                  _buildCircleItem(context, Icons.restaurant, "Recettes", Colors.orange[100]!, hasNewRecipe, 
                    () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FilteredListScreen(categoryTitle: "Recettes")))),
                  
                  _buildCircleItem(context, Icons.shopping_bag, "Produits", Colors.blue[100]!, hasNewProducts, 
                    () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FilteredListScreen(categoryTitle: "Produits")))),

                  _buildCircleItem(
                    context, 
                    Icons.shield_outlined, 
                    "Conseils &\nPrévention", 
                    Colors.teal[100]!, 
                    false, 
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TipsPreventionScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(left: 20, top: 10, bottom: 15),
              child: Text(
                "Santographie : Médecins à proximité", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
            ),

            MapSection(), 

            const SizedBox(height: 30),
          ],
        ),
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: "Scanner"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }

  Widget _buildCircleItem(BuildContext context, IconData icon, String label, Color color, bool notify, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: Colors.black87),
              ),
              if (notify) 
                Positioned(
                  right: 2, top: 2,
                  child: Container(
                    width: 16, height: 16,
                    decoration: BoxDecoration(
                      color: Colors.red, 
                      shape: BoxShape.circle, 
                      border: Border.all(color: Colors.white, width: 2)
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, height: 1.2)
          ),
        ],
      ),
    );
  }
}